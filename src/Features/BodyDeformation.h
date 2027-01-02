#pragma once

#include "Feature.h"

// Body Deformation: blends dual-quaternion skinning into chosen bones so joints and soft parts keep
// their volume. Ported from Better Body Deformation by asdasdduck (GPL-3.0),
// https://github.com/asdasdduck/Better-Body-Deformation
struct BodyDeformation : public Feature
{
	virtual inline std::string GetName() override { return "Body Deformation"; }
	virtual std::string GetDisplayName() override { return T("feature.body_deformation.name", "Body Deformation"); }
	virtual inline std::string GetShortName() override { return "BodyDeformation"; }
	virtual std::string_view GetCategory() const override { return FeatureCategories::kCharacters; }
	virtual std::pair<std::string, std::vector<std::string>> GetFeatureSummary() override
	{
		return {
			T("feature.body_deformation.description", "Keeps joints and soft body parts from collapsing when they bend or twist."),
			{ T("feature.body_deformation.key_feature_1", "Dual-quaternion skinning blended per bone"),
				T("feature.body_deformation.key_feature_2", "Works on any body that uses the standard skeleton") }
		};
	}

	virtual bool inline IsCore() const override { return true; }
	virtual void PostPostLoad() override;

	virtual void RestoreDefaultSettings() override;
	virtual void LoadSettings(json& o_json) override;
	virtual void SaveSettings(json& o_json) override;
	virtual void DrawSettings() override;

	struct Settings
	{
		bool enabled = true;
		// Bone name -> how much of the dual-quaternion result is used, 0 to 1.
		std::map<std::string, float> boneStrengths{
			{ "L Breast01", 1.0f }, { "L Breast02", 1.0f }, { "L Breast03", 1.0f },
			{ "R Breast01", 1.0f }, { "R Breast02", 1.0f }, { "R Breast03", 1.0f },
			{ "NPC Belly", 0.3f }, { "NPC Pelvis [Pelv]", 0.15f },
			{ "NPC L Butt", 0.5f }, { "NPC R Butt", 0.5f },
			{ "NPC L Thigh [LThg]", 0.35f }, { "NPC R Thigh [RThg]", 0.35f },
			{ "NPC L Calf [LClf]", 0.25f }, { "NPC R Calf [RClf]", 0.25f },
			{ "NPC L Clavicle [LClv]", 0.5f }, { "NPC R Clavicle [RClv]", 0.5f },
			{ "NPC L UpperArm [LUar]", 0.4f }, { "NPC R UpperArm [RUar]", 0.4f },
			{ "NPC L UpperarmTwist1 [LUt1]", 0.2f }, { "NPC R UpperarmTwist1 [RUt1]", 0.2f },
			{ "NPC L Forearm [LLar]", 0.6f }, { "NPC R Forearm [RLar]", 0.6f },
		};
	};

	Settings settings;
};
