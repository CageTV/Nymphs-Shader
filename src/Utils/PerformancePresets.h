#pragma once

/** @brief Global Low / Medium / High performance profile applied from the Home tab. */
namespace PerformancePresets
{
	enum : int
	{
		kLow = 0,
		kMedium = 1,
		kHigh = 2,
		kCustom = -1,
	};

	/** @brief Applies the profile to loaded features and marks their settings as changed. */
	void Apply(int a_level);
}
