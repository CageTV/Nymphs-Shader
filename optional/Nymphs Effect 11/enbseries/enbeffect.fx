//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// EasySoft - enbeffect.fx
// TES Skyrim SE / Anniversary Edition (1.6.1170, DirectX 11)
// Requires ENBSeries 0.497 or newer (shader format identical for 0.497+)
//
// EasySoft is a lightweight visual correction shader for ENBSeries.
// It does not chase cinematic or screenshot looks: it only makes the
// vanilla image feel less digital, less harsh and more natural, while
// keeping all detail and the original art style.
//
// v1 features:
//   - Softening: reduces digital sharpness of hard edges with an
//     edge-aware, detail-preserving low-pass. Strong edges are
//     softened, textures and distant detail keep their sharpness.
//   - Highlight softening: bright areas (sun, sky, lights) get a faint
//     air diffusion feel. Not bloom, not god rays.
//
// Pipeline (4 lightweight HDR passes, then the standard ENB chain):
//   EasySoft  : copy sharp scene into RenderTargetRGB32F
//   EasySoft1 : horizontal 7-tap gaussian blur -> RenderTargetRGBA64F
//   EasySoft2 : vertical 7-tap gaussian blur
//   EasySoft3 : composite (softening + highlight softening), then
//               lens / bloom / adaptation / tonemapping / color
//               correction exactly like the official shader.
// The final pass renders BEFORE the game UI, so interface, books and
// fonts stay untouched.
//
// Installation:
//   - ENBSeries core: drop enbeffect.fx and enbeffect.fx.ini into the
//     game root or the enbseries folder.
//   - Community Shaders + Effects 11 addon (no ENB core): install
//     Data\enbseries.ini and Data\enbseries\ (enbeffect.fx,
//     enbeffect.fx.ini, enbadaptation.fx). All parameters below are
//     adjustable in the in-game editor and saved to enbeffect.fx.ini.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++

//post processing mode. Change value (could be 1, 2, 3, 4). Every mode have own internal parameters, look below
#ifndef POSTPROCESS
 #define POSTPROCESS	2
#endif

//+++++++++++++++++++++++++++++
//internal parameters, modify or add new
//+++++++++++++++++++++++++++++
//modify these values to tweak various color processing
//POSTPROCESS 1
float	EAdaptationMinV1=0.01;
float	EAdaptationMaxV1=0.07;
float	EContrastV1=0.95;
float	EColorSaturationV1=1.0;
float	EToneMappingCurveV1=6.0;

//POSTPROCESS 2
float	EAdaptationMinV2=0.05;
float	EAdaptationMaxV2=0.05;//0.125;
float	EToneMappingCurveV2=8.0;
float	EIntensityContrastV2=1.0;
float	EColorSaturationV2=1.0;
float	EToneMappingOversaturationV2=180.0;

//POSTPROCESS 3
float	EAdaptationMinV3=0.05;
float	EAdaptationMaxV3=0.125;
float	EToneMappingCurveV3=4.0;
float	EToneMappingOversaturationV3=60.0;

//POSTPROCESS 4
float	EAdaptationMinV4=0.2;
float	EAdaptationMaxV4=0.125;
float	EBrightnessCurveV4=0.7;
float	EBrightnessMultiplierV4=0.45;
float	EBrightnessToneMappingCurveV4=0.5;

//+++++++++++++++++++++++++++++
//EasySoft parameters, adjustable in the in-game ENB editor
//+++++++++++++++++++++++++++++
bool	EnableSoftening
<
	string UIName="Softening: Enable";
> = {true};

float	SofteningStrength
<
	string UIName="Softening: Strength";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.35};

float	SofteningBaseAmount
<
	string UIName="Softening: Base amount";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.12};

float	SofteningRadius
<
	string UIName="Softening: Blur radius";
	string UIWidget="Spinner";
	float UIMin=0.5;
	float UIMax=3.0;
	float UIStep=0.1;
> = {2.0};

float	SofteningEdgeThreshold
<
	string UIName="Softening: Edge threshold";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.05};

float	SofteningEdgeSoftness
<
	string UIName="Softening: Edge softness";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.15};

bool	EnableHighlightSoftening
<
	string UIName="Highlight Softening: Enable";
> = {true};

float	HighlightStrength
<
	string UIName="Highlight Softening: Strength";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.2};

float	HighlightThreshold
<
	string UIName="Highlight Softening: Threshold";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=3.0;
	float UIStep=0.01;
> = {0.6};

float	HighlightSoftness
<
	string UIName="Highlight Softening: Softness";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
	float UIStep=0.01;
> = {0.5};

#ifdef E_CC_PROCEDURAL
//parameters for ldr color correction
float	ECCGamma
<
	string UIName="CC: Gamma";
	string UIWidget="Spinner";
	float UIMin=0.2;//not zero!!!
	float UIMax=5.0;
> = {1.0};

float	ECCInBlack
<
	string UIName="CC: In black";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
> = {0.0};

float	ECCInWhite
<
	string UIName="CC: In white";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
> = {1.0};

float	ECCOutBlack
<
	string UIName="CC: Out black";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
> = {0.0};

float	ECCOutWhite
<
	string UIName="CC: Out white";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
> = {1.0};

float	ECCBrightness
<
	string UIName="CC: Brightness";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=10.0;
> = {1.0};

float	ECCContrastGrayLevel
<
	string UIName="CC: Contrast gray level";
	string UIWidget="Spinner";
	float UIMin=0.01;
	float UIMax=0.99;
> = {0.5};

float	ECCContrast
<
	string UIName="CC: Contrast";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=10.0;
> = {1.0};

float	ECCSaturation
<
	string UIName="CC: Saturation";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=10.0;
> = {1.0};

float	ECCDesaturateShadows
<
	string UIName="CC: Desaturate shadows";
	string UIWidget="Spinner";
	float UIMin=0.0;
	float UIMax=1.0;
> = {0.0};


float3	ECCColorBalanceShadows <
	string UIName="CC: Color balance shadows";
	string UIWidget="Color";
> = {0.5, 0.5, 0.5};

float3	ECCColorBalanceHighlights <
	string UIName="CC: Color balance highlights";
	string UIWidget="Color";
> = {0.5, 0.5, 0.5};

float3	ECCChannelMixerR <
	string UIName="CC: Channel mixer R";
	string UIWidget="Color";
> = {1.0, 0.0, 0.0};

float3	ECCChannelMixerG <
	string UIName="CC: Channel mixer G";
	string UIWidget="Color";
> = {0.0, 1.0, 0.0};

float3	ECCChannelMixerB <
	string UIName="CC: Channel mixer B";
	string UIWidget="Color";
> = {0.0, 0.0, 1.0};
#endif //E_CC_PROCEDURAL

//Tabula Weather Look: exterior night exposure. 1.0 = off. Applied only at night
//(ENightDayFactor from the Effects 11 time of day), not in interiors.
float	ENightExposure
<
	string UIName="Night: Exposure";
	string UIWidget="Spinner";
	float UIMin=0.05;
	float UIMax=2.0;
	float UIStep=0.01;
> = {0.55};



//+++++++++++++++++++++++++++++
//external enb parameters, do not modify
//+++++++++++++++++++++++++++++
//x = generic timer in range 0..1, period of 16777216 ms (4.6 hours), y = average fps, w = frame time elapsed (in seconds)
float4	Timer;
//x = Width, y = 1/Width, z = aspect, w = 1/aspect, aspect is Width/Height
float4	ScreenSize;
//changes in range 0..1, 0 means full quality, 1 lowest dynamic quality (0.33, 0.66 are limits for quality levels)
float	AdaptiveQuality;
//x = current weather index, y = outgoing weather index, z = weather transition, w = time of the day in 24 standart hours. Weather index is value from weather ini file, for example WEATHER002 means index==2, but index==0 means that weather not captured.
float4	Weather;
//x = dawn, y = sunrise, z = day, w = sunset. Interpolators range from 0..1
float4	TimeOfDay1;
//x = dusk, y = night. Interpolators range from 0..1
float4	TimeOfDay2;
//changes in range 0..1, 0 means that night time, 1 - day time
float	ENightDayFactor;
//changes 0 or 1. 0 means that exterior, 1 - interior
float	EInteriorFactor;
//x = Width, y = 1/Width, z = aspect, w = 1/aspect, aspect is Width/Height
float4	BloomSize;

//+++++++++++++++++++++++++++++
//external enb debugging parameters for shader programmers, do not modify
//+++++++++++++++++++++++++++++
//keyboard controlled temporary variables. Press and hold key 1,2,3...8 together with PageUp or PageDown to modify. By default all set to 1.0
float4	tempF1; //0,1,2,3
float4	tempF2; //5,6,7,8
float4	tempF3; //9,0
// xy = cursor position in range 0..1 of screen;
// z = is shader editor window active;
// w = mouse buttons with values 0..7 as follows:
//    0 = none
//    1 = left
//    2 = right
//    3 = left+right
//    4 = middle
//    5 = left+middle
//    6 = right+middle
//    7 = left+right+middle (or rather cat is sitting on your mouse)
float4	tempInfo1;
// xy = cursor position of previous left mouse button click
// zw = cursor position of previous right mouse button click
float4	tempInfo2;



//+++++++++++++++++++++++++++++
//game and mod parameters, do not modify
//+++++++++++++++++++++++++++++
float4				Params01[7]; //skyrimse parameters
//x - bloom amount; y - lens amount
float4				ENBParams01; //enb parameters

Texture2D			TextureColor; //hdr color, in multipass mode it's previous pass 32 bit ldr, except when temporary render targets are used
Texture2D			TextureBloom; //vanilla or enb bloom
Texture2D			TextureLens; //enb lens fx
Texture2D			TextureDepth; //scene depth
Texture2D			TextureAdaptation; //vanilla or enb adaptation
Texture2D			TextureAperture; //this frame aperture 1*1 R32F hdr red channel only. computed in depth of field shader file
Texture2D			TexturePalette; //enbpalette texture, if loaded and enabled in [colorcorrection].

//textures of multipass technique
Texture2D			TextureOriginal; //color R16B16G16A16 64 bit hdr format
//temporary textures which can be set as render target for techniques via annotations like <string RenderTarget="RenderTargetRGBA32";>
Texture2D			RenderTargetRGBA32; //R8G8B8A8 32 bit ldr format
Texture2D			RenderTargetRGBA64; //R16B16G16A16 64 bit ldr format
Texture2D			RenderTargetRGBA64F; //R16B16G16A16F 64 bit hdr format
Texture2D			RenderTargetR16F; //R16F 16 bit hdr format with red channel only
Texture2D			RenderTargetR32F; //R32F 32 bit hdr format with red channel only
Texture2D			RenderTargetRGB32F; //32 bit hdr format without alpha

SamplerState		Sampler0
{
	Filter = MIN_MAG_MIP_POINT;//MIN_MAG_MIP_LINEAR;
	AddressU = Clamp;
	AddressV = Clamp;
};
SamplerState		Sampler1
{
	Filter = MIN_MAG_MIP_LINEAR;
	AddressU = Clamp;
	AddressV = Clamp;
};



//+++++++++++++++++++++++++++++
//
//+++++++++++++++++++++++++++++
struct VS_INPUT_POST
{
	float3 pos		: POSITION;
	float2 txcoord	: TEXCOORD0;
};
struct VS_OUTPUT_POST
{
	float4 pos		: SV_POSITION;
	float2 txcoord0	: TEXCOORD0;
};



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
VS_OUTPUT_POST	VS_Draw(VS_INPUT_POST IN)
{
	VS_OUTPUT_POST	OUT;
	float4	pos;
	pos.xyz=IN.pos.xyz;
	pos.w=1.0;
	OUT.pos=pos;
	OUT.txcoord0.xy=IN.txcoord.xy;
	return OUT;
}



//+++++++++++++++++++++++++++++
//EasySoft helpers
//+++++++++++++++++++++++++++++
//Rec.709 relative luminance of an hdr color
float	MS_Luminance(float3 color)
{
	return dot(color, float3(0.2126, 0.7152, 0.0722));
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//EasySoft: pass 1 - copy the unprocessed hdr scene into a temporary
//render target. The final pass reads it back explicitly, so the data
//flow never depends on the enb technique chain state.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
float4	PS_CopySharp(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float4	res;

	res=TextureColor.Sample(Sampler0, IN.txcoord0.xy);
	res.w=1.0;

	return res;
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//EasySoft: pass 2 - horizontal 7 tap gaussian blur.
//Taps are placed at k*sigma with weight exp(-0.5*k*k) (normalized), so
//the blur radius is fully controlled by SofteningRadius at runtime.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
float4	PS_BlurHorizontal(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	const float	weights[7]={0.004433, 0.054005, 0.242076, 0.399050, 0.242076, 0.054005, 0.004433};
	float	sigma=max(SofteningRadius, 0.5) * 0.5;
	float2	step=float2(sigma * ScreenSize.y, 0.0);
	float4	res=0.0;

	for (int i=0; i<7; i++)
	{
		float2	coord=IN.txcoord0.xy + step * (float)(i - 3);
		res.xyz+=TextureColor.Sample(Sampler1, coord).xyz * weights[i];
	}
	res.w=1.0;

	return res;
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//EasySoft: pass 3 - vertical 7 tap gaussian blur.
//Reads the horizontal blur from the temporary render target, so the
//blurred hdr image is always available to the final pass.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
float4	PS_BlurVertical(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	const float	weights[7]={0.004433, 0.054005, 0.242076, 0.399050, 0.242076, 0.054005, 0.004433};
	float	sigma=max(SofteningRadius, 0.5) * 0.5;
	float2	step=float2(0.0, sigma * ScreenSize.y * ScreenSize.z);
	float4	res=0.0;

	for (int i=0; i<7; i++)
	{
		float2	coord=IN.txcoord0.xy + step * (float)(i - 3);
		res.xyz+=RenderTargetRGBA64F.Sample(Sampler1, coord).xyz * weights[i];
	}
	res.w=1.0;

	return res;
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//EasySoft: pass 4 - final composite.
//  1. Softening: edge-aware blend between the sharp and the blurred
//     image. Only pixels with a strong local contrast (hard edges)
//     receive the full effect, so textures and distant detail stay.
//  2. Highlight softening: a faint additive glow taken from the
//     already blurred image, limited to bright areas. This gives sun
//     and lights a subtle air diffusion feel, without bloom.
//  3. Standard ENB chain (lens, bloom, adaptation, tonemapping, color
//     correction) exactly like the official shader, applied on the
//     result, keeping the vanilla base line untouched.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
float4	PS_DrawFinal(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float4	res;
	float4	color;

	float3	sharp=RenderTargetRGB32F.Sample(Sampler0, IN.txcoord0.xy).rgb; //unprocessed hdr scene
	float3	soft=RenderTargetRGBA64F.Sample(Sampler1, IN.txcoord0.xy).rgb; //blurred hdr scene

	color.xyz=sharp;

	float3	lens;
	lens.xyz=TextureLens.Sample(Sampler1, IN.txcoord0.xy).xyz;
	color.xyz+=lens.xyz * ENBParams01.y; //lens amount

	float3	bloom=TextureBloom.Sample(Sampler1, IN.txcoord0.xy);

	bloom.xyz=bloom-color;
	bloom.xyz=max(bloom, 0.0);
	color.xyz+=bloom*ENBParams01.x; //bloom amount

	//--- EasySoft: softening -----------------------------------------
	//Blend toward the blurred image, but never allow the blur to lift
	//shadows: min() keeps every pixel <= the sharp value, so dark areas
	//stay dark and the image cannot get a white veil.
	if (EnableSoftening)
	{
		float	lumSharp=MS_Luminance(sharp);
		float	lumSoft=MS_Luminance(soft);
		float	edgeContrast=abs(lumSharp - lumSoft);
		float	edgeUpper=max(SofteningEdgeThreshold + SofteningEdgeSoftness, 0.001);
		float	edgeMask=smoothstep(SofteningEdgeThreshold, edgeUpper, edgeContrast);
		float	softenBlend=saturate(SofteningBaseAmount + edgeMask * (1.0 - SofteningBaseAmount));
		softenBlend*=SofteningStrength;
		color.xyz=min(color.xyz, lerp(color.xyz, soft, softenBlend));
	}

	//--- EasySoft: highlight softening --------------------------------
	//True halation: only the light that spills OUT of the bright core
	//(soft > sharp) is added. The bright core itself and all dark areas
	//are left untouched, so there is no global white lift.
	if (EnableHighlightSoftening)
	{
		float	lumSoft=MS_Luminance(soft);
		float	glowUpper=max(HighlightThreshold + HighlightSoftness, 0.001);
		float	glowMask=smoothstep(HighlightThreshold, glowUpper, lumSoft);
		float3	halo=max(soft.xyz - sharp.xyz, 0.0);
		color.xyz+=halo * glowMask * HighlightStrength;
	}

	//--- standard ENB chain ---------------------------------------------
	float	grayadaptation=TextureAdaptation.Sample(Sampler0, IN.txcoord0.xy).x;

#if (POSTPROCESS==1)

	grayadaptation=max(grayadaptation, 0.0);
	grayadaptation=min(grayadaptation, 50.0);
	//The adaptation texture stays black without enbadaptation.fx
	//(e.g. Community Shaders Effects 11): map it to "no adaptation"
	//(division by 1.0) instead of a huge brightness gain.
	if (grayadaptation<=0.0) grayadaptation=(1.0-EAdaptationMinV1)/EAdaptationMaxV1;
	color.xyz=color.xyz/(grayadaptation*EAdaptationMaxV1+EAdaptationMinV1);

	float cgray=dot(color.xyz, float3(0.27, 0.67, 0.06));
	cgray=pow(cgray, EContrastV1);
	float3 poweredcolor=pow(color.xyz, EColorSaturationV1);
	float newgray=dot(poweredcolor.xyz, float3(0.27, 0.67, 0.06));
	color.xyz=poweredcolor.xyz*cgray/(newgray+0.0001);

	float3	luma=color.xyz;
	float	lumamax=300.0;
	color.xyz=(color.xyz * (1.0 + color.xyz/lumamax))/(color.xyz + EToneMappingCurveV1);

#endif



#if (POSTPROCESS==2)

	grayadaptation=max(grayadaptation, 0.0);
	grayadaptation=min(grayadaptation, 50.0);
	if (grayadaptation<=0.0) grayadaptation=(1.0-EAdaptationMinV2)/EAdaptationMaxV2;
	color.xyz=color.xyz/(grayadaptation*EAdaptationMaxV2+EAdaptationMinV2);

	//Tabula Weather Look: darken exterior nights (eye adaptation otherwise lifts them)
	{
		float	nightWeight=1.0-smoothstep(0.10, 0.45, ENightDayFactor);
		nightWeight*=1.0-saturate(EInteriorFactor);
		color.xyz*=lerp(1.0, ENightExposure, nightWeight);
	}

	//color.xyz*=EBrightnessV2;
	color.xyz+=0.000001;
	float3 xncol=normalize(color.xyz);
	float3 scl=color.xyz/xncol.xyz;
	scl=pow(scl, EIntensityContrastV2);
	xncol.xyz=pow(xncol.xyz, EColorSaturationV2);
	color.xyz=scl*xncol.xyz;

	float	lumamax=EToneMappingOversaturationV2;
	color.xyz=(color.xyz * (1.0 + color.xyz/lumamax))/(color.xyz + EToneMappingCurveV2);

#endif



#if (POSTPROCESS==3)

	grayadaptation=max(grayadaptation, 0.0);
	grayadaptation=min(grayadaptation, 50.0);
	if (grayadaptation<=0.0) grayadaptation=(1.0-EAdaptationMinV3)/EAdaptationMaxV3;
	color.xyz=color.xyz/(grayadaptation*EAdaptationMaxV3+EAdaptationMinV3);

	float	lumamax=EToneMappingOversaturationV3;
	color.xyz=(color.xyz * (1.0 + color.xyz/lumamax))/(color.xyz + EToneMappingCurveV3);

#endif



#if (POSTPROCESS==4)

	grayadaptation=max(grayadaptation, 0.0);
	grayadaptation=min(grayadaptation, 50.0);
	if (grayadaptation<=0.0) grayadaptation=(1.0-EAdaptationMinV4)/EAdaptationMaxV4;
	color.xyz=color.xyz/(grayadaptation*EAdaptationMaxV4+EAdaptationMinV4);

	float Y = dot(color.xyz, float3(0.299, 0.587, 0.114)); //0.299 * R + 0.587 * G + 0.114 * B;
	float U = dot(color.xyz, float3(-0.14713, -0.28886, 0.436)); //-0.14713 * R - 0.28886 * G + 0.436 * B;
	float V = dot(color.xyz, float3(0.615, -0.51499, -0.10001)); //0.615 * R - 0.51499 * G - 0.10001 * B;
	Y=pow(Y, EBrightnessCurveV4);
	Y=Y*EBrightnessMultiplierV4;
//	Y=Y/(Y+EBrightnessToneMappingCurveV4);
//	float	desaturatefact=saturate(Y*Y*Y*1.7);
//	U=lerp(U, 0.0, desaturatefact);
//	V=lerp(V, 0.0, desaturatefact);
	color.xyz=V * float3(1.13983, -0.58060, 0.0) + U * float3(0.0, -0.39465, 2.03211) + Y;

	color.xyz=max(color.xyz, 0.0);
	color.xyz=color.xyz/(color.xyz+EBrightnessToneMappingCurveV4);

#endif


#ifdef E_CC_PALETTE
	//activated by UsePaletteTexture=true
	color.rgb=saturate(color.rgb);
	float3	brightness=grayadaptation;//adaptation luminance
	brightness=max(brightness.x, max(brightness.y, brightness.z));
	brightness.x=(brightness.x/(brightness.x+1.0));
	float3	palette;
	float2	uvpalette;
	uvpalette.y=brightness.x;
	uvpalette.x=color.r;
	palette.r=TexturePalette.SampleLevel(Sampler1, uvpalette, 0.0).r;
	uvpalette.x=color.g;
	palette.g=TexturePalette.SampleLevel(Sampler1, uvpalette, 0.0).g;
	uvpalette.x=color.b;
	palette.b=TexturePalette.SampleLevel(Sampler1, uvpalette, 0.0).b;
	color.rgb=palette.rgb;
#endif //E_CC_PALETTE


#ifdef E_CC_PROCEDURAL
	//activated by UseProceduralCorrection=true
	float	tempgray;
	float4	tempvar;
	float3	tempcolor;

	//+++ levels like in photoshop, including gamma, lightness, additive brightness
	color=max(color-ECCInBlack, 0.0) / max(ECCInWhite-ECCInBlack, 0.0001);
	if (ECCGamma!=1.0) color=pow(color, ECCGamma);
	color=color*(ECCOutWhite-ECCOutBlack) + ECCOutBlack;

	//+++ brightness
	color=color*ECCBrightness;

	//+++ contrast
	color=(color-ECCContrastGrayLevel) * ECCContrast + ECCContrastGrayLevel;

	//+++ saturation
	tempgray=dot(color.xyz, 0.3333);
	color=lerp(tempgray, color, ECCSaturation);

	//+++ desaturate shadows
	tempgray=dot(color.xyz, 0.3333);
	tempvar.x=saturate(1.0-tempgray);
	tempvar.x*=tempvar.x;
	tempvar.x*=tempvar.x;
	color=lerp(color, tempgray, ECCDesaturateShadows*tempvar.x);

	//+++ color balance
	color=saturate(color);
	tempgray=dot(color.xyz, 0.3333);
	float2	shadow_highlight=float2(1.0-tempgray, tempgray);
	shadow_highlight*=shadow_highlight;
	color.rgb+=(ECCColorBalanceHighlights*2.0-1.0)*color * shadow_highlight.x;
	color.rgb+=(ECCColorBalanceShadows*2.0-1.0)*(1.0-color) * shadow_highlight.y;

	//+++ channel mixer
	tempcolor=color;
	color.r=dot(tempcolor, ECCChannelMixerR);
	color.g=dot(tempcolor, ECCChannelMixerG);
	color.b=dot(tempcolor, ECCChannelMixerB);
#endif //E_CC_PROCEDURAL

	res.xyz=saturate(color);
	res.w=1.0;
	return res;
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//Vanilla post process. Do not modify
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
float4	PS_DrawOriginal(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float4	res;
	float4	color;

	float2	scaleduv=Params01[6].xy*IN.txcoord0.xy;
	scaleduv=max(scaleduv, 0.0);
	scaleduv=min(scaleduv, Params01[6].zy);

	color=TextureColor.Sample(Sampler0, IN.txcoord0.xy); //hdr scene color

	float4	r0, r1, r2, r3;
	r1.xy=scaleduv;
	r0.xyz = color.xyz;
	if (0.5<=Params01[0].x) r1.xy=IN.txcoord0.xy;
	r1.xyz = TextureBloom.Sample(Sampler1, r1.xy).xyz;
	r2.xy = TextureAdaptation.Sample(Sampler1, IN.txcoord0.xy).xy; //in skyrimse it two component

	r0.w=dot(float3(2.125000e-001, 7.154000e-001, 7.210000e-002), r0.xyz);
	r0.w=max(r0.w, 1.000000e-005);
	r1.w=(r2.x>0.0) ? r2.y/r2.x : 0.0; //guard 0/0 when no adaptation texture (Community Shaders Effects 11)
	r2.y=r0.w * r1.w;
	if (0.5<Params01[2].z) r2.z=0xffffffff; else r2.z=0;
	r3.xy=r1.w * r0.w + float2(-4.000000e-003, 1.000000e+000);
	r1.w=max(r3.x, 0.0);
	r3.xz=r1.w * 6.2 + float2(5.000000e-001, 1.700000e+000);
	r2.w=r1.w * r3.x;
	r1.w=r1.w * r3.z + 6.000000e-002;
	r1.w=r2.w / r1.w;
	r1.w=pow(r1.w, 2.2);
	r1.w=r1.w * Params01[2].y;
	r2.w=r2.y * Params01[2].y + 1.0;
	r2.y=r2.w * r2.y;
	r2.y=r2.y / r3.y;
	if (r2.z==0) r1.w=r2.y; else r1.w=r1.w;
	r0.w=r1.w / r0.w;
	r1.w=saturate(Params01[2].x - r1.w);
	r1.xyz=r1 * r1.w;
	r0.xyz=r0 * r0.w + r1;
	r1.x=dot(r0.xyz, float3(2.125000e-001, 7.154000e-001, 7.210000e-002));
	r0.w=1.0;
	r0=r0 - r1.x;
	r0=Params01[3].x * r0 + r1.x;
	r1=Params01[4] * r1.x - r0;
	r0=Params01[4].w * r1 + r0;
	r0=Params01[3].w * r0 - r2.x;
	r0=Params01[3].z * r0 + r2.x;
	r0.xyz=saturate(r0);
	r1.xyz=pow(r1.xyz, Params01[6].w);
	//active only in certain modes, like khajiit vision, otherwise Params01[5].w=0
	r1=Params01[5] - r0;
	res=Params01[5].w * r1 + r0;

//	res.xyz = color.xyz;
//	res.w=1.0;
	return res;
}



//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//techniques
//Techniques are drawn one after another and they use the result of
//the previous technique as input color to the next one. Passes with a
//RenderTarget annotation write into a temporary texture instead, which
//is read back explicitly by the later passes.
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
technique11 EasySoft <string UIName="EasySoft"; string RenderTarget="RenderTargetRGB32F";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Draw()));
		SetPixelShader(CompileShader(ps_5_0, PS_CopySharp()));
	}
}

technique11 EasySoft1 <string RenderTarget="RenderTargetRGBA64F";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Draw()));
		SetPixelShader(CompileShader(ps_5_0, PS_BlurHorizontal()));
	}
}

technique11 EasySoft2
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Draw()));
		SetPixelShader(CompileShader(ps_5_0, PS_BlurVertical()));
	}
}

technique11 EasySoft3
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Draw()));
		SetPixelShader(CompileShader(ps_5_0, PS_DrawFinal()));
	}
}



technique11 ORIGINALPOSTPROCESS <string UIName="Vanilla";> //do not modify this technique
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Draw()));
		SetPixelShader(CompileShader(ps_5_0, PS_DrawOriginal()));
	}
}
