
// step function to use for the split range effect
// possible options:
//   linearstep 
//   smoothstep
#define SPLIT_RANGE_STEP_FUNCTION linearstep

// ----------------------------------------------------------------------------------------------------------
// SMAA settings
// ----------------------------------------------------------------------------------------------------------
#define SMAA_PRESET      2  // 0 == low, 1 == medium, 2 == high, 3 == ultra, 4 == custom preset, 5 == runtime UI tweak
#define SMAA_PREDICATION 1  // 0 == off, see descriptions in enbsmaa.fx
#define SMAA_EDGE_MODE   0  // 0 == color(quality), 1 == luma, 2 == depth(performance)

// ----------------------------------------------------------------------------------------------------------
// time of day parameter settings
// ----------------------------------------------------------------------------------------------------------
/*IMPORTANT :
To spare ressource don't enable time separation when it is not needed.
*/
// note:
// these defines represent various ui options available in the enb menu. change them to any of the following
// options to have separate parameters for different times of day and/or locations:

// SINGLE (it's just the one parameter)
// EI (exterior: single, interior: single)
// DNI / DN_I (exterior: day/night, interior: single)
// DNE_DNI (exterior: day/night, interior: day/night)
// TODI / TOD_I (exterior: dawn/sunrise/day/dusk/sunset/night, interior: single)
// TODE_DNI (exterior: dawn/sunrise/day/dusk/sunset/night, interior: day/night)
// TODE_TODI (exterior: dawn/sunrise/day/dusk/sunset/night, interior: dawn/sunrise/day/dusk/sunset/night)


#define PARAM_SHADOWS_DEADZONE      SINGLE
#define PARAM_SHADOWS_CUTOFF        SINGLE
#define PARAM_HIGHLIGHTS_DEADZONE   SINGLE
#define PARAM_HIGHLIGHTS_CUTOFF     SINGLE

#define PARAM_SHADOWS_COLOR         SINGLE
#define PARAM_MIDTONES_COLOR        SINGLE
#define PARAM_HIGHLIGHTS_COLOR      SINGLE 

#define PARAM_HIGHLIGHTS_ROLLOFF    SINGLE 

#define PARAM_SHADOWS_SATURATION    SINGLE
#define PARAM_MIDTONES_SATURATION   SINGLE
#define PARAM_HIGHLIGHTS_SATURATION SINGLE

#define PARAM_SPLIT_TONE_INTENSITY  SINGLE

#define PARAM_RED_SATURATION        SINGLE
#define PARAM_ORANGE_SATURATION     SINGLE
#define PARAM_YELLOW_SATURATION     SINGLE
#define PARAM_GREEN_SATURATION      SINGLE
#define PARAM_CYAN_SATURATION       SINGLE
#define PARAM_BLUE_SATURATION       SINGLE
#define PARAM_MAGENTA_SATURATION    SINGLE

#define PARAM_RED_HUE               SINGLE
#define PARAM_ORANGE_HUE            SINGLE
#define PARAM_YELLOW_HUE            SINGLE
#define PARAM_GREEN_HUE             SINGLE
#define PARAM_CYAN_HUE              SINGLE
#define PARAM_BLUE_HUE              SINGLE
#define PARAM_MAGENTA_HUE           SINGLE

#define PARAM_SATURATION            SINGLE
#define PARAM_COLOR_TEMPERATURE     SINGLE
#define PARAM_HUE_SHIFT             SINGLE

#define PARAM_BLACK_LEVEL           SINGLE
#define PARAM_WHITE_LEVEL           SINGLE
#define PARAM_CONTRAST              SINGLE
#define PARAM_CONTRAST_MIDPOINT     SINGLE
#define PARAM_GAMMA                 SINGLE

#define PARAM_LIFT_RED              SINGLE
#define PARAM_LIFT_GREEN            SINGLE
#define PARAM_LIFT_BLUE             SINGLE

#define PARAM_GAMMA_RED             SINGLE
#define PARAM_GAMMA_GREEN           SINGLE
#define PARAM_GAMMA_BLUE            SINGLE

#define PARAM_GAIN_RED              SINGLE
#define PARAM_GAIN_GREEN            SINGLE
#define PARAM_GAIN_BLUE             SINGLE

#define PARAM_LGG_INTENSITY         SINGLE

#define PARAM_BLURLUMA              SINGLE

#define PARAM_TBLOOM                SINGLE

#define PARAM_DPX                   SINGLE
#define PARAM_HDR                   DNI

#define GRVIlluminate				SINGLE

// ----------------------------------------------------------------------------------------------------------
// Early includes
// ----------------------------------------------------------------------------------------------------------
#include "Weathers/_ShaderWeatherIndex.fxh"
#include "Include/Helper/ENBCommon.fxh"
#include "Include/Helper/ReforgedUI.fxh"
#include "Include/Shaders/colorspaces.fxh"
#include "Include/Shaders/graphing.fxh"

// ----------------------------------------------------------------------------------------------------------
// ui
// ----------------------------------------------------------------------------------------------------------
#define UI_SEPARATOR_MODE COLON
#define UI_INDENT_MODE INDENT
UI_INT(FOV,"Field Of View", 30, 180, 90)
#define UI_CATEGORY TemporalBloom
UI_SEPARATOR_CUSTOM("Temporal Bloom")
UI_FLOAT_MULTI(PARAM_TBLOOM, BLOOM_AMOUNT, "TP: Amount", 0.0, 1.0, 0.05)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, NUM_SAMPLES, "TP: Sample", 0.0, 50.0, 20.0, 1)

#define UI_CATEGORY Blur
UI_SEPARATOR_CUSTOM("Blur")
UI_BOOL(ENABLE_BLURRING, "Use Blurring", false)
UI_FLOAT_MULTI(PARAM_BLURLUMA, EBlurAmount, "Blur: amount", 0.0, 1.0, 0.16)
UI_FLOAT_MULTI(PARAM_BLURLUMA, EBlurRange, "Blur: range", 0.0, 2.0, 1.0)
UI_WHITESPACE(1)

#define UI_CATEGORY LumaSharpen
UI_SEPARATOR_CUSTOM("Luma Sharpen")
UI_BOOL(ENABLE_SHARPENING, "Use Sharpening", false)
UI_BOOL(ENABLE_DEPTHSHARP, "Enable Depth", false)
UI_BOOL(ENABLE_LUMA, "Enable Luma", false)
UI_FLOAT_MULTI(PARAM_BLURLUMA, fSharpFDepth, "Sharp From Depth", 0.0, 100000.0, 300.0)
UI_FLOAT_MULTI(PARAM_BLURLUMA, ESharpAmount, "Sharp amount", 0.0, 4.0, 0.58)
UI_FLOAT_MULTI(PARAM_BLURLUMA, ESharpRange, "Sharp Range", 0.0, 2.0, 1.0)
UI_WHITESPACE(2)

#define UI_CATEGORY FakeHDR
UI_SEPARATOR_CUSTOM("Fake HDR")
UI_MESSAGE(FHDRHeader01, "by Ceejay.dk port by Adyss")
UI_WHITESPACE(3)
UI_BOOL(USE_HDR, "Use HDR", false)
UI_FLOAT_MULTI(DNI, HDRPower, "HDR: Power", 0.0, 2.0, 1.13)
UI_FLOAT_MULTI(PARAM_HDR, radius1, "HDR: Radius 1", 0.0, 1.0, 0.79)
UI_FLOAT_MULTI(PARAM_HDR, radius2, "HDR: Radius 2", 0.0, 1.0, 0.87)
UI_WHITESPACE(4)

#define UI_CATEGORY Vibrance
UI_SEPARATOR_CUSTOM ("Vibrance")
UI_BOOL(USE_Vibrance,"Use Vibrance",true)
UI_FLOAT_MULTI(SINGLE,Vibrance_Day,"Vibrance: Amount (Exterior) (Day)",0.0, 1.0, 0.0)
UI_FLOAT_MULTI(SINGLE,Vibrance_Night,"Vibrance: Amount (Exterior) (Night)",0.0, 1.0, 0.0)
UI_FLOAT_MULTI(SINGLE,Vibrance_Interior,"Vibrance: Amount (Interior)",0.0, 1.0, 0.0)
UI_FLOAT3_MULTI(SINGLE,VibranceRGBBalance_Day,"Vibrance: RGB Balance (Exterior) (Day)",1.0, 1.0, 1.0)
UI_FLOAT3_MULTI(SINGLE,VibranceRGBBalance_Night,"Vibrance: RGB Balance (Exterior) (Night)",1.0, 1.0, 1.0)
UI_FLOAT3_MULTI(SINGLE,VibranceRGBBalance_Interior,"Vibrance: RGB Balance (Interior)",1.0, 1.0, 1.0)
UI_MESSAGE(VibranceSpecial, "Thick weather:")
UI_FLOAT_MULTI(SINGLE,DesaturationFade,"Vibrance: Desaturation - Fade",0.0, 10.0, 5.0)
UI_FLOAT_MULTI(SINGLE,Desaturation,"Vibrance: Desaturation",-1.0, 0.0, -0.1)
UI_WHITESPACE(20)

#define UI_CATEGORY Levels
UI_SEPARATOR_CUSTOM ("Levels Plus")
UI_FLOAT3_MULTI(EI,InputBlackPoint,"Level: Input Black Point",0, 0.00784, 0.00392)
UI_FLOAT3_MULTI(EI,InputWhitePoint,"Level: Input White Point",1.0, 1.0, 1.0)
UI_FLOAT3_MULTI(EI,OutputBlackPoint,"Level: Output Black Point",0, 0, 0)
UI_FLOAT3_MULTI(EI,OutputWhitePoint,"Level: Output White Point",1.0, 1.0, 1.0)
UI_WHITESPACE(21)

#define UI_CATEGORY CameraEffects
UI_SEPARATOR_CUSTOM ("Camera Effects")
UI_BOOL(ENABLE_CROPPREVIEW,"Toggle Letterbox",false)
UI_FLOAT_MULTI(SINGLE,Wratio,"Letterbox Size",0.0, 30.0, 2.5)
UI_FLOAT_MULTI(SINGLE,VignetteAmount,"Vignette Scale",0.0, 1.0, 0.2)
UI_WHITESPACE(22)

#define UI_CATEGORY ColorLab
UI_SEPARATOR_CUSTOM("ColorLab")
UI_MESSAGE(Credits1, "by The Sandvich Maker")
UI_WHITESPACE(5)

UI_MESSAGE(General, "Other:")
UI_BOOL(InputIsSRGB, "Input is sRGB", true)
UI_BOOL(OutputAsSRGB, "Output as sRGB", true)
UI_INT(LutSize, "LUT Size", 1, 2, 2)
UI_WHITESPACE(6)

#define UI_CATEGORY SplitTone
UI_SEPARATOR_CUSTOM("Split Tone")

UI_FLOAT_MULTI(PARAM_SHADOWS_DEADZONE, ShadowsDeadzone, "Shadows: Deadzone", 0.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_SHADOWS_CUTOFF, ShadowsCutoff, "Shadows: Cutoff", 0.0, 1.0, 0.5)
UI_FLOAT_MULTI(PARAM_HIGHLIGHTS_DEADZONE, HighlightsDeadzone, "Highlights: Deadzone", 0.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_HIGHLIGHTS_CUTOFF, HighlightsCutoff, "Highlights: Cutoff", 0.0, 1.0, 0.5)
UI_WHITESPACE(7)

UI_FLOAT3_MULTI(PARAM_SHADOWS_COLOR, ShadowsColor, "Shadows: Color", 1.0, 1.0, 1.0)
UI_FLOAT3_MULTI(PARAM_MIDTONES_COLOR, MidtonesColor, "Midtones: Color", 1.0, 1.0, 1.0)
UI_FLOAT3_MULTI(PARAM_HIGHLIGHTS_COLOR, HighlightsColor, "Highlights: Color", 1.0, 1.0, 1.0)

UI_WHITESPACE(8)

UI_FLOAT_MULTI(PARAM_HIGHLIGHTS_ROLLOFF, HighlightsRolloff, "Highlights: Rolloff", 0.0, 1.0, 0.75)

UI_WHITESPACE(9)

UI_FLOAT_MULTI(PARAM_SHADOWS_SATURATION, ShadowsSaturation, "Shadows: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_MIDTONES_SATURATION, MidtonesSaturation, "Midtones: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_HIGHLIGHTS_SATURATION, HighlightsSaturation, "Highlights: Saturation", 0.0, 4.0, 1.0)
UI_WHITESPACE(10)

UI_BOOL(VisualizeSplitTone, "Split Tone Heatmap", false)
UI_FLOAT_MULTI(PARAM_SPLIT_TONE_INTENSITY, SplitToneIntensity, "Split Tone: Effect Intensity", 0.0, 4.0, 0.0)
UI_WHITESPACE(11)

#define UI_CATEGORY HuePalette
UI_SEPARATOR_CUSTOM("Hue Palette")

UI_FLOAT_MULTI(PARAM_RED_SATURATION, RedSaturation, "Red: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_ORANGE_SATURATION, OrangeSaturation, "Orange: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_YELLOW_SATURATION, YellowSaturation, "Yellow: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_GREEN_SATURATION, GreenSaturation, "Green: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_CYAN_SATURATION, CyanSaturation, "Cyan: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_BLUE_SATURATION, BlueSaturation, "Blue: Saturation", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_MAGENTA_SATURATION, MagentaSaturation, "Magenta: Saturation", 0.0, 4.0, 1.0)
UI_WHITESPACE(12)

UI_FLOAT_MULTI(PARAM_RED_HUE, RedHue, "Red: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_ORANGE_HUE, OrangeHue, "Orange: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_YELLOW_HUE, YellowHue, "Yellow: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_GREEN_HUE, GreenHue, "Green: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_CYAN_HUE, CyanHue, "Cyan: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_BLUE_HUE, BlueHue, "Blue: Hue Shift", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_MAGENTA_HUE, MagentaHue, "Magenta: Hue Shift", -1.0, 1.0, 0.0)
UI_WHITESPACE(13)

#define UI_CATEGORY ColorCorrection
UI_SEPARATOR_CUSTOM("Color Correction")
UI_FLOAT_MULTI(PARAM_SATURATION, Saturation, "CC: Saturation", 0.0, 4.0, 1.0)
UI_INT_MULTI(PARAM_COLOR_TEMPERATURE, ColorTemperature, "CC: Temperature (default: 6504K)", 4000, 25000, 6504)
UI_FLOAT_MULTI(PARAM_HUE_SHIFT, HueShift, "CC: Hue Shift", -1.0, 1.0, 0.0)
UI_WHITESPACE(14)

#define UI_CATEGORY Curves
UI_SEPARATOR_CUSTOM("Curves")
UI_FLOAT_MULTI(PARAM_BLACK_LEVEL, BlackPoint, "Curves: Black Level", -1.0, 1.0, 0.0)
UI_FLOAT_MULTI(PARAM_WHITE_LEVEL, WhitePoint, "Curves: White Level", 0.0, 2.0, 1.0)
UI_FLOAT_MULTI(PARAM_CONTRAST, Contrast, "Curves: Contrast", 0.0, 4.0, 1.0)
UI_FLOAT_MULTI(PARAM_CONTRAST_MIDPOINT, ContrastMidpoint, "Curves: Contrast Midpoint", 0.0, 1.0, 0.5)
UI_FLOAT_MULTI(PARAM_GAMMA, Gamma, "Curves: Gamma", 0.25, 4.0, 1.0)
UI_WHITESPACE(15)

#define UI_CATEGORY LiftGammaGain
UI_MESSAGE(LiftGammaGain, "Lift/Gamma/Gain:")
UI_FLOAT_FINE_MULTI(PARAM_LIFT_RED, LiftRed,"Lift: Cyan:Red", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_LIFT_GREEN, LiftGreen,"Lift: Magenta:Green", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_LIFT_BLUE, LiftBlue,"Lift: Yellow:Blue", -1.0, 1.0, 0.0, 0.001)
UI_WHITESPACE(16)
UI_FLOAT_FINE_MULTI(PARAM_GAMMA_RED, GammaRed,"Gamma: Cyan:Red", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_GAMMA_GREEN, GammaGreen,"Gamma: Magenta:Green", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_GAMMA_BLUE, GammaBlue,"Gamma: Yellow:Blue", -1.0, 1.0, 0.0, 0.001)
UI_WHITESPACE(17)
UI_FLOAT_FINE_MULTI(PARAM_GAIN_RED, GainRed,"Gain: Cyan:Red", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_GAIN_GREEN, GainGreen,"Gain: Magenta:Green", -1.0, 1.0, 0.0, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_GAIN_BLUE, GainBlue,"Gain: Yellow:Blue", -1.0, 1.0, 0.0, 0.001)
UI_WHITESPACE(18)

UI_FLOAT_MULTI(PARAM_LGG_INTENSITY, LiftGammaGainIntensity, "Lift Gamma Gain: Effect Intensity", 0.0, 4.0, 1.0)
UI_WHITESPACE(19)
/*
#define UI_CATEGORY RayTracing
UI_SEPARATOR_CUSTOM("Ray Tracing")
UI_BOOL(RTEnable,"Use Ray Tracing", true)
//UI_BOOL(RTGammaCorrectionEnable,"Use Gamma Correction", true)
//UI_INT(maxSteps,"Ray Tracing Multiplier", 1, 20, 1)
UI_INT(stepSize,"Ray Tracing Step", 1, 1000, 20)
UI_INT(depthUI,"Ray Tracing Depth", 1, 20, 10)
UI_INT(maxReflections,"Max. Reflections/Pixel", 1, 20, 1)

UI_FLOAT(near_plane,"Near Plane", 0.0, 1.0, 0.10)
UI_FLOAT(far_plane,"Far Plane", 100.0, 10000.0, 1000.0)
UI_FLOAT_FINE(colorthreshold,"Color Threshold", 0.0, 1.0, 0.10, 0.01)
UI_BOOL(alphaEnable,"Enable Blended Alpha", false)
UI_FLOAT(alphaUI,"Blended Alpha", 0.0, 1.0, 1.0)
*/
int maxSteps = 1;
UI_BOOL_MULTI(GRVIlluminate,RTEnable, "Enable Illumination", false )
//bool RTEnable = true;
int stepSize = 20;
int depthUI = 10;
int maxReflections = 1;
float near_plane = 0.1;
float far_plane = 1000.0;
float colorthreshold = 0.12;
bool alphaEnable = false;
float alphaUI = 0.92;
// ----------------------------------------------------------------------------------------------------------
// includes
// ----------------------------------------------------------------------------------------------------------
//#include "Include/Shaders/FakeRayTracingUI.fx"

#include "Include/Shaders/FakeRayTracing.fxh"
#include "Include/Shaders/Blur_LumaSharp.fxh"
#include "Include/Shaders/TemporalBloom.fxh"
#include "Include/Shaders/fakeHDR.fxh"
#include "Include/Shaders/Letterbox.fxh"
#include "Include/Shaders/Vignette.fxh"
#include "Include/Shaders/Vibrance.fxh"
#include "Include/Shaders/Levels.fxh"
#include "Include/Shaders/enbsmaa.fx"
#include "Include/Shaders/FXAA.fxh"
//#include "Include/Shaders/ACES.fxh"
// ----------------------------------------------------------------------------------------------------------
// ColorLab functions
// ----------------------------------------------------------------------------------------------------------
float3 neutralLut(float2 uv, float2 size)
{
    // based on code by Marty McFly
    float3 lut;
    lut.rgb  = uv.xyx / size.y;
    lut.rg   = frac(lut.rg) - 0.5 / size.y;
    lut.rg  /= 1.0 - 1.0 / size.y;
    lut.b    = floor(lut.b) / (size.y - 1);
    return lut;
}


float3 splitRanges(float luma, float lo1, float lo2, float hi1, float hi2)
{
    float3 res;

    float2 lo = float2(lo1, lo2);
    float2 hi = float2(hi1, hi2);

    hi.x = 1.0 - hi.x;

    hi.y = clamp(hi.y, lo.x, hi.x-1e-6);
    lo.y = clamp(lo.y, lo.x+1e-6, hi.x);

    res.x = SPLIT_RANGE_STEP_FUNCTION(lo.y, lo.x, luma);
    res.y = SPLIT_RANGE_STEP_FUNCTION(lo.x, lo.y, luma) - SPLIT_RANGE_STEP_FUNCTION(hi.y, hi.x, luma);
    res.z = SPLIT_RANGE_STEP_FUNCTION(hi.y, hi.x, luma);

    return saturate(res);
}


float2 huePalette(float hue)
{
    hue *= 6.0;

    float2 weights[7] = {
        float2(RedHue, RedSaturation),
        float2(OrangeHue, OrangeSaturation),
        float2(YellowHue, YellowSaturation),
        float2(GreenHue, GreenSaturation),
        float2(CyanHue, CyanSaturation),
        float2(BlueHue, BlueSaturation),
        float2(MagentaHue, MagentaSaturation)
    };

    float dist[7];
    dist[0] = min(hue * 2.0, abs(6.0-hue));
    dist[1] = abs(0.5-hue) * 2.0;
    dist[2] = abs(1.0-hue) * 2.0;
    dist[3] = max(0.0, 1.5-hue) * 2.0 + max(0.0, hue-2.0); 
    dist[4] = abs(3.0-hue);
    dist[5] = abs(4.0-hue);
    dist[6] = abs(5.0-hue);

    float2 palette = 0.0;
    for (uint i = 0; i < 7; i++)
    {
        float x = saturate(1.0 - dist[i]);
        palette += weights[i] * x*x*(3.0 - 2.0*x);
    }

    palette.x /= 6.0;

    return palette;
}


float3 liftGammaGain(float3 color)
{
    float3 lift = float3(LiftRed, LiftGreen, LiftBlue) * LiftGammaGainIntensity - BlackPoint;
    float3 gamma = Gamma - float3(GammaRed, GammaGreen, GammaBlue) * LiftGammaGainIntensity;
    float3 gain = float3(GainRed, GainGreen, GainBlue) * LiftGammaGainIntensity + (1.0-WhitePoint);

    color.xyz = pow(color.xyz, gamma);
    color.xyz = (color.xyz + lift) / (1.0-gain + lift);

    return color;
}


float3 sigmoidContrast(float3 color, float contrast, float mid)
{
    color = saturate(color);
    contrast = 1.0 + (contrast-1.0) * 2.0;
    return color < mid ?
        mid * pow(rcp(mid) * color, contrast) :
        1.0 - (1.0-mid) * pow(rcp(1.0-mid) - rcp(1.0-mid) * color, contrast);
}


float3 linContrast(float3 color, float contrast, float mid)
{
    return max(0.0, mid + (color-mid) * contrast);
}


float3 applyContrast(float3 color)
{
    return Contrast < 1.0 ? 
        linContrast(color, Contrast, ContrastMidpoint) : 
        sigmoidContrast(color, Contrast, ContrastMidpoint);
}


// https://www.shadertoy.com/view/MtdBz7
float3 calculateWhiteXYZ(float x, float y)
{
    return float3(x, y, 1.0-x-y) / y;
}


float3 temperatureToXYZ(float temp)
{
    float x = dot(lerp(
        float4(0.244063, 99.11, 2967800.0, -4607000000.0),
        float4(0.23704, 247.48, 1901800.0, -2006400000.0),
        temp > 7000.0
    ) / float4(1.0, temp, temp*temp, temp*temp*temp), 1.0);
    return calculateWhiteXYZ(x, -3.0*x*x + 2.87*x - 0.275);
}


// linear in --> sRGB out
float3 applyColorLab(float3 color)
{
    float luma = calculateLuma(color.xyz);
    float L = rgb2cielab(color.xyz).x;

    float3 split_weights = splitRanges(sqrt(luma), ShadowsDeadzone, ShadowsCutoff, HighlightsDeadzone, HighlightsCutoff);
    float saturation = Saturation * dot(split_weights, float3(ShadowsSaturation, MidtonesSaturation, HighlightsSaturation));

    if (SplitToneIntensity > 0.0)
    {
        float3 tone = mul(split_weights, float3x3(ShadowsColor, MidtonesColor, HighlightsColor));
        float intensity = SplitToneIntensity * SPLIT_RANGE_STEP_FUNCTION(1.0, HighlightsRolloff, luma);
        color.xyz = lerp(color.xyz, color.xyz * tone, intensity);
    }

    color.xyz = rgb2hsv(color.xyz);

    float2 palette = huePalette(color.x);
    color.x = frac(color.x + HueShift * 0.5 + palette.x);

    color.xyz = rgb2cielab(hsv2rgb(color.xyz));

    color.x = L;
    color.yz *= saturation * palette.y;

    if (ColorTemperature == 6504)
    {
        color.xyz = cielab2rgb(color.xyz);
    }
    else 
    {
        color.xyz  = xyz2lms(cielab2xyz(color.xyz));
        color.xyz *= xyz2lms(temperatureToXYZ(ColorTemperature));
        color.xyz  = lms2rgb(color.xyz);
    }

    color.xyz = linear2srgb(color.xyz);

    color.xyz = liftGammaGain(color.xyz);
    color.xyz = applyContrast(color.xyz);

    if (VisualizeSplitTone)
    {
        color.zyx = sqrt(split_weights);
    }

    return color;
}




// ----------------------------------------------------------------------------------------------------------
// pixel shaders
// ----------------------------------------------------------------------------------------------------------
float4	PS_Colors(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float2 coord = IN.txcoord0;
	float4 color = TextureColor.Sample(PointSampler, coord.xy);
    color.rgb = Vibrance(color.rgb);
    color.rgb = Levels(color.rgb);
    color.rgb = HDR(color, coord.xy);
    color = Vignette(color, coord);
    return color;
}

float4 PS_ColorLab(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
    float2 uv = IN.txcoord0.xy;
    float4 color = TextureColor.Load(int3(v0.xy, 0));

    if (InputIsSRGB) color.xyz = srgb2linear(color.xyz);

    color.xyz = applyColorLab(color.xyz);

/*    if (UseDither) color.xyz = applyDither(color.xyz, v0.xy, uv);
    if (DitherBitDepth < 8) color.xyz = quantise(color.xyz, DitherBitDepth);
*/
    if (!OutputAsSRGB) color.xyz = srgb2linear(color.xyz);

    color.w = 1.0;
    return saturate(color);
}


static const float2 LutRes = float2(256*LutSize*LutSize, 16*LutSize);
float4 PS_ColorLab_GenerateLUT(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target 
{
    clip(LutRes - v0.xy);

    float3 lut = srgb2linear(neutralLut(v0.xy, LutRes));
    lut = applyColorLab(lut);

    return float4(lut, 1.0);
}


float4 PS_ColorLab_ApplyLUT(VS_OUTPUT_POST IN, float4 v0 : SV_Position0, uniform Texture2D lutTex) : SV_Target 
{
    float2 uv = IN.txcoord0.xy;
    float4 color = TextureOriginal.Load(int3(v0.xy, 0));

    if (!InputIsSRGB) color.rgb = linear2srgb(color.rgb);

    float2 lut_pixsize = 1.0/LutRes;
    float4 lut_uv;

    // based on code by kingeric1992
    color.rgb   = saturate(color.rgb) * (LutRes.y-1.0);
    lut_uv.w    = floor(color.b);
    lut_uv.xy   = (color.rg + 0.5) * lut_pixsize;
    lut_uv.x   += lut_uv.w * lut_pixsize.y;
    lut_uv.z    = lut_uv.x + lut_pixsize.y;
    lut_uv.xyz *= (LutRes.xyx / Resolution.xyx);

    float3 lut = lerp(
        lutTex.Sample(LinearSampler, lut_uv.xy).rgb,
        lutTex.Sample(LinearSampler, lut_uv.zy).rgb,
        color.b - lut_uv.w
    );

    color.xyz = lut;
/*
    if (UseDither) color.rgb = applyDither(color.rgb, v0.xy, uv);
    if (DitherBitDepth < 8) color.xyz = quantise(color.xyz, DitherBitDepth);
*/
    if (!OutputAsSRGB) color.xyz = srgb2linear(color.xyz);

    return color;
}


float4 PS_ColorLabGraphs(VS_OUTPUT_POST IN, float4 v0 : SV_Position0, uniform bool showLut, uniform Texture2D lutTex) : SV_Target 
{
    float2 uv = IN.txcoord0.xy;
    float4 color = TextureColor.Load(int3(v0.xy, 0));

    color.xyz = srgb2linear(color.xyz);
    color.w = 1.0;

    float shadow = 0.75;
    float offset = 8.0;
    float2 graphSize = float2(0.3, 0.2) * Resolution;
    float2 graphPos = float2(Resolution.x - graphSize.x - offset, offset);

    // split tone graph
    {
        GraphStruct g = graphNew(graphPos, graphSize, v0.xy, float2(8, 4));
        float3 split_weights = splitRanges(g.uv.x, ShadowsDeadzone, ShadowsCutoff, HighlightsDeadzone, HighlightsCutoff);

        float3 c1, c2, c3;
        if (VisualizeSplitTone)
        {
            c1 = float3(0.0, 0.0, 1.0);
            c2 = float3(0.0, 1.0, 0.0);
            c3 = float3(1.0, 0.0, 0.0);
        }
        else 
        {
            c1 = ShadowsColor;
            c2 = MidtonesColor;
            c3 = HighlightsColor;
        }

        float3 tone = mul(split_weights, float3x3(c1, c2, c3));
        float saturation = dot(split_weights, float3(ShadowsSaturation, MidtonesSaturation, HighlightsSaturation));
        float rolloff = SPLIT_RANGE_STEP_FUNCTION(1.0, HighlightsRolloff, g.uv.x);

        split_weights = split_weights * 0.75 + 0.25;

        float3 m = (g.uv.y < split_weights);
        g.background_color.xyz = any(m) ? mul(m, float3x3(c1, c2, c3)) * 0.5 : tone * 0.25;

        tone = lerp(1.0, tone, rolloff * SplitToneIntensity);
        float3 gradient = g.uv.x * g.uv.x * tone;

        g.background_color = g.uv.y < 0.25 ? float4(gradient, 1.0) : float4(g.background_color.rgb, 0.9);
        g.background_color.rgb = lerp(calculateLuma(g.background_color.rgb), g.background_color.rgb, saturation);
        g.drop_shadow = shadow;

        graphAddPlot(g, split_weights.x, c1);
        graphAddPlot(g, split_weights.y, c2);
        graphAddPlot(g, split_weights.z, c3);

        graphDraw(g, color);

        graphPos.y += graphSize.y + offset;
    }

    // hue palette graph
    {
        graphSize.y *= 0.5;

        GraphStruct g = graphNew(graphPos, graphSize, v0.xy, 0);
        float2 palette = huePalette(g.uv.x);
        float3 rainbow = hue2rgb(frac(g.uv.x + palette.x + HueShift * 0.5));
        float sat = Saturation * palette.y;
        rainbow = rgb2cielchab(rainbow);
        rainbow.y *= sat * 0.5;
        rainbow = cielchab2rgb(rainbow);

        g.background_color.rgb = rainbow;
        g.drop_shadow = shadow;

        rainbow = 1.0-rainbow;
        float f = (palette.y > 1.0 ? (palette.y-1.0)*0.33+1.0 : palette.y)*0.5;
        graphAddPlot(g, f, lerp(calculateLuma(rainbow), rainbow, f));

        graphDraw(g, color);

        graphPos.y += graphSize.y + offset;
        graphSize.y *= 2.0;
    }

    // lift/gamma/gain graph
    {
        GraphStruct g = graphNew(graphPos, graphSize, v0.xy, float2(8, 4));

        float3 f = g.uv.x;

        f = liftGammaGain(f);
        f = applyContrast(f);

        g.drop_shadow = shadow;
        g.background_color.rgb = 0.05;
        g.lines_x_color = 0.05;
        g.lines_y_color = 0.05;

        graphAddPlot(g, f.x, float3(1.0, 0.0, 0.0));
        graphAddPlot(g, f.y, float3(0.0, 1.0, 0.0));
        graphAddPlot(g, f.z, float3(0.0, 0.0, 1.0));

        graphDraw(g, color);

        graphPos.y += graphSize.y + offset;
    }

    color.xyz = linear2srgb(color.xyz);

    // lut display
    v0.xy -= Resolution - LutRes;
    if (all(v0.xy > 0.0) && showLut)
    {
        color.rgb = lutTex.Load(int3(v0.xy, 0)).rgb;
    }

    return color;
}


// ----------------------------------------------------------------------------------------------------------
// techniques
// ----------------------------------------------------------------------------------------------------------

// ----------------------------------------------------------------------------------------------------------
// SMAA & FXAA
// ----------------------------------------------------------------------------------------------------------
TECHNIQUE(LjossSMAAFXAA < TECH_NAME("Ljoss SMAA+FXAA"); >, VS_Draw(), PS_Blur())
TECHNIQUE(LjossSMAAFXAA1, VS_PostProcess_RT(), PS_RayTracingShader())
TECHNIQUE(LjossSMAAFXAA2, VS_Draw(), PS_Blur())
TECHNIQUE(LjossSMAAFXAA3, VS_Draw(), PS_Sharp())
TECHNIQUE(LjossSMAAFXAA4, VS_Draw(), PS_TempBloom())
TECHNIQUE(LjossSMAAFXAA5, VS_Draw(), PS_Colors())
TECHNIQUE(LjossSMAAFXAA6, VS_Draw(), PS_ColorLab())
TECHNIQUE(LjossSMAAFXAA7, VS_Draw(), PS_wolCropPreview())
/*
technique11 LjossSMAAFXAA7  /// RayTracing
{
  pass RayTracing
  {
SetVertexShader(CompileShader(vs_5_0, VS_PostProcess_RT()));
SetPixelShader(CompileShader(ps_5_0, PS_RayTracingShader()));
  }
}
*/
technique11 LjossSMAAFXAA8 <string RenderTarget= SMAA_STRING(SMAA_EDGE_TEX);>
{
    pass Clear
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAClear()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAClear()));
    }

    pass EdgeDetection
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAEdgeDetection()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAEdgeDetection()));
    }
}

technique11 LjossSMAAFXAA9 <string RenderTarget=SMAA_STRING(SMAA_BLEND_TEX);>
{
    pass Clear
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAClear()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAClear()));
    }
    
    pass BlendingWeightCalculation
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAABlendingWeightCalculation()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAABlendingWeightCalculation()));
    }
}

technique11 LjossSMAAFXAA10
{
    pass NeighborhoodBlending
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAANeighborhoodBlending()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAANeighborhoodBlending()));
    }
}
TECHNIQUE(LjossSMAAFXAA11, VS_Draw(), PS_FXAA())

// ----------------------------------------------------------------------------------------------------------
// SMAA Only
// ----------------------------------------------------------------------------------------------------------
TECHNIQUE(LjossSMAA < TECH_NAME("Ljoss SMAA"); >, VS_Draw(), PS_Blur())
TECHNIQUE(LjossSMAA1, VS_PostProcess_RT(), PS_RayTracingShader())
TECHNIQUE(LjossSMAA2, VS_Draw(), PS_Blur())
TECHNIQUE(LjossSMAA3, VS_Draw(), PS_Sharp())
TECHNIQUE(LjossSMAA4, VS_Draw(), PS_TempBloom())
TECHNIQUE(LjossSMAA5, VS_Draw(), PS_Colors())
TECHNIQUE(LjossSMAA6, VS_Draw(), PS_ColorLab())
TECHNIQUE(LjossSMAA7, VS_Draw(), PS_wolCropPreview())
technique11 LjossSMAA8 <string RenderTarget= SMAA_STRING(SMAA_EDGE_TEX);>
{
    pass Clear
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAClear()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAClear()));
    }

    pass EdgeDetection
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAEdgeDetection()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAEdgeDetection()));
    }
}

technique11 LjossSMAA9 <string RenderTarget=SMAA_STRING(SMAA_BLEND_TEX);>
{
    pass Clear
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAAClear()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAAClear()));
    }
    
    pass BlendingWeightCalculation
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAABlendingWeightCalculation()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAABlendingWeightCalculation()));
    }
}

technique11 LjossSMAA10
{
    pass NeighborhoodBlending
    {
        SetVertexShader(CompileShader(vs_5_0, VS_SMAANeighborhoodBlending()));
        SetPixelShader(CompileShader(ps_5_0, PS_SMAANeighborhoodBlending()));
    }
}

// ----------------------------------------------------------------------------------------------------------
// FXAA Only
// ----------------------------------------------------------------------------------------------------------
TECHNIQUE(LjossFXAA < TECH_NAME("Ljoss FXAA"); >, VS_Draw(), PS_Blur())
TECHNIQUE(LjossFXAA1, VS_PostProcess_RT(), PS_RayTracingShader())
TECHNIQUE(LjossFXAA2, VS_Draw(), PS_Blur())
TECHNIQUE(LjossFXAA3, VS_Draw(), PS_Sharp())
TECHNIQUE(LjossFXAA4, VS_Draw(), PS_TempBloom())
TECHNIQUE(LjossFXAA5, VS_Draw(), PS_Colors())
TECHNIQUE(LjossFXAA6, VS_Draw(), PS_ColorLab())
TECHNIQUE(LjossFXAA7, VS_Draw(), PS_FXAA())
TECHNIQUE(LjossFXAA8, VS_Draw(), PS_wolCropPreview())

// ----------------------------------------------------------------------------------------------------------
// NoAA
// ----------------------------------------------------------------------------------------------------------
TECHNIQUE(Ljoss < TECH_NAME("Ljoss No AA"); >, VS_Draw(), PS_Blur())
TECHNIQUE(Ljoss1, VS_PostProcess_RT(), PS_RayTracingShader())
TECHNIQUE(Ljoss2, VS_Draw(), PS_Blur())
TECHNIQUE(Ljoss3, VS_Draw(), PS_Sharp())
TECHNIQUE(Ljoss4, VS_Draw(), PS_TempBloom())
TECHNIQUE(Ljoss5, VS_Draw(), PS_Colors())
TECHNIQUE(Ljoss6, VS_Draw(), PS_ColorLab())
TECHNIQUE(Ljoss7, VS_Draw(), PS_wolCropPreview())




/*
TECHNIQUE(ColorLab < TECH_NAME("ColorLab"); >, VS_Draw(), PS_ColorLab())


TECHNIQUE(ColorLabGraphs < TECH_NAME("ColorLab w/ Graphs"); >, VS_Draw(), PS_ColorLab())
TECHNIQUE(ColorLabGraphs1, VS_Draw(), PS_ColorLabGraphs(false, RT(RGBA64F)))

TECHNIQUE(ColorLabLUT < TECH_NAME("ColorLab as LUT"); TECH_RT(RGBA64F); >, VS_Draw(), PS_ColorLab_GenerateLUT())
TECHNIQUE(ColorLabLUT1, VS_Draw(), PS_ColorLab_ApplyLUT(RT(RGBA64F)))

TECHNIQUE(ColorLabLUTGraphs < TECH_NAME("ColorLab as LUT w/ Graphs"); TECH_RT(RGBA64F); >,VS_Draw(), PS_ColorLab_GenerateLUT())
TECHNIQUE(ColorLabLUTGraphs2, VS_Draw(), PS_ColorLab_ApplyLUT(RT(RGBA64F)))
TECHNIQUE(ColorLabLUTGraphs3, VS_Draw(), PS_ColorLabGraphs(true, RT(RGBA64F)))
*/

/* GaussianBloom Removed
//UI
#define UI_CATEGORY GaussianBloom
UI_SEPARATOR
UI_BOOL(USE_GaussBloom,  "Gaussian Bloom", false)
UI_BOOL(lumabloom,  "Use Luma Bloom", true)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, lumasource, "Luma Src 1_orig | 2_softlight | 3_blend", 1.0, 3.0, 2.0, 1)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, gauss_blur, "Gaussian Blur Strength", 1.0, 3.0, 2.0, 1)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, sl_mix_set_Day, "Day: Soft Light Intensity", 0.0, 1.0, 0.275, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, gauss_bloom_Day, "Day: Gaussian Bloom Intensity", 0.0, 1.0, 0.550, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, sl_mix_set_Night, "Night: Soft Light Intensity", 0.0, 1.0, 0.275, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, gauss_bloom_Night, "Night: Gaussian Bloom Intensity", 0.0, 1.0, 0.550, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, sl_mix_set_Interior, "Interior: Soft Light Intensity", 0.0, 1.0, 0.275, 0.001)
UI_FLOAT_FINE_MULTI(PARAM_TBLOOM, gauss_bloom_Interior, "Interior: Gaussian Bloom Intensity", 0.0, 1.0, 0.550, 0.001)

//Functions
//GAUSSIAN WEIGHTS - Linear sampled for high performance
//9 tap reduced to 3 weights ( 17 pixels wide )
static const float sampleOffsets_1[3]   = { 0.0,         1.137453814668,      3.013581103919   };
static const float sampleWeights_1[3]   = { 0.441440131387,   0.277468870531,      0.001811063775   };

//17 tap reduced to 5 weights ( 33 pixels wide )
static const float sampleOffsets_2[5]   = { 0.0,         1.263686497497,      3.083471450524,      5.022636787155,      7.005855649638   };
static const float sampleWeights_2[5]   = { 0.330086281980,   0.318351147970,      0.016540813281,      0.000064880504,      0.000000017255   };

//21 tap reduced to 6 weights ( 41 pixels wide )
static const float sampleOffsets_3[6]   = { 0.0,         1.452313744966,      3.390210239952,      5.331472958797,      7.277552900121,      9.229394260785   };
static const float sampleWeights_3[6]   = { 0.142479385858,   0.244115579374,      0.131636577371,      0.043283482080,      0.008668409765,      0.001056258481   };

float3 softlight(float3 a, float3 b, float s)
{
   float3 ret;
   float3 b_x2 = 2.0 * b;
   float3 a_b_x2 = a * b_x2;
   float3 c1 = a_b_x2 + a * a - a * a_b_x2;
   float3 c2 = sqrt(a) * ( b_x2 - 1.0 ) + 2.0 * a - a_b_x2;
   ret = ( b >= 0.5 ) ? c1 : c2;
   return lerp( a, ret, s );
}

float3 screen(float3 a, float3 b)
{
   return (1.0f - (1.0f - a) * (1.0f - b));
}

float Overlay(float LayerA, float LayerB)
{
	float MinA = min(LayerA, 0.5);
	float MinB = min(LayerB, 0.5);
	float MaxA = max(LayerA, 0.5);
	float MaxB = max(LayerB, 0.5);
	return 2 * (MinA * MinB + MaxA + MaxB - MaxA * MaxB) - 1.5;
}
//Include
#include "Shaders/GaussBloom.fxh"
//Technique
TECHNIQUE(Ljoss2, VS_Draw(), PS_ProcessGaussianH())
TECHNIQUE(Ljoss3, VS_Draw(), PS_ProcessGaussianV())
TECHNIQUE(Ljoss4, VS_Draw(), PS_ProcessSoftLight())
TECHNIQUE(Ljoss5, VS_Draw(), PS_ProcessGaussianH())
TECHNIQUE(Ljoss6, VS_Draw(), PS_ProcessGaussianV())
TECHNIQUE(Ljoss7, VS_Draw(), PS_ProcessGaussBloom())
*/


/*# Fake HDR removed
//UI
#define UI_CATEGORY FakeHDR
UI_SEPARATOR
UI_MESSAGE(FHDRHeader01, "Fake HDR by Ceejay.dk")
UI_MESSAGE(FHDRTitle01, "ENB port by Adyss")
UI_WHITESPACE(17)
UI_BOOL(USE_HDR, "Use HDR", false)
UI_FLOAT_MULTI(DNI, HDRPower_Day, "Day: HDR Power", 0.0, 2.0, 1.3)
UI_FLOAT_MULTI(PARAM_HDR, radius1_Day, "Day: HDR Radius 1", 0.0, 1.0, 0.80)
UI_FLOAT_MULTI(PARAM_HDR, radius2_Day, "Day: HDR Radius 2", 0.0, 1.0, 0.87)
UI_FLOAT_MULTI(PARAM_HDR, HDRPower_Night, "Night: HDR Power", 0.0, 2.0, 1.3)
UI_FLOAT_MULTI(PARAM_HDR, radius1_Night, "Night: HDR Radius 1", 0.0, 1.0, 0.80)
UI_FLOAT_MULTI(PARAM_HDR, radius2_Night, "Night: HDR Radius 2", 0.0, 1.0, 0.87)
UI_FLOAT_MULTI(PARAM_HDR, HDRPower_Interior, "Interior: HDR Power", 0.0, 2.0, 1.3)
UI_FLOAT_MULTI(PARAM_HDR, radius1_Interior, "Interior: HDR Radius 1", 0.0, 1.0, 0.80)
UI_FLOAT_MULTI(PARAM_HDR, radius2_Interior, "Interior: HDR Radius 2", 0.0, 1.0, 0.87)

//Include
#include "Shaders/fakeHDR.fxh"

//Pixel Sahder Technique
float4	PS_Colors(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float2 coord = IN.txcoord0;
	float4 color = TextureColor.Sample(PointSampler, coord.xy);
    //color.rgb = Curves(color);               // Curves
    //color.rgb = DPX(color.rgb);
    //color.rgb = Vibrance(color.rgb);
    color.rgb = HDR(color, coord.xy);
    //color.rgb = BloomPass(color, coord);
    return color;
}

//Technique
TECHNIQUE(Ljoss3, VS_Draw(), PS_Colors())

//DPX
#define UI_CATEGORY DPX
UI_SEPARATOR_CUSTOM("DPX")
UI_MESSAGE(DPXTitle01, "by Loadus")
UI_WHITESPACE(19)
UI_BOOL(USE_DPX, "Use DPX", false)
UI_FLOAT_MULTI(PARAM_DPX , RGB_Curve, "RGB Curve", 0.1, 16.0, 8.0)
UI_FLOAT_MULTI(PARAM_DPX , RGB_C, "RGB C", 0.2, 0.5, 0.36)
UI_FLOAT_MULTI(PARAM_DPX , ContrastDPX, "Contrast", 0.0, 1.0, 0.1)
UI_FLOAT_MULTI(PARAM_DPX , SaturationDPX, "Saturation", 0.0, 8.0, 3.0)
UI_FLOAT_MULTI(PARAM_DPX , ColorfulnessDPX, "Colorfulness", 0.1, 2.5, 2.5)
UI_FLOAT_MULTI(PARAM_DPX , StrengthDPX, "Strength", 0.0, 1.0, 0.2)
UI_WHITESPACE(20)

//CAS
#define UI_CATEGORY ContrastAdaptiveSharpener
UI_SEPARATOR_CUSTOM("AMD Contrast Adaptive Sharpener")
UI_FLOAT_MULTI(SINGLE, ECASSharpAmount, "Sharp amount", 0.2, 0.5, 0.36)
UI_BOOL(EnableClamp, "Enable Clamping", false)
UI_FLOAT_MULTI(SINGLE, CASSharpClamp, "Clamp amount", 0.0, 1.0, 0.07)
UI_WHITESPACE(21)
*/