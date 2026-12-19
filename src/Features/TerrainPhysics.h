#pragma once

#include <string>
#include <utility>
#include <vector>

/**
 * @brief Settings page for Dynamic Terrain Deformation (NMN_DeformableTerrain).
 *
 * DTD keeps its options in its own INI file, so this page reads and writes
 * Data/SKSE/Plugins/NMN_DeformableTerrain.ini instead of the Nymphs Shader settings JSON.
 */
struct DeformableTerrain : Feature
{
	virtual std::string GetName() override { return "Deformable Terrain"; }
	virtual std::string GetDisplayName() override { return T("feature.deformable_terrain.name", "Deformable Terrain"); }
	virtual std::string GetShortName() override { return "DeformableTerrain"; }
	virtual std::string_view GetCategory() const override { return FeatureCategories::kLandscapeAndTextures; }
	virtual std::pair<std::string, std::vector<std::string>> GetFeatureSummary() override
	{
		return { T("feature.deformable_terrain.description", "Changes the options of Dynamic Terrain Deformation (NMN_DeformableTerrain): snow depth, footprints, snow sparkle, impacts, heat melting and weather effects."),
			{ T("feature.deformable_terrain.key_feature_1", "Edits the DTD INI file from the shader menu"),
				T("feature.deformable_terrain.key_feature_2", "Changes apply live while DTD live reload is on"),
				T("feature.deformable_terrain.key_feature_3", "Snow, roads, sparkle, impacts, objects, heat, weather and blood controls") } };
	}
	virtual bool UsesMainSettings() const override { return false; }
	virtual const char* GetUnavailableMessage() const override;
	virtual void PostPostLoad() override;
	virtual void DrawSettings() override;

	struct Settings
	{
		// Terrain deformation
		bool EnableTessellation = true;
		float TessellationMaxFactor = 64.0f;
		float TessellationTargetSpacing = 2.0f;
		bool EnableAuthoredMeshDeformation = true;
		float AuthoredMeshContactClearance = 16.0f;
		float SnowSeamTexels = 2.5f;
		bool EnableExtendedActorRange = true;
		float ActorStampDistance = 2304.0f;
		int ClipmapLevels = 2;
		// Snow
		float SnowRaiseHeight = 35.0f;
		float SnowTrenchDepth = 0.35f;
		float SnowRevealStrength = 0.4f;
		float BlendFullDepth = 4.0f;
		float BlendStrength = 0.45f;
		// Snow on roads
		bool ExcludeRoadSnow = true;
		float RoadSnowMarginTexels = -1.0f;
		float RoadSnowSeamTexels = 1.0f;
		int RoadSnowProbeBudget = 12;
		// Snow sparkle
		bool SnowSparkle = true;
		float SnowSparkleRate = 500.0f;
		float SnowSparkleFullSpeed = 350.0f;
		float SnowSparkleMinSpeed = 40.0f;
		float SnowSparkleSize = 1.0f;
		float SnowSparkleLife = 1.0f;
		float SnowSparkleThrow = 500.0f;
		float SnowSparkleRise = 100.0f;
		float SnowSparkleInherit = 1.0f;
		float SnowSparkleGravity = 500.0f;
		float SnowSparkleDrag = 4.2f;
		float SnowSparkleSwirl = 100.0f;
		float SnowSparkleBrightness = 0.5f;
		float SnowSparkleOpacity = 0.5f;
		float SnowSparkleShape = 1.0f;
		// Magic, shouts and explosions
		bool EnableMagicImpacts = true;
		bool EnableShoutImpacts = true;
		bool EnableExplosionImpacts = true;
		float MagicImpactRadius = 50.0f;
		float MagicImpactDepth = 10.0f;
		float ShoutImpactRange = 1200.0f;
		float ShoutImpactWidth = 1.0f;
		float ShoutImpactDepth = 35.0f;
		float ExplosionImpactRadiusScale = 0.5f;
		float ExplosionImpactMaxRadius = 256.0f;
		float ExplosionImpactDepth = 18.0f;
		float MagicImpactRimScale = 0.3f;
		float MagicImpactSnowMelt = 0.5f;
		float HeatMaxRadius = 256.0f;
		float ArrowImpactRadius = 6.0f;
		float ArrowImpactDepth = 2.0f;
		// Objects
		bool EnableObjectStamps = true;
		float ObjectStampInterval = 0.1f;
		float ObjectStampRadiusScale = 1.0f;
		float ObjectStampDepthScale = 5.0f;
		int ObjectFullSizeRadius = 80;
		int ObjectContactTolerance = 10;
		float ObjectSinkLimit = 60.0f;
		// Heat
		bool EnableHeatSources = true;
		std::string HeatKeywords = "hhsteps, fire, campfire, brazier, firepit, candle, torch, forge, smelt, hearth";
		float HeatRadius = 2.5f;
		float HeatRadiusScale = 1.0f;
		float HeatMeltPerSecond = 0.85f;
		float HeatMeltDepthScale = 0.80f;
		float HeatShoulder = 0.20f;
		bool HeatFromTorches = true;
		float HeatTorchRadius = 40.0f;
		float HeatTorchScale = 0.45f;
		// Weather
		bool EnableWeather = true;
		bool SnowRaiseWeather = false;
		float WeatherFillPerSecond = 0.06f;
		float WeatherSoftenHours = 1.0f;
		float WeatherFirmHours = 1.0f;
		float WeatherSnowSoften = 1.2f;
		float WeatherRainSoften = 1.2f;
		float WeatherCloudyFirmScale = 0.25f;
		float WeatherSoftDepthScale = 0.35f;
		float WeatherFirmDepthScale = 0.70f;
		float WeatherSoftDecayScale = 0.95f;
		float WeatherFirmDecayScale = 1.0f;
		// Blood on snow
		bool EnableBloodDecals = true;
		std::string BloodDecalTexturePrefixes = "blood,decalsblood,bigspatter";
		bool EnableBloodPools = true;
	};
	Settings values;
	bool liveReload = true;

	/** @brief Re-reads the DTD INI file into `values`. */
	void ReadFromIni();
	/** @brief Writes one DTD INI key and keeps the rest of the file unchanged. */
	void WriteKey(const char* a_key, const std::string& a_value) const;
	/** @brief Writes several DTD INI keys in one pass, keeping the rest of the file unchanged. */
	void WriteKeys(const std::vector<std::pair<std::string, std::string>>& a_values) const;
	/** @brief Writes every setting in `values` to the DTD INI file. */
	void WriteAll() const;

private:
	void RefreshAvailability() const;
	mutable std::string unavailableMessage;
	mutable bool availabilityChecked = false;
};
