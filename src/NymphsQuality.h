#pragma once

/**
 * @brief One quality level for game settings, AnvilLOD layers and shader features,
 * driven by Data/SKSE/Plugins/NymphsQuality/levels.json, shown under System > Settings > Nymphs Quality.
 */
namespace NymphsQuality
{
	/** @brief Reads levels.json and the chosen level, adds the menu page, then re-applies what does not persist by itself. */
	void OnDataLoaded();

	/** @brief Re-applies the chosen level's game and AnvilLOD settings after a load or new game. */
	void OnGameLoaded();
}
