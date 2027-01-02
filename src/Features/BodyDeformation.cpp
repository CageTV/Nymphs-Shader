#include "BodyDeformation.h"

// Ported from Better Body Deformation by asdasdduck (GPL-3.0),
// https://github.com/asdasdduck/Better-Body-Deformation

#include "../I18n/I18n.h"
#include "Features/TreeWind.h"
#include "Globals.h"
#include "Utils/UI.h"

#define I18N_KEY_PREFIX "feature.body_deformation."

namespace
{
        // C++ side of the DQSStrengthBuffer interface in Common/Skinned.hlsli; change both together.
        // Vertex stage only: pixel-shader b8 may hold other data.
        constexpr std::uint32_t kStrengthSlot = 8;
        constexpr std::uint32_t kMaxBones = 80;

        struct alignas(16) StrengthTable
        {
            std::array<float, kMaxBones> strengths{};
            std::uint32_t magic{ 0x44515331 };
            std::uint32_t version{ 1 };
            std::uint32_t boneCount{};
            std::uint32_t enabled{};
        };
        static_assert(offsetof(StrengthTable, magic) == 320);
        static_assert(sizeof(StrengthTable) == 336);

        using Buffer = winrt::com_ptr<ID3D11Buffer>;
        using Settings = BodyDeformation::Settings;

        // The menu publishes, the render thread picks up the newest copy by revision.
        std::mutex settingsMutex;
        std::shared_ptr<const Settings> publishedSettings = std::make_shared<const Settings>();
        std::atomic<std::uint32_t> settingsRevision{ 0 };

        void Publish(const Settings& a_settings)
        {
            std::scoped_lock lock{ settingsMutex };
            publishedSettings = std::make_shared<const Settings>(a_settings);
            settingsRevision.fetch_add(1, std::memory_order_release);
        }

        constexpr std::size_t kMaxCachedPalettes = 4096;
        constexpr std::size_t kMaxCachedSkins = 4096;
        constexpr std::uint32_t kRetiredSkinSweepInterval = 256;

        void BindBuffer(ID3D11DeviceContext* a_context, ID3D11Buffer* a_buffer) noexcept {
            a_context->VSSetConstantBuffers(kStrengthSlot, 1, &a_buffer);
            // Tree Wind caches what it last bound to this slot; make it bind again
            globals::features::treeWind.InvalidateWindSlot();
            if (REL::Module::IsVR()) {
                // VR skips redundant binds using this cache. Keep b8 accurate so grass can rebind
                // its instance buffer after a skinned draw, including when DQS falls back to LBS
                RE::BSGraphics::RendererShadowState::GetSingleton()->GetVRRuntimeData().VSConstantBuffers[kStrengthSlot] = reinterpret_cast<REX::W32::ID3D11Buffer*>(a_buffer);
            }
        }

        // A new binding can already contain destroyed bones; reject it before copying names.
        bool IsLiveObject(const RE::NiAVObject* a_object) noexcept {
            static const auto rdata = REL::Module::get().segment(REL::Segment::rdata);
            static const auto destroyed = REL::Relocation<std::uintptr_t>{RE::VTABLE_NiRefObject[0]}.address();
            const auto vtable = *reinterpret_cast<const std::uintptr_t*>(a_object);
            return vtable >= rdata.address() && vtable - rdata.address() < rdata.size() && vtable != destroyed;
        }

        struct PaletteKey {
            std::array<const char*, kMaxBones> names{};
            std::uint32_t count{};

            bool operator==(const PaletteKey&) const = default;
        };

        struct PaletteHash {
            std::size_t operator()(const PaletteKey& a_key) const noexcept {
                std::size_t hash = a_key.count;
                for (std::uint32_t i = 0; i < a_key.count; ++i) {
                    hash ^= std::hash<const char*>{}(a_key.names[i]) + 0x9e3779b9u + (hash << 6) + (hash >> 2);
                }
                return hash;
            }
        };

        struct CachedPalette {
            // Retaining the interned names makes pointer keys safe across mesh unload/reload.
            std::array<RE::BSFixedString, kMaxBones> names;
            // Null when every bone has zero strength; the shared zero table is bound instead.
            Buffer buffer;
            std::uint64_t bufferGeneration{};
        };

        struct SkinBinding {
            const RE::NiSkinData* skinData{};
            const RE::NiAVObject* rootParent{};
            RE::NiAVObject* const* boneArray{};
            std::array<RE::NiAVObject*, kMaxBones> bones{};
            std::uint32_t count{};

            static SkinBinding Capture(const RE::NiSkinInstance& a_skin, std::uint32_t a_count) noexcept {
                SkinBinding binding{.skinData = a_skin.skinData.get(), .rootParent = a_skin.rootParent, .boneArray = a_skin.bones, .count = a_count};
                std::copy_n(a_skin.bones, a_count, binding.bones.begin());
                return binding;
            }

            bool Matches(const RE::NiSkinInstance& a_skin, std::uint32_t a_count) const noexcept {
                // Only inspect the skin-owned array; its bone pointers can outlive their nodes.
                return count == a_count && skinData == a_skin.skinData.get() && rootParent == a_skin.rootParent && boneArray == a_skin.bones && std::equal(bones.begin(), bones.begin() + count, a_skin.bones);
            }
        };

        struct CachedSkin {
            // Own the skin/array lifetime so an address cannot be recycled under this cache entry.
            // Bones and root remain non-owning; a hit only compares their pointer values.
            RE::NiPointer<RE::NiSkinInstance> skin;
            SkinBinding binding;
            std::shared_ptr<CachedPalette> palette;
        };

        class Tables {
        public:
            void Bind(RE::NiSkinInstance* a_skin, const RE::NiSkinPartition::Partition* a_partition) {
                auto* device = globals::d3d::device;
                auto* context = globals::d3d::context;
                if (!device || !context) {
                    return;
                }

                std::scoped_lock lock{mutex_};
                Synchronize(device);
                if (++bindsSinceSweep_ >= kRetiredSkinSweepInterval) {
                    bindsSinceSweep_ = 0;
                    PruneRetiredSkins(a_skin);
                }
                auto* buffer = Resolve(a_skin, a_partition);
                // Bind even when the game's bone-upload cache skips its own update.
                BindBuffer(context, buffer);
            }

        private:
            void Synchronize(ID3D11Device* a_device) {
                if (const auto revision = settingsRevision.load(std::memory_order_acquire); !settings_ || revision != revision_) {
                    revision_ = revision;
                    {
                        std::scoped_lock settingsLock{ settingsMutex };
                        settings_ = publishedSettings;
                    }
                    InvalidateBuffers();
                }
                if (device_.get() != a_device) {
                    device_.copy_from(a_device);
                    zero_ = nullptr;
                    InvalidateBuffers();
                }
                if (!zero_.get() && !creationFailed_) {
                    zero_ = CreateBuffer(StrengthTable{});
                }
            }

            void InvalidateBuffers() {
                // Keep the names through profile/device changes, even after the source bones die.
                ++bufferGeneration_;
                creationFailed_ = false;
            }

            void PruneRetiredSkins(const RE::NiSkinInstance* a_current) {
                std::erase_if(skins_, [a_current](const auto& a_entry) { return a_entry.first != a_current && a_entry.second.skin->GetRefCount() == 1; });
            }

            ID3D11Buffer* Resolve(RE::NiSkinInstance* a_skin, const RE::NiSkinPartition::Partition* a_partition) {
                auto* zero = zero_.get();
                if (!zero || !settings_->enabled || !a_skin || !a_skin->skinData || !a_skin->bones || !a_partition || a_partition->numBones == 0) {
                    return zero;
                }
                const auto count = a_skin->skinData->GetBoneCount();
                if (count == 0) {
                    return zero;
                }
                if (count > kMaxBones) {
                    if (!warnedBoneLimit_) {
                        warnedBoneLimit_ = true;
                        logger::warn("[BodyDeformation] DQS supports up to {} bones per palette; a {}-bone palette stays LBS", kMaxBones, count);
                    }
                    return zero;
                }

                auto found = skins_.find(a_skin);
                if (found != skins_.end() && found->second.binding.Matches(*a_skin, count)) {
                    return found->second.palette ? ResolvePalette(*found->second.palette, count) : zero;
                }
                if (found == skins_.end()) {
                    if (skins_.size() >= kMaxCachedSkins) {
                        PruneRetiredSkins(a_skin);
                        // So this shouldn't ever happen, HOWEVER RaceMenu (For Skyrim SE) has a memory leak that WILL cause this. "skee64-memleak-patch" fixes it. Basically just a sanity check
                        if (skins_.size() >= kMaxCachedSkins) {
                            if (!warnedSkinLimit_) {
                                warnedSkinLimit_ = true;
                                logger::warn("[BodyDeformation] DQS skin cache reached {} live skins; additional skins stay LBS (You may have a memory leak)", kMaxCachedSkins);
                            }
                            return zero;
                        }
                    }
                    found = skins_.try_emplace(a_skin).first;
                    found->second.skin.reset(a_skin);
                }

                const auto binding = SkinBinding::Capture(*a_skin, count);
                auto palette = CapturePalette(binding);
                found->second.binding = binding;
                // Remember rejected bindings too; retry only when their source binding changes.
                found->second.palette = std::move(palette);
                return found->second.palette ? ResolvePalette(*found->second.palette, count) : zero;
            }

            std::shared_ptr<CachedPalette> CapturePalette(const SkinBinding& a_binding) {
                PaletteKey key{.count = a_binding.count};
                std::array<RE::BSFixedString, kMaxBones> names;
                for (std::uint32_t i = 0; i < a_binding.count; ++i) {
                    if (const auto* bone = a_binding.bones[i]) {
                        if (!IsLiveObject(bone)) {
                            return nullptr;
                        }
                        names[i] = bone->name;
                        key.names[i] = names[i].c_str();
                    }
                }
                if (const auto found = palettes_.find(key); found != palettes_.end()) {
                    return found->second;
                }
                auto entry = std::make_shared<CachedPalette>();
                entry->names = std::move(names);
                if (palettes_.size() >= kMaxCachedPalettes) {
                    // Skin entries keep their palettes alive if the deduplication index is cleared.
                    palettes_.clear();
                }
                palettes_.emplace(key, entry);
                return entry;
            }

            ID3D11Buffer* ResolvePalette(CachedPalette& a_palette, std::uint32_t a_count) {
                auto* zero = zero_.get();
                if (a_palette.bufferGeneration == bufferGeneration_) {
                    return a_palette.buffer.get() ? a_palette.buffer.get() : zero;
                }
                if (creationFailed_) {
                    return zero;
                }

                StrengthTable table{.boneCount = a_count, .enabled = 1};
                std::uint32_t active = 0;
                for (std::uint32_t i = 0; i < a_count; ++i) {
                    if (const auto* name = a_palette.names[i].c_str(); name && name[0]) {
                        const auto strength = settings_->boneStrengths.find(name);
                        table.strengths[i] = strength != settings_->boneStrengths.end() ? strength->second : 0.0f;
                        active += table.strengths[i] > 0.0f ? 1u : 0u;
                    }
                }

                Buffer buffer;
                if (active > 0) {
                    buffer = CreateBuffer(table);
                    if (!buffer.get()) {
                        return zero;
                    }
                }
                a_palette.buffer = std::move(buffer);
                a_palette.bufferGeneration = bufferGeneration_;
                return a_palette.buffer.get() ? a_palette.buffer.get() : zero;
            }

            Buffer CreateBuffer(const StrengthTable& a_table) {
                const D3D11_BUFFER_DESC descriptor{
                    .ByteWidth = static_cast<std::uint32_t>(sizeof(a_table)),
                    .Usage = D3D11_USAGE_IMMUTABLE,
                    .BindFlags = D3D11_BIND_CONSTANT_BUFFER,
                };
                const D3D11_SUBRESOURCE_DATA initial{ std::addressof(a_table), 0, 0 };
                Buffer buffer;
                if (const auto result = device_->CreateBuffer(&descriptor, &initial, buffer.put()); FAILED(result)) {
                    creationFailed_ = true;
                    logger::error("[BodyDeformation] Cannot create DQS strength buffer: HRESULT {:08X}; uncached palettes stay LBS", static_cast<std::uint32_t>(result));
                    return {};
                }
                return buffer;
            }

            std::mutex mutex_;
            std::shared_ptr<const Settings> settings_;
            std::uint32_t revision_{};
            winrt::com_ptr<ID3D11Device> device_;
            Buffer zero_;
            std::unordered_map<PaletteKey, std::shared_ptr<CachedPalette>, PaletteHash> palettes_;
            std::unordered_map<RE::NiSkinInstance*, CachedSkin> skins_;
            std::uint64_t bufferGeneration_{};
            std::uint32_t bindsSinceSweep_{};
            bool creationFailed_{};
            bool warnedBoneLimit_{};
            bool warnedSkinLimit_{};
        };

    void BindStrengthTable(RE::NiSkinInstance* a_skin, const RE::NiSkinPartition::Partition* a_partition) noexcept {
        try {
            static Tables tables;
            tables.Bind(a_skin, a_partition);
        } catch (const std::exception& error) {
            static std::atomic_flag warned;
            if (!warned.test_and_set()) {
                logger::error("[BodyDeformation] DQS table binding failed: {}; falling back to LBS", error.what());
            }
            if (auto* context = globals::d3d::context) {
                BindBuffer(context, nullptr);
            }
        }
    }

        using SetBones = void (*)(RE::NiBoneMatrixSetterI*, RE::NiSkinInstance*, RE::NiSkinPartition::Partition*, void*);
        constexpr std::size_t kSetBonesSlot = 1;

        // Every hooked vtable is verified to hold this one shared function.
        SetBones setBones = nullptr;

        void SetBonesThunk(RE::NiBoneMatrixSetterI* a_setter, RE::NiSkinInstance* a_skin, RE::NiSkinPartition::Partition* a_partition, void* a_transform)
        {
            setBones(a_setter, a_skin, a_partition, a_transform);
            BindStrengthTable(a_skin, a_partition);
        }
}

void BodyDeformation::PostPostLoad()
{
    if (GetModuleHandleW(L"BetterDeformation.dll")) {
        logger::warn("[BodyDeformation] Better Body Deformation is installed; leaving deformation to it. Disable that mod to use this feature.");
        return;
    }

    // Shader families whose skinned vertex shaders read the bone palettes. These are the
    // NiBoneMatrixSetterI secondary vtables.
    const std::array vtables{
        RE::VTABLE_BSLightingShader[1],
        RE::VTABLE_BSEffectShader[1],
        RE::VTABLE_BSUtilityShader[1],
    };
    const auto expected = REL::VariantID(101335, 108322, 0x13654B0).address();
    for (const auto& id : vtables) {
        const auto vtable = REL::Relocation<std::uintptr_t>{ id }.address();
        if (*reinterpret_cast<const std::uintptr_t*>(vtable + sizeof(void*) * kSetBonesSlot) != expected) {
            logger::error("[BodyDeformation] Bone-setter verification failed (another mod changed it); disabled");
            return;
        }
    }
    setBones = reinterpret_cast<SetBones>(expected);
    for (const auto& id : vtables) {
        REL::Relocation<std::uintptr_t>{ id }.write_vfunc(kSetBonesSlot, SetBonesThunk);
    }
    logger::info("[BodyDeformation] Installed bone palette hooks");
}

NLOHMANN_DEFINE_TYPE_NON_INTRUSIVE_WITH_DEFAULT(BodyDeformation::Settings, enabled, boneStrengths)

void BodyDeformation::RestoreDefaultSettings()
{
    settings = {};
    Publish(settings);
}

void BodyDeformation::LoadSettings(json& o_json)
{
    settings = o_json;
    for (auto& [name, strength] : settings.boneStrengths)
        strength = std::isfinite(strength) ? std::clamp(strength, 0.0f, 1.0f) : 0.0f;
    Publish(settings);
}

void BodyDeformation::SaveSettings(json& o_json)
{
    o_json = settings;
}

void BodyDeformation::DrawSettings()
{
    bool changed = ImGui::Checkbox(T(TKEY("enable"), "Enable Body Deformation"), &settings.enabled);

    ImGui::BeginDisabled(!settings.enabled);
    std::string removed;
    for (auto& [name, strength] : settings.boneStrengths) {
        ImGui::PushID(name.c_str());
        if (ImGui::SmallButton("x"))
            removed = name;
        ImGui::SameLine();
        changed |= ImGui::SliderFloat(name.c_str(), &strength, 0.0f, 1.0f, "%.2f", ImGuiSliderFlags_AlwaysClamp);
        ImGui::PopID();
    }
    if (!removed.empty()) {
        settings.boneStrengths.erase(removed);
        changed = true;
    }

    static char newBone[128] = "";
    ImGui::InputTextWithHint(T(TKEY("bone_name"), "Bone name"), "NPC Spine2 [Spn2]", newBone, sizeof(newBone));
    ImGui::SameLine();
    if (ImGui::Button(T(TKEY("add_bone"), "Add bone")) && newBone[0]) {
        settings.boneStrengths.try_emplace(newBone, 0.3f);
        newBone[0] = '\0';
        changed = true;
    }
    ImGui::EndDisabled();

    if (changed)
        Publish(settings);
}
