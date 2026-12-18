#include "EyeShading.h"

#include "Globals.h"
#include "I18n/I18n.h"
#include "Utils/UI.h"

#include <cmath>

NLOHMANN_DEFINE_TYPE_NON_INTRUSIVE_WITH_DEFAULT(
	EyeShading::Settings,
	Enabled,
	CorneaRoughness,
	CorneaReflectance,
	IrisDepth,
	ScleraOcclusion)

namespace
{
	float ClampFinite(float a_value, float a_fallback, float a_min, float a_max)
	{
		if (!std::isfinite(a_value))
			return a_fallback;
		return std::clamp(a_value, a_min, a_max);
	}
}

void EyeShading::Sanitize(Settings& a_settings)
{
	const Settings defaults{};
	a_settings.CorneaRoughness = ClampFinite(a_settings.CorneaRoughness, defaults.CorneaRoughness, kCorneaRoughnessMin, kCorneaRoughnessMax);
	a_settings.CorneaReflectance = ClampFinite(a_settings.CorneaReflectance, defaults.CorneaReflectance, 0.0f, kCorneaReflectanceMax);
	a_settings.IrisDepth = ClampFinite(a_settings.IrisDepth, defaults.IrisDepth, 0.0f, kIrisDepthMax);
	a_settings.ScleraOcclusion = ClampFinite(a_settings.ScleraOcclusion, defaults.ScleraOcclusion, 0.0f, 1.0f);
}

#define I18N_KEY_PREFIX "feature.eye_shading."

void EyeShading::DrawSettings()
{
	ImGui::Checkbox(T(TKEY("enabled"), "Enabled"), &settings.Enabled);

	Util::DisableGuard disable(!settings.Enabled);

	ImGui::SeparatorText(T(TKEY("cornea"), "Cornea"));
	ImGui::SliderFloat(T(TKEY("cornea_roughness"), "Cornea Roughness"), &settings.CorneaRoughness, kCorneaRoughnessMin, kCorneaRoughnessMax, "%.3f", ImGuiSliderFlags_AlwaysClamp);
	if (auto _tt = Util::HoverTooltipWrapper())
		ImGui::Text("%s", T(TKEY("cornea_roughness_tooltip"), "Lower values give smaller, sharper highlights and clearer reflections."));
	ImGui::SliderFloat(T(TKEY("cornea_reflectance"), "Cornea Reflectance"), &settings.CorneaReflectance, 0.0f, kCorneaReflectanceMax, "%.2f", ImGuiSliderFlags_AlwaysClamp);
	if (auto _tt = Util::HoverTooltipWrapper())
		ImGui::Text("%s", T(TKEY("cornea_reflectance_tooltip"), "Scales the cornea's reflectance. 1.0 matches a real cornea."));

	ImGui::SeparatorText(T(TKEY("iris"), "Iris"));
	ImGui::SliderFloat(T(TKEY("iris_depth"), "Iris Depth"), &settings.IrisDepth, 0.0f, kIrisDepthMax, "%.3f", ImGuiSliderFlags_AlwaysClamp);
	if (auto _tt = Util::HoverTooltipWrapper())
		ImGui::Text("%s", T(TKEY("iris_depth_tooltip"), "How far the iris sits behind the cornea, in texture space. Zero disables the parallax."));

	ImGui::SeparatorText(T(TKEY("sclera"), "Sclera"));
	ImGui::SliderFloat(T(TKEY("sclera_occlusion"), "Lid Occlusion"), &settings.ScleraOcclusion, 0.0f, 1.0f, "%.2f", ImGuiSliderFlags_AlwaysClamp);
	if (auto _tt = Util::HoverTooltipWrapper())
		ImGui::Text("%s", T(TKEY("sclera_occlusion_tooltip"), "Darkens the white of the eye away from the iris, where the lids shade it."));

	Sanitize(settings);
}

#undef I18N_KEY_PREFIX

void EyeShading::LoadSettings(json& o_json)
{
	settings = o_json;
	Sanitize(settings);
}

void EyeShading::SaveSettings(json& o_json)
{
	o_json = settings;
}

void EyeShading::RestoreDefaultSettings()
{
	settings = {};
}

EyeShading::PerFrame EyeShading::GetCommonBufferData() const
{
	return PerFrame{
		.CorneaRoughness = settings.CorneaRoughness,
		.CorneaReflectance = settings.CorneaReflectance,
		.IrisDepth = settings.IrisDepth,
		.ScleraOcclusion = settings.ScleraOcclusion,
		.Enabled = settings.Enabled ? 1u : 0u,
	};
}
