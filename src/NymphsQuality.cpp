#include "NymphsQuality.h"

#include <fstream>

#include "Feature.h"
#include "Globals.h"
#include "NativeMenu/Vendor/VanillaSettingsEngine.h"
#include "State.h"

namespace NymphsQuality
{
	namespace
	{
		const std::filesystem::path kLevelsFile{ "Data/SKSE/Plugins/NymphsQuality/levels.json" };
		const std::filesystem::path kStateFile{ "Data/SKSE/Plugins/NymphsQuality/state.txt" };
		const std::filesystem::path kAnvilIni{ "Data/SKSE/Plugins/AnvilLOD.ini" };

		struct Row
		{
			std::string name, type, key, feature, note;
			std::vector<double> values;
			std::vector<std::string> show;
		};
		struct Section
		{
			std::string name;
			std::vector<Row> rows;
		};

		std::mutex lock;
		std::vector<std::string> levels;
		std::vector<Section> sections;
		std::string title, subtitle;
		int chosen = -1;  // the level last picked in the menu; -1 until the player picks one

		void ReadFiles()
		{
			std::scoped_lock guard{ lock };
			levels.clear();
			sections.clear();
			chosen = -1;
			try {
				std::ifstream in{ kLevelsFile };
				if (!in)
					return;
				const auto data = json::parse(in, nullptr, true, true);
				levels = data.at("levels").get<std::vector<std::string>>();
				title = data.value("title", "");
				subtitle = data.value("subtitle", "");
				for (const auto& s : data.at("sections")) {
					Section section{ s.at("name").get<std::string>(), {} };
					for (const auto& r : s.at("rows")) {
						Row row;
						row.name = r.at("name").get<std::string>();
						row.type = r.at("type").get<std::string>();
						row.key = r.at("key").get<std::string>();
						row.feature = r.value("feature", "");
						row.note = r.value("note", "");
						row.values = r.at("values").get<std::vector<double>>();
						row.show = r.value("show", std::vector<std::string>{});
						if (row.values.size() != levels.size() || (!row.show.empty() && row.show.size() != levels.size())) {
							logger::warn("[NymphsQuality] '{}' needs one value per level, skipped", row.name);
							continue;
						}
						section.rows.push_back(std::move(row));
					}
					sections.push_back(std::move(section));
				}
				std::ifstream state{ kStateFile };
				if (state >> chosen; !state || chosen < 0 || chosen >= static_cast<int>(levels.size()))
					chosen = -1;
			} catch (const std::exception& e) {
				logger::error("[NymphsQuality] Could not read {}: {}", kLevelsFile.string(), e.what());
				levels.clear();
				sections.clear();
				chosen = -1;
			}
		}

		std::string Format(double value)
		{
			return std::abs(value - std::round(value)) < 0.001 ? std::format("{:.0f}", value) : std::format("{:.2f}", value);
		}

		bool Same(double a, double b) { return std::abs(a - b) < 0.01; }

		// ---- game settings -------------------------------------------------

		RE::Setting* GameSetting(const std::string& key)
		{
			if (auto* prefs = RE::INIPrefSettingCollection::GetSingleton())
				if (auto* setting = prefs->GetSetting(key.c_str()))
					return setting;
			auto* ini = RE::INISettingCollection::GetSingleton();
			return ini ? ini->GetSetting(key.c_str()) : nullptr;
		}

		std::optional<double> ReadGame(const Row& row)
		{
			auto* s = GameSetting(row.key);
			if (!s)
				return std::nullopt;
			switch (s->GetType()) {
			case RE::Setting::Type::kFloat:
				return s->data.f;
			case RE::Setting::Type::kInteger:
				return s->data.i;
			case RE::Setting::Type::kUnsignedInteger:
				return s->data.u;
			case RE::Setting::Type::kBool:
				return s->data.b ? 1.0 : 0.0;
			default:
				return std::nullopt;
			}
		}

		void WriteGame(const Row& row, double value)
		{
			auto* s = GameSetting(row.key);
			if (!s)
				return;
			switch (s->GetType()) {
			case RE::Setting::Type::kFloat:
				s->data.f = static_cast<float>(value);
				break;
			case RE::Setting::Type::kInteger:
				s->data.i = static_cast<std::int32_t>(value);
				break;
			case RE::Setting::Type::kUnsignedInteger:
				s->data.u = static_cast<std::uint32_t>(value);
				break;
			case RE::Setting::Type::kBool:
				s->data.b = value != 0.0;
				break;
			default:
				break;
			}
		}

		// ---- AnvilLOD.ini [Layers] (AnvilLOD re-reads it while the game runs) ----

		std::string Trim(const std::string& s)
		{
			const auto a = s.find_first_not_of(" \t\r\n");
			if (a == std::string::npos)
				return {};
			return s.substr(a, s.find_last_not_of(" \t\r\n") - a + 1);
		}

		std::vector<std::string> ReadLines()
		{
			std::vector<std::string> lines;
			std::ifstream in{ kAnvilIni, std::ios::binary };
			for (std::string line; std::getline(in, line);) {
				if (!line.empty() && line.back() == '\r')
					line.pop_back();
				lines.push_back(line);
			}
			return lines;
		}

		std::optional<double> ReadAnvil(const Row& row)
		{
			if (!std::filesystem::exists(kAnvilIni))
				return std::nullopt;
			for (const auto& line : ReadLines()) {
				const auto eq = line.find('=');
				if (eq != std::string::npos && _stricmp(Trim(line.substr(0, eq)).c_str(), row.key.c_str()) == 0)
					return std::atof(Trim(line.substr(eq + 1)).c_str());
			}
			// AnvilLOD's own default: every layer drawn, all four grass density tiers.
			return _stricmp(row.key.c_str(), "iGrassTiers") == 0 ? 4.0 : 1.0;
		}

		void WriteAnvil(const std::vector<std::pair<std::string, double>>& values)
		{
			if (values.empty() || !std::filesystem::exists(kAnvilIni))
				return;
			auto lines = ReadLines();
			auto header = std::ranges::find_if(lines, [](const auto& l) { return _stricmp(Trim(l).c_str(), "[Layers]") == 0; });
			if (header == lines.end()) {
				lines.push_back("");
				lines.push_back("[Layers]");
				header = std::prev(lines.end());
			}
			const auto first = static_cast<std::size_t>(header - lines.begin()) + 1;
			for (const auto& [key, value] : values) {
				const auto text = std::format("{}={}", key, Format(value));
				bool found = false;
				for (std::size_t i = first; i < lines.size() && !Trim(lines[i]).starts_with("["); ++i) {
					const auto eq = lines[i].find('=');
					if (eq != std::string::npos && _stricmp(Trim(lines[i].substr(0, eq)).c_str(), key.c_str()) == 0) {
						lines[i] = text;
						found = true;
					}
				}
				if (!found)
					lines.insert(lines.begin() + first, text);
			}
			std::ofstream out{ kAnvilIni, std::ios::binary | std::ios::trunc };
			for (const auto& line : lines)
				out << line << "\r\n";
		}

		// ---- shader features -------------------------------------------------

		Feature* FindFeature(const std::string& shortName)
		{
			for (auto* feature : Feature::GetFeatureList())
				if (feature->loaded && feature->GetShortName() == shortName)
					return feature;
			return nullptr;
		}

		std::optional<double> ReadShader(const Row& row)
		{
			auto* feature = FindFeature(row.feature);
			if (!feature)
				return std::nullopt;
			json current;
			feature->SaveSettings(current);
			const auto it = current.find(row.key);
			if (it == current.end())
				return std::nullopt;
			if (it->is_boolean())
				return it->get<bool>() ? 1.0 : 0.0;
			return it->is_number() ? std::optional{ it->get<double>() } : std::nullopt;
		}

		std::optional<double> Read(const Row& row)
		{
			if (row.type == "game")
				return ReadGame(row);
			if (row.type == "anvil")
				return ReadAnvil(row);
			if (row.type == "shader")
				return ReadShader(row);
			return std::nullopt;
		}

		/** @brief Main thread only: the shader features rebuild render resources from these. */
		void ApplyLevel(int level, bool includeShader)
		{
			std::scoped_lock guard{ lock };
			if (level < 0 || level >= static_cast<int>(levels.size()))
				return;
			std::vector<std::pair<std::string, double>> anvil;
			std::map<std::string, std::vector<const Row*>> shader;
			for (const auto& section : sections) {
				for (const auto& row : section.rows) {
					if (row.type == "game")
						WriteGame(row, row.values[level]);
					else if (row.type == "anvil")
						anvil.emplace_back(row.key, row.values[level]);
					else if (row.type == "shader")
						shader[row.feature].push_back(&row);
				}
			}
			WriteAnvil(anvil);
			if (!includeShader)
				return;
			for (const auto& [name, rows] : shader) {
				auto* feature = FindFeature(name);
				if (!feature)
					continue;
				try {
					json settings;
					feature->SaveSettings(settings);
					for (const auto* row : rows) {
						auto it = settings.find(row->key);
						if (it == settings.end()) {
							logger::warn("[NymphsQuality] {} has no setting '{}'", name, row->key);
							continue;
						}
						const auto value = row->values[level];
						if (it->is_boolean())
							*it = value != 0.0;
						else if (it->is_number_float())
							*it = value;
						else
							*it = static_cast<std::int64_t>(value);
					}
					feature->LoadSettings(settings);
				} catch (const std::exception& e) {
					logger::warn("[NymphsQuality] Could not apply to {}: {}", name, e.what());
				}
			}
			globals::state->Save();
			logger::info("[NymphsQuality] Applied level {}", levels[level]);
		}

		// ---- System > Settings page -----------------------------------------

		namespace Engine = NativeMenu::Vendor::VanillaSettingsEngine;

		// Reading a value can open AnvilLOD.ini or serialise a shader feature, and the menu
		// asks every frame, so the page works from a copy refreshed twice a second.
		std::vector<std::vector<std::string>> shown;
		int shownLevel = -1;
		std::chrono::steady_clock::time_point shownAt{};
		int pending = -1;  // level picked in the dropdown, not applied yet

		std::string Display(const Row& row, std::optional<double> value)
		{
			if (!value)
				return "n/a";
			if (!row.show.empty())
				for (std::size_t i = 0; i < row.values.size(); ++i)
					if (Same(row.values[i], *value))
						return row.show[i];
			return Format(*value);
		}

		/** @brief Caller holds the lock. The shown level is the one every readable setting matches, else -1. */
		void Refresh()
		{
			const auto now = std::chrono::steady_clock::now();
			if (!shown.empty() && now - shownAt < std::chrono::milliseconds(500))
				return;
			shownAt = now;
			shown.assign(sections.size(), {});
			std::vector<std::pair<const Row*, double>> read;
			for (std::size_t s = 0; s < sections.size(); ++s) {
				for (const auto& row : sections[s].rows) {
					const auto value = Read(row);
					if (value)
						read.emplace_back(&row, *value);
					shown[s].push_back(Display(row, value));
				}
			}
			const auto matches = [&](int level) {
				return !read.empty() && std::ranges::all_of(read, [&](const auto& p) { return Same(p.first->values[level], p.second); });
			};
			shownLevel = chosen >= 0 && matches(chosen) ? chosen : -1;
			for (int i = 0; shownLevel < 0 && i < static_cast<int>(levels.size()); ++i)
				if (matches(i))
					shownLevel = i;
		}

		float DropdownValue()
		{
			std::scoped_lock guard{ lock };
			if (pending >= 0)
				return static_cast<float>(pending);
			Refresh();
			return static_cast<float>(shownLevel >= 0 ? shownLevel : static_cast<int>(levels.size()));
		}

		void Pick(float value)
		{
			std::scoped_lock guard{ lock };
			pending = static_cast<int>(value);
		}

		/** @brief Runs once the dropdown settles, so stepping through levels applies only the last. */
		void ApplyPicked(float)
		{
			int level = -1;
			{
				std::scoped_lock guard{ lock };
				level = pending;
				if (level < 0 || level >= static_cast<int>(levels.size())) {
					pending = -1;  // "Custom" is not a level
					return;
				}
				chosen = level;
				std::ofstream state{ kStateFile, std::ios::trunc };
				state << level;
			}
			SKSE::GetTaskInterface()->AddTask([level] {
				ApplyLevel(level, true);
				std::scoped_lock guard{ lock };
				pending = -1;
				shown.clear();
			});
		}

		void Heading(const std::string& tab, const std::string& text)
		{
			if (!text.empty())
				Engine::AddLabel(
					tab, [text](char* buffer, int size) { std::snprintf(buffer, size, "%s", text.c_str()); }, Engine::Align::kCenter);
		}

		void RegisterMenu()
		{
			static bool registered = false;
			std::vector<std::string> options, names;
			std::vector<std::vector<std::string>> rowNames;
			std::string head, sub;
			{
				std::scoped_lock guard{ lock };
				if (registered || levels.empty())
					return;
				registered = true;
				options = levels;
				head = title;
				sub = subtitle;
				for (const auto& section : sections) {
					names.push_back(section.name);
					rowNames.emplace_back();
					for (const auto& row : section.rows)
						rowNames.back().push_back(row.name);
				}
			}
			options.emplace_back("Custom");

			const std::string tab = "Nymphs Quality";
			Heading(tab, head);
			Heading(tab, sub);
			Engine::AddSetting(tab, Engine::Type::kDropdown, "Quality", &DropdownValue, &Pick, 2.0f, options, nullptr, nullptr,
				"Sets everything listed below to one level.", &ApplyPicked);
			for (std::size_t s = 0; s < names.size(); ++s) {
				Heading(tab, names[s]);
				for (std::size_t r = 0; r < rowNames[s].size(); ++r) {
					Engine::AddLabel(tab, [s, r, name = rowNames[s][r]](char* buffer, int size) {
						std::scoped_lock guard{ lock };
						Refresh();
						const bool have = s < shown.size() && r < shown[s].size();
						std::snprintf(buffer, size, "%s:  %s", name.c_str(), have ? shown[s][r].c_str() : "");
					});
				}
			}
		}
	}

	void OnDataLoaded()
	{
		ReadFiles();
		RegisterMenu();
		OnGameLoaded();
	}

	void OnGameLoaded()
	{
		// The shader keeps its own settings; game settings and AnvilLOD's ini (rewritten by a new
		// LOD generation) do not.
		int level = -1;
		{
			std::scoped_lock guard{ lock };
			level = chosen;
		}
		ApplyLevel(level, false);
	}
}
