#include "PerformancePresets.h"

#include "Globals.h"
#include "State.h"
#include "Features/FootstepParticles.h"
#include "Features/FurShells.h"
#include "Features/GrassCollision.h"
#include "Features/ScreenSpaceGI.h"
#include "Features/ScreenSpaceShadows.h"
#include "Features/Upscaling.h"
#include "Features/VolumetricLighting.h"
#include "Features/WetnessEffects.h"

namespace
{
	template <class Fn>
	void Touch(Feature& a_feature, Fn&& a_apply)
	{
		if (!a_feature.loaded)
			return;
		a_apply();
		globals::state->CheckFeatureSettingsChanged(&a_feature);
	}
}

void PerformancePresets::Apply(int a_level)
{
	const bool low = a_level == kLow;
	const bool high = a_level == kHigh;

	Touch(globals::features::upscaling, [&] {
		// 0 Native AA, 1 Quality, 2 Balanced, 3 Performance, 4 Ultra Performance
		globals::features::upscaling.settings.qualityMode = low ? 3u : (high ? 1u : 2u);
	});

	Touch(globals::features::screenSpaceGI, [&] {
		auto& s = globals::features::screenSpaceGI.settings;
		s.Enabled = !low;
		if (low) {
			s.NumSlices = 2u;
			s.NumSteps = 4u;
			s.ResolutionMode = 2;
		} else if (high) {
			s.NumSlices = 4u;
			s.NumSteps = 8u;
			s.ResolutionMode = 1;
		} else {
			s.NumSlices = 4u;
			s.NumSteps = 6u;
			s.ResolutionMode = 1;
		}
	});

	Touch(globals::features::screenSpaceShadows, [&] {
		auto& b = globals::features::screenSpaceShadows.bendSettings;
		b.Enable = low ? 0u : 1u;
		b.SampleCount = high ? 2u : 1u;
	});

	Touch(globals::features::volumetricLighting, [&] {
		auto& s = globals::features::volumetricLighting.settings;
		s.ExteriorEnabled = !low;
		s.InteriorEnabled = !low;
		const int32_t quality = low ? 0 : (high ? 2 : 1);
		s.ExteriorQuality = quality;
		s.InteriorQuality = quality;
	});

	Touch(globals::features::grassCollision, [&] {
		globals::features::grassCollision.settings.EnableGrassCollision = !low;
	});

	Touch(globals::features::wetnessEffects, [&] {
		globals::features::wetnessEffects.settings.EnableWetnessEffects = low ? 0u : 1u;
	});

	Touch(globals::features::furShells, [&] {
		auto& s = globals::features::furShells.settings;
		s.Enabled = !low;
		s.ShellCount = high ? 12u : 8u;
	});

	Touch(globals::features::footstepParticles, [&] {
		globals::features::footstepParticles.settings.Enabled = !low;
	});
}
