#include "TerrainPhysics.h"

#include "../I18n/I18n.h"
#include "Utils/UI.h"

#include <imgui_stdlib.h>

#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string_view>
#include <utility>
#include <vector>

#define I18N_KEY_PREFIX "feature.terrain_physics."

namespace
{
	constexpr const char* kTerrainPhysicsDllPath = "Data/SKSE/Plugins/TerrainPhysics.dll";
	constexpr const char* kTerrainPhysicsIniPath = "Data/SKSE/Plugins/TerrainPhysics.ini";

	std::string_view TrimView(std::string_view a_text)
	{
		while (!a_text.empty() && (a_text.front() == ' ' || a_text.front() == '\t' || a_text.front() == '\r' || a_text.front() == '\n'))
			a_text.remove_prefix(1);
		while (!a_text.empty() && (a_text.back() == ' ' || a_text.back() == '\t' || a_text.back() == '\r' || a_text.back() == '\n'))
			a_text.remove_suffix(1);
		return a_text;
	}

	std::string ToLowerAscii(std::string_view a_text)
	{
		std::string out(a_text);
		for (char& c : out)
			if (c >= 'A' && c <= 'Z')
				c = static_cast<char>(c - 'A' + 'a');
		return out;
	}

	/** @brief Reads `a_key` from sectionless INI text; false when the key is absent. */
	bool FindValue(std::string_view a_content, std::string_view a_key, std::string& a_out)
	{
		const std::string wanted = ToLowerAscii(a_key);
		size_t pos = 0;
		while (pos < a_content.size()) {
			const size_t end = a_content.find('\n', pos);
			std::string_view line = end == std::string_view::npos ? a_content.substr(pos) : a_content.substr(pos, end - pos);
			pos = end == std::string_view::npos ? a_content.size() : end + 1;
			line = TrimView(line);
			if (line.empty() || line.front() == ';' || line.front() == '#')
				continue;
			const size_t eq = line.find('=');
			if (eq == std::string_view::npos)
				continue;
			if (ToLowerAscii(TrimView(line.substr(0, eq))) != wanted)
				continue;
			std::string_view value = TrimView(line.substr(eq + 1));
			if (const size_t comment = value.find(';'); comment != std::string_view::npos)
				value = TrimView(value.substr(0, comment));
			a_out = std::string(value);
			return true;
		}
		return false;
	}

	std::string FormatFloat(float a_value)
	{
		char buffer[32];
		std::snprintf(buffer, sizeof(buffer), "%.6g", a_value);
		return buffer;
	}

	bool ParseBool(const std::string& a_value)
	{
		return !a_value.empty() && (a_value[0] == '1' || a_value[0] == 't' || a_value[0] == 'T' || a_value[0] == 'y' || a_value[0] == 'Y');
	}
}

void TerrainPhysics::RefreshAvailability() const
{
	if (availabilityChecked)
		return;
	availabilityChecked = true;

	std::error_code ec;
	if (!std::filesystem::exists(kTerrainPhysicsDllPath, ec))
		unavailableMessage = "Terrain Physics (TerrainPhysics.dll) is not installed. This page only changes its settings.";
	else if (!std::filesystem::exists(kTerrainPhysicsIniPath, ec))
		unavailableMessage = "TerrainPhysics.ini was not found in Data/SKSE/Plugins.";
}

const char* TerrainPhysics::GetUnavailableMessage() const
{
	RefreshAvailability();
	return unavailableMessage.empty() ? nullptr : unavailableMessage.c_str();
}

void TerrainPhysics::PostPostLoad()
{
	if (std::filesystem::exists(kTerrainPhysicsDllPath) && std::filesystem::exists(kTerrainPhysicsIniPath)) {
		ReadFromIni();
		logger::info("[Terrain Physics] Loaded settings from {}", kTerrainPhysicsIniPath);
	}
}

void TerrainPhysics::ReadFromIni()
{
	std::ifstream stream(kTerrainPhysicsIniPath, std::ios::binary);
	if (!stream) {
		logger::warn("[Terrain Physics] Could not read {}", kTerrainPhysicsIniPath);
		return;
	}
	std::string content((std::istreambuf_iterator<char>(stream)), std::istreambuf_iterator<char>());

	values = Settings{};

	const auto readBool = [&](const char* a_key, bool& a_out) {
		std::string v;
		if (FindValue(content, a_key, v) && !v.empty())
			a_out = ParseBool(v);
	};
	const auto readFloat = [&](const char* a_key, float& a_out) {
		std::string v;
		if (FindValue(content, a_key, v) && !v.empty()) {
			char* end = nullptr;
			const float f = std::strtof(v.c_str(), &end);
			if (end != v.c_str())
				a_out = f;
		}
	};
	const auto readInt = [&](const char* a_key, int& a_out) {
		std::string v;
		if (FindValue(content, a_key, v) && !v.empty()) {
			char* end = nullptr;
			const long n = std::strtol(v.c_str(), &end, 10);
			if (end != v.c_str())
				a_out = static_cast<int>(n);
		}
	};
	const auto readString = [&](const char* a_key, std::string& a_out) {
		std::string v;
		if (FindValue(content, a_key, v))
			a_out = v;
	};

	readBool("EnableLiveReload", liveReload);
	// Terrain deformation
	readBool("EnableTessellation", values.EnableTessellation);
	readFloat("TessellationMaxFactor", values.TessellationMaxFactor);
	readFloat("TessellationTargetSpacing", values.TessellationTargetSpacing);
	readBool("EnableAuthoredMeshDeformation", values.EnableAuthoredMeshDeformation);
	readFloat("AuthoredMeshContactClearance", values.AuthoredMeshContactClearance);
	readFloat("SnowSeamTexels", values.SnowSeamTexels);
	readBool("EnableExtendedActorRange", values.EnableExtendedActorRange);
	readFloat("ActorStampDistance", values.ActorStampDistance);
	readInt("ClipmapLevels", values.ClipmapLevels);
	// Snow
	readFloat("SnowRaiseHeight", values.SnowRaiseHeight);
	readFloat("SnowTrenchDepth", values.SnowTrenchDepth);
	readFloat("SnowRevealStrength", values.SnowRevealStrength);
	readFloat("BlendFullDepth", values.BlendFullDepth);
	readFloat("BlendStrength", values.BlendStrength);
	// Snow on roads
	readBool("ExcludeRoadSnow", values.ExcludeRoadSnow);
	readFloat("RoadSnowMarginTexels", values.RoadSnowMarginTexels);
	readFloat("RoadSnowSeamTexels", values.RoadSnowSeamTexels);
	readInt("RoadSnowProbeBudget", values.RoadSnowProbeBudget);
	// Snow sparkle
	readBool("SnowSparkle", values.SnowSparkle);
	readFloat("SnowSparkleRate", values.SnowSparkleRate);
	readFloat("SnowSparkleFullSpeed", values.SnowSparkleFullSpeed);
	readFloat("SnowSparkleMinSpeed", values.SnowSparkleMinSpeed);
	readFloat("SnowSparkleSize", values.SnowSparkleSize);
	readFloat("SnowSparkleLife", values.SnowSparkleLife);
	readFloat("SnowSparkleThrow", values.SnowSparkleThrow);
	readFloat("SnowSparkleRise", values.SnowSparkleRise);
	readFloat("SnowSparkleInherit", values.SnowSparkleInherit);
	readFloat("SnowSparkleGravity", values.SnowSparkleGravity);
	readFloat("SnowSparkleDrag", values.SnowSparkleDrag);
	readFloat("SnowSparkleSwirl", values.SnowSparkleSwirl);
	readFloat("SnowSparkleBrightness", values.SnowSparkleBrightness);
	readFloat("SnowSparkleOpacity", values.SnowSparkleOpacity);
	readFloat("SnowSparkleShape", values.SnowSparkleShape);
	// Magic, shouts and explosions
	readBool("EnableMagicImpacts", values.EnableMagicImpacts);
	readBool("EnableShoutImpacts", values.EnableShoutImpacts);
	readBool("EnableExplosionImpacts", values.EnableExplosionImpacts);
	readFloat("MagicImpactRadius", values.MagicImpactRadius);
	readFloat("MagicImpactDepth", values.MagicImpactDepth);
	readFloat("ShoutImpactRange", values.ShoutImpactRange);
	readFloat("ShoutImpactWidth", values.ShoutImpactWidth);
	readFloat("ShoutImpactDepth", values.ShoutImpactDepth);
	readFloat("ExplosionImpactRadiusScale", values.ExplosionImpactRadiusScale);
	readFloat("ExplosionImpactMaxRadius", values.ExplosionImpactMaxRadius);
	readFloat("ExplosionImpactDepth", values.ExplosionImpactDepth);
	readFloat("MagicImpactRimScale", values.MagicImpactRimScale);
	readFloat("MagicImpactSnowMelt", values.MagicImpactSnowMelt);
	readFloat("HeatMaxRadius", values.HeatMaxRadius);
	readFloat("ArrowImpactRadius", values.ArrowImpactRadius);
	readFloat("ArrowImpactDepth", values.ArrowImpactDepth);
	// Objects
	readBool("EnableObjectStamps", values.EnableObjectStamps);
	readFloat("ObjectStampInterval", values.ObjectStampInterval);
	readFloat("ObjectStampRadiusScale", values.ObjectStampRadiusScale);
	readFloat("ObjectStampDepthScale", values.ObjectStampDepthScale);
	readInt("ObjectFullSizeRadius", values.ObjectFullSizeRadius);
	readInt("ObjectContactTolerance", values.ObjectContactTolerance);
	readFloat("ObjectSinkLimit", values.ObjectSinkLimit);
	// Heat
	readBool("EnableHeatSources", values.EnableHeatSources);
	readString("HeatKeywords", values.HeatKeywords);
	readFloat("HeatRadius", values.HeatRadius);
	readFloat("HeatRadiusScale", values.HeatRadiusScale);
	readFloat("HeatMeltPerSecond", values.HeatMeltPerSecond);
	readFloat("HeatMeltDepthScale", values.HeatMeltDepthScale);
	readFloat("HeatShoulder", values.HeatShoulder);
	readBool("HeatFromTorches", values.HeatFromTorches);
	readFloat("HeatTorchRadius", values.HeatTorchRadius);
	readFloat("HeatTorchScale", values.HeatTorchScale);
	// Weather
	readBool("EnableWeather", values.EnableWeather);
	readBool("SnowRaiseWeather", values.SnowRaiseWeather);
	readFloat("WeatherFillPerSecond", values.WeatherFillPerSecond);
	readFloat("WeatherSoftenHours", values.WeatherSoftenHours);
	readFloat("WeatherFirmHours", values.WeatherFirmHours);
	readFloat("WeatherSnowSoften", values.WeatherSnowSoften);
	readFloat("WeatherRainSoften", values.WeatherRainSoften);
	readFloat("WeatherCloudyFirmScale", values.WeatherCloudyFirmScale);
	readFloat("WeatherSoftDepthScale", values.WeatherSoftDepthScale);
	readFloat("WeatherFirmDepthScale", values.WeatherFirmDepthScale);
	readFloat("WeatherSoftDecayScale", values.WeatherSoftDecayScale);
	readFloat("WeatherFirmDecayScale", values.WeatherFirmDecayScale);
	// Blood on snow
	readBool("EnableBloodDecals", values.EnableBloodDecals);
	readString("BloodDecalTexturePrefixes", values.BloodDecalTexturePrefixes);
	readBool("EnableBloodPools", values.EnableBloodPools);
}

void TerrainPhysics::WriteKey(const char* a_key, const std::string& a_value) const
{
	WriteKeys({ { a_key, a_value } });
}

void TerrainPhysics::WriteKeys(const std::vector<std::pair<std::string, std::string>>& a_values) const
{
	std::ifstream stream(kTerrainPhysicsIniPath, std::ios::binary);
	if (!stream) {
		logger::warn("[Terrain Physics] Could not open {} for writing", kTerrainPhysicsIniPath);
		return;
	}
	const std::string content((std::istreambuf_iterator<char>(stream)), std::istreambuf_iterator<char>());
	stream.close();

	const bool crlf = content.find("\r\n") != std::string::npos;
	std::vector<bool> written(a_values.size(), false);
	std::string out;
	out.reserve(content.size() + a_values.size() * 32);

	size_t pos = 0;
	while (pos < content.size()) {
		const size_t nl = content.find('\n', pos);
		const bool hasNewline = nl != std::string::npos;
		std::string line = hasNewline ? content.substr(pos, nl - pos) : content.substr(pos);
		pos = hasNewline ? nl + 1 : content.size();
		const bool hadCr = !line.empty() && line.back() == '\r';
		std::string bare = hadCr ? line.substr(0, line.size() - 1) : line;

		const std::string_view trimmed = TrimView(bare);
		if (!trimmed.empty() && trimmed.front() != ';' && trimmed.front() != '#') {
			if (const size_t eq = bare.find('='); eq != std::string::npos) {
				const std::string keyText = std::string(TrimView(std::string_view(bare).substr(0, eq)));
				const std::string lowerKey = ToLowerAscii(keyText);
				for (size_t i = 0; i < a_values.size(); ++i) {
					if (!written[i] && lowerKey == ToLowerAscii(a_values[i].first)) {
						bare = keyText + " = " + a_values[i].second;
						written[i] = true;
						break;
					}
				}
			}
		}

		out += bare;
		if (hadCr)
			out += '\r';
		if (hasNewline)
			out += '\n';
	}

	for (size_t i = 0; i < a_values.size(); ++i) {
		if (written[i])
			continue;
		if (!out.empty() && out.back() != '\n')
			out += crlf ? "\r\n" : "\n";
		out += a_values[i].first + " = " + a_values[i].second + (crlf ? "\r\n" : "\n");
	}

	std::ofstream output(kTerrainPhysicsIniPath, std::ios::binary | std::ios::trunc);
	if (!output) {
		logger::warn("[Terrain Physics] Could not write {}", kTerrainPhysicsIniPath);
		return;
	}
	output.write(out.data(), static_cast<std::streamsize>(out.size()));
	output.close();
	if (!output)
		logger::warn("[Terrain Physics] Failed to save {}", kTerrainPhysicsIniPath);
}

void TerrainPhysics::WriteAll() const
{
	const auto b = [](bool v) { return std::string(v ? "1" : "0"); };
	const auto f = [](float v) { return FormatFloat(v); };
	const auto i = [](int v) { return std::to_string(v); };

	WriteKeys({
		// Terrain deformation
		{ "EnableTessellation", b(values.EnableTessellation) },
		{ "TessellationMaxFactor", f(values.TessellationMaxFactor) },
		{ "TessellationTargetSpacing", f(values.TessellationTargetSpacing) },
		{ "EnableAuthoredMeshDeformation", b(values.EnableAuthoredMeshDeformation) },
		{ "AuthoredMeshContactClearance", f(values.AuthoredMeshContactClearance) },
		{ "SnowSeamTexels", f(values.SnowSeamTexels) },
		{ "EnableExtendedActorRange", b(values.EnableExtendedActorRange) },
		{ "ActorStampDistance", f(values.ActorStampDistance) },
		{ "ClipmapLevels", i(values.ClipmapLevels) },
		// Snow
		{ "SnowRaiseHeight", f(values.SnowRaiseHeight) },
		{ "SnowTrenchDepth", f(values.SnowTrenchDepth) },
		{ "SnowRevealStrength", f(values.SnowRevealStrength) },
		{ "BlendFullDepth", f(values.BlendFullDepth) },
		{ "BlendStrength", f(values.BlendStrength) },
		// Snow on roads
		{ "ExcludeRoadSnow", b(values.ExcludeRoadSnow) },
		{ "RoadSnowMarginTexels", f(values.RoadSnowMarginTexels) },
		{ "RoadSnowSeamTexels", f(values.RoadSnowSeamTexels) },
		{ "RoadSnowProbeBudget", i(values.RoadSnowProbeBudget) },
		// Snow sparkle
		{ "SnowSparkle", b(values.SnowSparkle) },
		{ "SnowSparkleRate", f(values.SnowSparkleRate) },
		{ "SnowSparkleFullSpeed", f(values.SnowSparkleFullSpeed) },
		{ "SnowSparkleMinSpeed", f(values.SnowSparkleMinSpeed) },
		{ "SnowSparkleSize", f(values.SnowSparkleSize) },
		{ "SnowSparkleLife", f(values.SnowSparkleLife) },
		{ "SnowSparkleThrow", f(values.SnowSparkleThrow) },
		{ "SnowSparkleRise", f(values.SnowSparkleRise) },
		{ "SnowSparkleInherit", f(values.SnowSparkleInherit) },
		{ "SnowSparkleGravity", f(values.SnowSparkleGravity) },
		{ "SnowSparkleDrag", f(values.SnowSparkleDrag) },
		{ "SnowSparkleSwirl", f(values.SnowSparkleSwirl) },
		{ "SnowSparkleBrightness", f(values.SnowSparkleBrightness) },
		{ "SnowSparkleOpacity", f(values.SnowSparkleOpacity) },
		{ "SnowSparkleShape", f(values.SnowSparkleShape) },
		// Magic, shouts and explosions
		{ "EnableMagicImpacts", b(values.EnableMagicImpacts) },
		{ "EnableShoutImpacts", b(values.EnableShoutImpacts) },
		{ "EnableExplosionImpacts", b(values.EnableExplosionImpacts) },
		{ "MagicImpactRadius", f(values.MagicImpactRadius) },
		{ "MagicImpactDepth", f(values.MagicImpactDepth) },
		{ "ShoutImpactRange", f(values.ShoutImpactRange) },
		{ "ShoutImpactWidth", f(values.ShoutImpactWidth) },
		{ "ShoutImpactDepth", f(values.ShoutImpactDepth) },
		{ "ExplosionImpactRadiusScale", f(values.ExplosionImpactRadiusScale) },
		{ "ExplosionImpactMaxRadius", f(values.ExplosionImpactMaxRadius) },
		{ "ExplosionImpactDepth", f(values.ExplosionImpactDepth) },
		{ "MagicImpactRimScale", f(values.MagicImpactRimScale) },
		{ "MagicImpactSnowMelt", f(values.MagicImpactSnowMelt) },
		{ "HeatMaxRadius", f(values.HeatMaxRadius) },
		{ "ArrowImpactRadius", f(values.ArrowImpactRadius) },
		{ "ArrowImpactDepth", f(values.ArrowImpactDepth) },
		// Objects
		{ "EnableObjectStamps", b(values.EnableObjectStamps) },
		{ "ObjectStampInterval", f(values.ObjectStampInterval) },
		{ "ObjectStampRadiusScale", f(values.ObjectStampRadiusScale) },
		{ "ObjectStampDepthScale", f(values.ObjectStampDepthScale) },
		{ "ObjectFullSizeRadius", i(values.ObjectFullSizeRadius) },
		{ "ObjectContactTolerance", i(values.ObjectContactTolerance) },
		{ "ObjectSinkLimit", f(values.ObjectSinkLimit) },
		// Heat
		{ "EnableHeatSources", b(values.EnableHeatSources) },
		{ "HeatKeywords", values.HeatKeywords },
		{ "HeatRadius", f(values.HeatRadius) },
		{ "HeatRadiusScale", f(values.HeatRadiusScale) },
		{ "HeatMeltPerSecond", f(values.HeatMeltPerSecond) },
		{ "HeatMeltDepthScale", f(values.HeatMeltDepthScale) },
		{ "HeatShoulder", f(values.HeatShoulder) },
		{ "HeatFromTorches", b(values.HeatFromTorches) },
		{ "HeatTorchRadius", f(values.HeatTorchRadius) },
		{ "HeatTorchScale", f(values.HeatTorchScale) },
		// Weather
		{ "EnableWeather", b(values.EnableWeather) },
		{ "SnowRaiseWeather", b(values.SnowRaiseWeather) },
		{ "WeatherFillPerSecond", f(values.WeatherFillPerSecond) },
		{ "WeatherSoftenHours", f(values.WeatherSoftenHours) },
		{ "WeatherFirmHours", f(values.WeatherFirmHours) },
		{ "WeatherSnowSoften", f(values.WeatherSnowSoften) },
		{ "WeatherRainSoften", f(values.WeatherRainSoften) },
		{ "WeatherCloudyFirmScale", f(values.WeatherCloudyFirmScale) },
		{ "WeatherSoftDepthScale", f(values.WeatherSoftDepthScale) },
		{ "WeatherFirmDepthScale", f(values.WeatherFirmDepthScale) },
		{ "WeatherSoftDecayScale", f(values.WeatherSoftDecayScale) },
		{ "WeatherFirmDecayScale", f(values.WeatherFirmDecayScale) },
		// Blood on snow
		{ "EnableBloodDecals", b(values.EnableBloodDecals) },
		{ "BloodDecalTexturePrefixes", values.BloodDecalTexturePrefixes },
		{ "EnableBloodPools", b(values.EnableBloodPools) },
	});
}

void TerrainPhysics::DrawSettings()
{
	ImGui::TextWrapped("%s", T(TKEY("intro"), "These controls edit Data/SKSE/Plugins/TerrainPhysics.ini. Terrain Physics reloads the file while EnableLiveReload is 1."));

	if (ImGui::Button(T(TKEY("reload"), "Reload from INI"))) {
		ReadFromIni();
	}
	Util::HoverTip(T(TKEY("reload_tooltip"), "Reads TerrainPhysics.ini again."));
	ImGui::SameLine();
	if (ImGui::Button(T(TKEY("reset"), "Reset to Defaults"))) {
		values = Settings{};
		WriteAll();
	}
	Util::HoverTip(T(TKEY("reset_tooltip"), "Writes the default Terrain Physics values to TerrainPhysics.ini."));

	if (!liveReload) {
		ImGui::TextWrapped("%s", T(TKEY("live_reload_off"), "EnableLiveReload is 0 in the INI file. Changes apply after the next game restart."));
	}

	const auto Check = [&](const char* a_label, bool& a_value, const char* a_key, const char* a_tooltip = nullptr) {
		if (ImGui::Checkbox(a_label, &a_value))
			WriteKey(a_key, a_value ? "1" : "0");
		if (a_tooltip)
			Util::HoverTip(a_tooltip);
	};
	const auto Slider = [&](const char* a_label, float& a_value, float a_min, float a_max, const char* a_key, const char* a_format = "%.2f", const char* a_tooltip = nullptr) {
		ImGui::SliderFloat(a_label, &a_value, a_min, a_max, a_format, ImGuiSliderFlags_AlwaysClamp);
		if (ImGui::IsItemDeactivatedAfterEdit())
			WriteKey(a_key, FormatFloat(a_value));
		if (a_tooltip)
			Util::HoverTip(a_tooltip);
	};
	const auto SliderInt = [&](const char* a_label, int& a_value, int a_min, int a_max, const char* a_key, const char* a_tooltip = nullptr) {
		ImGui::SliderInt(a_label, &a_value, a_min, a_max, "%d", ImGuiSliderFlags_AlwaysClamp);
		if (ImGui::IsItemDeactivatedAfterEdit())
			WriteKey(a_key, std::to_string(a_value));
		if (a_tooltip)
			Util::HoverTip(a_tooltip);
	};
	const auto InputString = [&](const char* a_label, std::string& a_value, const char* a_key, const char* a_hint, const char* a_tooltip = nullptr) {
		ImGui::InputTextWithHint(a_label, a_hint, &a_value);
		if (ImGui::IsItemDeactivatedAfterEdit())
			WriteKey(a_key, a_value);
		if (a_tooltip)
			Util::HoverTip(a_tooltip);
	};

	ImGui::Spacing();

	if (ImGui::CollapsingHeader(T(TKEY("section_terrain"), "Terrain Deformation"), ImGuiTreeNodeFlags_DefaultOpen)) {
		Check(T(TKEY("enable_tessellation"), "Enable Tessellation"), values.EnableTessellation, "EnableTessellation",
			T(TKEY("enable_tessellation_tooltip"), "Master switch for Terrain Physics terrain tessellation and deformation."));
		Slider(T(TKEY("tessellation_max_factor"), "Tessellation Max Factor"), values.TessellationMaxFactor, 8.0f, 128.0f, "TessellationMaxFactor", "%.1f",
			T(TKEY("tessellation_max_factor_tooltip"), "Lower to 32 for a small speed boost. 64 is the default."));
		Slider(T(TKEY("tessellation_target_spacing"), "Tessellation Target Spacing"), values.TessellationTargetSpacing, 0.5f, 8.0f, "TessellationTargetSpacing", "%.2f",
			T(TKEY("tessellation_target_spacing_tooltip"), "World units between tessellated points. 4.0 is a large speed boost; 2.0 is the default."));
		Check(T(TKEY("enable_authored_mesh_deformation"), "Enable Authored Mesh Deformation"), values.EnableAuthoredMeshDeformation, "EnableAuthoredMeshDeformation",
			T(TKEY("enable_authored_mesh_deformation_tooltip"), "Lets snow meshes with the NMN_aSnow name or snow textures take dents."));
		Slider(T(TKEY("authored_mesh_contact_clearance"), "Authored Mesh Contact Clearance"), values.AuthoredMeshContactClearance, 0.0f, 64.0f, "AuthoredMeshContactClearance", "%.1f",
			T(TKEY("authored_mesh_contact_clearance_tooltip"), "How far above a snow mesh a contact can be and still make a dent."));
		Slider(T(TKEY("snow_seam_texels"), "Snow Seam Texels"), values.SnowSeamTexels, 0.0f, 16.0f, "SnowSeamTexels", "%.2f",
			T(TKEY("snow_seam_texels_tooltip"), "Softness of the edge between snow and other ground. 0 gives a hard edge."));
		Check(T(TKEY("enable_extended_actor_range"), "Enable Extended Actor Range"), values.EnableExtendedActorRange, "EnableExtendedActorRange",
			T(TKEY("enable_extended_actor_range_tooltip"), "Lets animals and other actors farther away leave trails."));
		Slider(T(TKEY("actor_stamp_distance"), "Actor Stamp Distance"), values.ActorStampDistance, 512.0f, 8192.0f, "ActorStampDistance", "%.0f",
			T(TKEY("actor_stamp_distance_tooltip"), "How far away actors still leave trails, in world units."));
		SliderInt(T(TKEY("clipmap_levels"), "Clipmap Levels"), values.ClipmapLevels, 1, 4, "ClipmapLevels",
			T(TKEY("clipmap_levels_tooltip"), "Detail of the clipmap. 1 is lower detail with a small speed gain."));
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_snow"), "Snow"), ImGuiTreeNodeFlags_DefaultOpen)) {
		Slider(T(TKEY("snow_raise_height"), "Snow Raise Height"), values.SnowRaiseHeight, 0.0f, 100.0f, "SnowRaiseHeight", "%.1f",
			T(TKEY("snow_raise_height_tooltip"), "General height of the snow surface. 35 is about knee deep."));
		Slider(T(TKEY("snow_trench_depth"), "Snow Trench Depth"), values.SnowTrenchDepth, 0.0f, 1.0f, "SnowTrenchDepth", "%.2f",
			T(TKEY("snow_trench_depth_tooltip"), "How deep legs go into the snow. 1 leaves bare ground."));
		Slider(T(TKEY("snow_reveal_strength"), "Snow Reveal Strength"), values.SnowRevealStrength, 0.0f, 1.0f, "SnowRevealStrength", "%.2f",
			T(TKEY("snow_reveal_strength_tooltip"), "How strongly a footprint reveals the ground under the snow. Lower values show plain snow."));
		Slider(T(TKEY("blend_full_depth"), "Blend Full Depth"), values.BlendFullDepth, 0.0f, 32.0f, "BlendFullDepth", "%.1f");
		Slider(T(TKEY("blend_strength"), "Blend Strength"), values.BlendStrength, 0.0f, 1.0f, "BlendStrength", "%.2f");
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_roads"), "Snow on Roads"))) {
		Check(T(TKEY("exclude_road_snow"), "Exclude Road Snow"), values.ExcludeRoadSnow, "ExcludeRoadSnow",
			T(TKEY("exclude_road_snow_tooltip"), "Removes snow from roads."));
		Slider(T(TKEY("road_snow_margin_texels"), "Road Snow Margin Texels"), values.RoadSnowMarginTexels, -16.0f, 16.0f, "RoadSnowMarginTexels", "%.1f",
			T(TKEY("road_snow_margin_texels_tooltip"), "How close snow comes to the road. Negative values bring snow closer to the road."));
		Slider(T(TKEY("road_snow_seam_texels"), "Road Snow Seam Texels"), values.RoadSnowSeamTexels, 0.0f, 4.0f, "RoadSnowSeamTexels", "%.1f",
			T(TKEY("road_snow_seam_texels_tooltip"), "Softness of the edge where snow meets the road. 0 gives a hard edge."));
		SliderInt(T(TKEY("road_snow_probe_budget"), "Road Snow Probe Budget"), values.RoadSnowProbeBudget, 1, 64, "RoadSnowProbeBudget");
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_sparkle"), "Snow Sparkle"))) {
		Check(T(TKEY("snow_sparkle"), "Snow Sparkle"), values.SnowSparkle, "SnowSparkle",
			T(TKEY("snow_sparkle_tooltip"), "Turns kicked snow particles on or off."));
		Slider(T(TKEY("snow_sparkle_rate"), "Flakes Per Second"), values.SnowSparkleRate, 0.0f, 3000.0f, "SnowSparkleRate", "%.0f");
		Slider(T(TKEY("snow_sparkle_full_speed"), "Full Speed"), values.SnowSparkleFullSpeed, 50.0f, 1000.0f, "SnowSparkleFullSpeed", "%.0f",
			T(TKEY("snow_sparkle_full_speed_tooltip"), "Speed at which the particle rate reaches its full value."));
		Slider(T(TKEY("snow_sparkle_min_speed"), "Minimum Speed"), values.SnowSparkleMinSpeed, 0.0f, 400.0f, "SnowSparkleMinSpeed", "%.0f",
			T(TKEY("snow_sparkle_min_speed_tooltip"), "No flakes are thrown below this speed."));
		Slider(T(TKEY("snow_sparkle_size"), "Flake Size"), values.SnowSparkleSize, 0.1f, 5.0f, "SnowSparkleSize");
		Slider(T(TKEY("snow_sparkle_life"), "Flake Life"), values.SnowSparkleLife, 0.1f, 5.0f, "SnowSparkleLife", "%.2f",
			T(TKEY("snow_sparkle_life_tooltip"), "How long one flake lives, in seconds."));
		Slider(T(TKEY("snow_sparkle_throw"), "Forward Throw"), values.SnowSparkleThrow, 0.0f, 2000.0f, "SnowSparkleThrow", "%.0f");
		Slider(T(TKEY("snow_sparkle_rise"), "Rise"), values.SnowSparkleRise, 0.0f, 1000.0f, "SnowSparkleRise", "%.0f");
		Slider(T(TKEY("snow_sparkle_inherit"), "Velocity Inherit"), values.SnowSparkleInherit, 0.0f, 1.0f, "SnowSparkleInherit", "%.2f",
			T(TKEY("snow_sparkle_inherit_tooltip"), "How much of your own speed a flake carries away, from 0 to 1."));
		Slider(T(TKEY("snow_sparkle_gravity"), "Gravity"), values.SnowSparkleGravity, 0.0f, 2000.0f, "SnowSparkleGravity", "%.0f");
		Slider(T(TKEY("snow_sparkle_drag"), "Air Drag"), values.SnowSparkleDrag, 0.0f, 20.0f, "SnowSparkleDrag", "%.2f");
		Slider(T(TKEY("snow_sparkle_swirl"), "Swirl"), values.SnowSparkleSwirl, 0.0f, 500.0f, "SnowSparkleSwirl", "%.0f",
			T(TKEY("snow_sparkle_swirl_tooltip"), "Sideways wander of a flake on the way down."));
		Slider(T(TKEY("snow_sparkle_brightness"), "Brightness"), values.SnowSparkleBrightness, 0.0f, 2.0f, "SnowSparkleBrightness", "%.2f",
			T(TKEY("snow_sparkle_brightness_tooltip"), "Multiplies the scene light. It is a scale, not an absolute value."));
		Slider(T(TKEY("snow_sparkle_opacity"), "Opacity"), values.SnowSparkleOpacity, 0.0f, 1.0f, "SnowSparkleOpacity", "%.2f");
		Slider(T(TKEY("snow_sparkle_shape"), "Shape"), values.SnowSparkleShape, 0.0f, 1.0f, "SnowSparkleShape", "%.2f",
			T(TKEY("snow_sparkle_shape_tooltip"), "Strength of the ragged snowflake silhouette. 0 gives plain soft motes."));
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_impacts"), "Magic, Shouts and Explosions"))) {
		Check(T(TKEY("enable_magic_impacts"), "Enable Magic Impacts"), values.EnableMagicImpacts, "EnableMagicImpacts");
		Check(T(TKEY("enable_shout_impacts"), "Enable Shout Impacts"), values.EnableShoutImpacts, "EnableShoutImpacts");
		Check(T(TKEY("enable_explosion_impacts"), "Enable Explosion Impacts"), values.EnableExplosionImpacts, "EnableExplosionImpacts");
		Slider(T(TKEY("magic_impact_radius"), "Magic Impact Radius"), values.MagicImpactRadius, 5.0f, 256.0f, "MagicImpactRadius", "%.0f");
		Slider(T(TKEY("magic_impact_depth"), "Magic Impact Depth"), values.MagicImpactDepth, 0.0f, 64.0f, "MagicImpactDepth", "%.1f");
		Slider(T(TKEY("shout_impact_range"), "Shout Impact Range"), values.ShoutImpactRange, 100.0f, 5000.0f, "ShoutImpactRange", "%.0f");
		Slider(T(TKEY("shout_impact_width"), "Shout Impact Width"), values.ShoutImpactWidth, 0.1f, 5.0f, "ShoutImpactWidth", "%.2f");
		Slider(T(TKEY("shout_impact_depth"), "Shout Impact Depth"), values.ShoutImpactDepth, 0.0f, 100.0f, "ShoutImpactDepth", "%.1f");
		Slider(T(TKEY("explosion_impact_radius_scale"), "Explosion Radius Scale"), values.ExplosionImpactRadiusScale, 0.1f, 2.0f, "ExplosionImpactRadiusScale", "%.2f");
		Slider(T(TKEY("explosion_impact_max_radius"), "Explosion Max Radius"), values.ExplosionImpactMaxRadius, 32.0f, 1024.0f, "ExplosionImpactMaxRadius", "%.0f");
		Slider(T(TKEY("explosion_impact_depth"), "Explosion Impact Depth"), values.ExplosionImpactDepth, 0.0f, 100.0f, "ExplosionImpactDepth", "%.1f");
		Slider(T(TKEY("magic_impact_rim_scale"), "Magic Rim Scale"), values.MagicImpactRimScale, 0.0f, 2.0f, "MagicImpactRimScale", "%.2f");
		Slider(T(TKEY("magic_impact_snow_melt"), "Magic Snow Melt"), values.MagicImpactSnowMelt, 0.0f, 2.0f, "MagicImpactSnowMelt", "%.2f");
		Slider(T(TKEY("heat_max_radius"), "Heat Max Radius"), values.HeatMaxRadius, 32.0f, 1024.0f, "HeatMaxRadius", "%.0f");
		Slider(T(TKEY("arrow_impact_radius"), "Arrow Impact Radius"), values.ArrowImpactRadius, 0.0f, 32.0f, "ArrowImpactRadius", "%.1f");
		Slider(T(TKEY("arrow_impact_depth"), "Arrow Impact Depth"), values.ArrowImpactDepth, 0.0f, 16.0f, "ArrowImpactDepth", "%.1f");
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_objects"), "Objects"))) {
		Check(T(TKEY("enable_object_stamps"), "Enable Object Stamps"), values.EnableObjectStamps, "EnableObjectStamps",
			T(TKEY("enable_object_stamps_tooltip"), "Dropped gear, spent arrows and thrown weapons press into the ground."));
		Slider(T(TKEY("object_stamp_interval"), "Object Stamp Interval"), values.ObjectStampInterval, 0.01f, 2.0f, "ObjectStampInterval", "%.2f");
		Slider(T(TKEY("object_stamp_radius_scale"), "Radius Scale"), values.ObjectStampRadiusScale, 0.1f, 5.0f, "ObjectStampRadiusScale", "%.2f",
			T(TKEY("object_stamp_radius_scale_tooltip"), "Multiplier on an object's own bound radius. Above 1 makes a dent wider than the object."));
		Slider(T(TKEY("object_stamp_depth_scale"), "Depth Scale"), values.ObjectStampDepthScale, 0.0f, 20.0f, "ObjectStampDepthScale", "%.2f");
		SliderInt(T(TKEY("object_full_size_radius"), "Full Size Radius"), values.ObjectFullSizeRadius, 10, 256, "ObjectFullSizeRadius",
			T(TKEY("object_full_size_radius_tooltip"), "Radius at which an object presses to full depth."));
		SliderInt(T(TKEY("object_contact_tolerance"), "Contact Tolerance"), values.ObjectContactTolerance, 0, 100, "ObjectContactTolerance",
			T(TKEY("object_contact_tolerance_tooltip"), "How far above the ground an object may sit and still count as touching it."));
		Slider(T(TKEY("object_sink_limit"), "Sink Limit"), values.ObjectSinkLimit, 0.0f, 300.0f, "ObjectSinkLimit", "%.0f",
			T(TKEY("object_sink_limit_tooltip"), "How far below the snow an object may be and still leave a mark."));
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_heat"), "Heat Sources"))) {
		Check(T(TKEY("enable_heat_sources"), "Enable Heat Sources"), values.EnableHeatSources, "EnableHeatSources");
		InputString(T(TKEY("heat_keywords"), "Heat Keywords"), values.HeatKeywords, "HeatKeywords", "hhsteps, fire, campfire",
			T(TKEY("heat_keywords_tooltip"), "Comma-separated keywords that melt snow."));
		Slider(T(TKEY("heat_radius"), "Heat Radius"), values.HeatRadius, 0.5f, 16.0f, "HeatRadius", "%.2f");
		Slider(T(TKEY("heat_radius_scale"), "Heat Radius Scale"), values.HeatRadiusScale, 0.0f, 5.0f, "HeatRadiusScale", "%.2f");
		Slider(T(TKEY("heat_melt_per_second"), "Melt Per Second"), values.HeatMeltPerSecond, 0.0f, 10.0f, "HeatMeltPerSecond", "%.2f");
		Slider(T(TKEY("heat_melt_depth_scale"), "Melt Depth Scale"), values.HeatMeltDepthScale, 0.0f, 3.0f, "HeatMeltDepthScale", "%.2f",
			T(TKEY("heat_melt_depth_scale_tooltip"), "1 is ground level."));
		Slider(T(TKEY("heat_shoulder"), "Heat Shoulder"), values.HeatShoulder, 0.0f, 1.0f, "HeatShoulder", "%.2f",
			T(TKEY("heat_shoulder_tooltip"), "Softness of the melted edge. Low values are soft."));
		Check(T(TKEY("heat_from_torches"), "Heat From Torches"), values.HeatFromTorches, "HeatFromTorches",
			T(TKEY("heat_from_torches_tooltip"), "A torch in an actor's hand melts snow."));
		Slider(T(TKEY("heat_torch_radius"), "Torch Radius"), values.HeatTorchRadius, 0.0f, 300.0f, "HeatTorchRadius", "%.0f");
		Slider(T(TKEY("heat_torch_scale"), "Torch Scale"), values.HeatTorchScale, 0.0f, 2.0f, "HeatTorchScale", "%.2f");
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_weather"), "Weather"))) {
		Check(T(TKEY("enable_weather"), "Enable Weather"), values.EnableWeather, "EnableWeather",
			T(TKEY("enable_weather_tooltip"), "Rain and snow soften the ground over time. Sun hardens it."));
		Check(T(TKEY("snow_raise_weather"), "Snow Raise Over Time"), values.SnowRaiseWeather, "SnowRaiseWeather",
			T(TKEY("snow_raise_weather_tooltip"), "Snow accumulates over time. Needs Snow Raise Height of 50 or higher, or the snow stays shallow."));
		Slider(T(TKEY("weather_fill_per_second"), "Fill Per Second"), values.WeatherFillPerSecond, 0.0f, 1.0f, "WeatherFillPerSecond", "%.2f");
		Slider(T(TKEY("weather_soften_hours"), "Soften Hours"), values.WeatherSoftenHours, 0.1f, 24.0f, "WeatherSoftenHours", "%.1f",
			T(TKEY("weather_soften_hours_tooltip"), "Game hours of precipitation to reach fully soft ground."));
		Slider(T(TKEY("weather_firm_hours"), "Firm Hours"), values.WeatherFirmHours, 0.1f, 24.0f, "WeatherFirmHours", "%.1f",
			T(TKEY("weather_firm_hours_tooltip"), "Game hours of dry weather to reach fully firm ground."));
		Slider(T(TKEY("weather_snow_soften"), "Snow Soften"), values.WeatherSnowSoften, 0.0f, 5.0f, "WeatherSnowSoften", "%.2f");
		Slider(T(TKEY("weather_rain_soften"), "Rain Soften"), values.WeatherRainSoften, 0.0f, 5.0f, "WeatherRainSoften", "%.2f");
		Slider(T(TKEY("weather_cloudy_firm_scale"), "Cloudy Firm Scale"), values.WeatherCloudyFirmScale, 0.0f, 1.0f, "WeatherCloudyFirmScale", "%.2f",
			T(TKEY("weather_cloudy_firm_scale_tooltip"), "How fast ground dries under cloud, as a fraction of clear weather."));
		Slider(T(TKEY("weather_soft_depth_scale"), "Soft Depth Scale"), values.WeatherSoftDepthScale, 0.0f, 2.0f, "WeatherSoftDepthScale", "%.2f",
			T(TKEY("weather_soft_depth_scale_tooltip"), "Depth multiplier at fully soft ground. 1.0 turns depth modulation off."));
		Slider(T(TKEY("weather_firm_depth_scale"), "Firm Depth Scale"), values.WeatherFirmDepthScale, 0.0f, 2.0f, "WeatherFirmDepthScale", "%.2f");
		Slider(T(TKEY("weather_soft_decay_scale"), "Soft Decay Scale"), values.WeatherSoftDecayScale, 0.5f, 1.0f, "WeatherSoftDecayScale", "%.2f");
		Slider(T(TKEY("weather_firm_decay_scale"), "Firm Decay Scale"), values.WeatherFirmDecayScale, 0.5f, 1.0f, "WeatherFirmDecayScale", "%.2f");
	}

	if (ImGui::CollapsingHeader(T(TKEY("section_blood"), "Blood on Snow"))) {
		Check(T(TKEY("enable_blood_decals"), "Enable Blood Decals"), values.EnableBloodDecals, "EnableBloodDecals");
		InputString(T(TKEY("blood_decal_texture_prefixes"), "Blood Decal Texture Prefixes"), values.BloodDecalTexturePrefixes, "BloodDecalTexturePrefixes", "blood,decalsblood,bigspatter",
			T(TKEY("blood_decal_texture_prefixes_tooltip"), "Comma-separated texture name prefixes that count as blood."));
		Check(T(TKEY("enable_blood_pools"), "Enable Blood Pools"), values.EnableBloodPools, "EnableBloodPools");
	}

	ImGui::Spacing();
	ImGui::TextWrapped("%s", T(TKEY("surfaces_note"), "Per-texture footprint depth, radius and edge shape are in TerrainPhysics/Surfaces.ini files, not on this page."));
}

#undef I18N_KEY_PREFIX
