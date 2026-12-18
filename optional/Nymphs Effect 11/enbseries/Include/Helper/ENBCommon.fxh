// ----------------------------------------------------------------------------------------------------------
// constants
// ----------------------------------------------------------------------------------------------------------
#define TO_STRING(x) #x
#define MERGE(x, y) x##y
#define RT(x) RenderTarget##x
#define TX(x) Texture##x

//==========//
// Globals  //
//==========//

#define Ljoss_DEBUG 1


float4	Timer;           // x = generic timer in range 0..1, period of 16777216 ms (4.6 hours), y = average fps, w = frame time elapsed (in seconds)
float4	ScreenSize;      // x = Width, y = 1/Width, z = Width/Height, w = Height/Width
float	AdaptiveQuality; // changes in range 0..1, 0 means full quality, 1 lowest dynamic quality (0.33, 0.66 are limits for quality levels)
float4	Weather;         // x = current weather index, y = outgoing weather index, z = weather transition, w = time of the day in 24 standart hours.
float4	TimeOfDay1;      // x = dawn, y = sunrise, z = day, w = sunset. Interpolators range from 0..1
float4	TimeOfDay2;      // x = dusk, y = night. Interpolators range from 0..1
float	ENightDayFactor; // changes in range 0..1, 0 means that night time, 1 - day time
float	EInteriorFactor; // changes 0 or 1. 0 means that exterior, 1 - interior
float4  SunDirection;    // Prepass exclusive. Refrence here: https://cdn.discordapp.com/attachments/335788870849265675/532859588203249666/unknown.png
float4  Params01[7];     // skyrimse parameters
float4  ENBParams01;     // x - bloom amount; y - lens amount
float4	AdaptationParameters; //x = AdaptationMin, y = AdaptationMax, z = AdaptationSensitivity, w = AdaptationTime multiplied by time elapsed
float   EAdaptiveQualityFactor; //changes in range 0..1, 0 means full quality, 1 lowest dynamic quality (0.33, 0.66 are limits for quality levels)
float4  LightParameters;        //xy=sun position on screen, w=visibility
float   FieldOfView;            //fov in degrees


static const float2 PixelSize  = float2(ScreenSize.y, ScreenSize.y * ScreenSize.z); // As in Reshade
static const float2 Resolution = float2(ScreenSize.x, ScreenSize.x * ScreenSize.w); // Display Resolution
static const float PI = 3.1415926535;
static const float rPI = 1.0 / PI;
float4	tempF1, tempF2, tempF3; //0,1,2,3,4,5,6,7,8,9

float4	tempInfo1;
float4	tempInfo2; // xy = cursor position of previous left click, zw = cursor position of previous right click

//==========//
// Textures //
//==========//
Texture2D			TextureCurrent;
Texture2D			TexturePrevious;
Texture2D			TextureDownsampled;  //color R16B16G16A16 64 bit or R11G11B10 32 bit hdr format. 1024*1024 size
Texture2D			TextureColor;        //color which is output of previous technique (except when drawed to temporary render target), R16B16G16A16 64 bit hdr format. 1024*1024 size
Texture2D			TextureBloom;		//vanilla or enb bloom
Texture2D			TextureLens;		//enb lens fx
Texture2D			TextureOriginal;     //color R16B16G16A16 64 bit or R11G11B10 32 bit hdr format, screen size. PLEASE AVOID USING IT BECAUSE OF ALIASING ARTIFACTS, UNLESS YOU FIX THEM
Texture2D			TextureDepth;        //scene depth R32F 32 bit hdr format, screen size. PLEASE AVOID USING IT BECAUSE OF ALIASING ARTIFACTS, UNLESS YOU FIX THEM
Texture2D			TextureAdaptation;	//vanilla or enb adaptation
Texture2D			TextureAperture;     //this frame aperture 1*1 R32F hdr red channel only. computed in PS_Aperture of enbdepthoffield.fx
Texture2D			TexturePalette;		//enbpalette texture, if loaded and enabled in [colorcorrection].
//temporary textures which can be set as render target for techniques via annotations like <string RenderTarget="RenderTargetRGBA32";>
Texture2D			RenderTarget1024;    //R16B16G16A16F 64 bit hdr format, 1024*1024 size
Texture2D			RenderTarget512;     //R16B16G16A16F 64 bit hdr format, 512*512 size
Texture2D			RenderTarget256;     //R16B16G16A16F 64 bit hdr format, 256*256 size
Texture2D			RenderTarget128;     //R16B16G16A16F 64 bit hdr format, 128*128 size
Texture2D			RenderTarget64;      //R16B16G16A16F 64 bit hdr format, 64*64 size
Texture2D			RenderTarget32;      //R16B16G16A16F 64 bit hdr format, 32*32 size
Texture2D			RenderTarget16;      //R16B16G16A16F 64 bit hdr format, 16*16 size
Texture2D			RenderTargetRGBA32;  //R8G8B8A8 32 bit ldr format, screen size
Texture2D           RenderTargetRGBA64; // R16B16G16A16 64 bit ldr format
Texture2D			RenderTargetRGBA64F; //R16B16G16A16F 64 bit hdr format, screen size
Texture2D           RenderTargetR16F; // R16F 16 bit hdr format with red channel only
Texture2D           RenderTargetR32F; // R32F 32 bit hdr format with red channel only
Texture2D           RenderTargetRGB32F; // 32 bit hdr format without alpha

//Texture for Tutorial

Texture2D CaliMaskIntro                                 <string ResourceName = "Textures/MaskTutorialIntro.jpg";>; //Partial screen to avoid masking game
Texture2D CalibrationHelperTutorialScreenIntro 			<string ResourceName = "Textures/01.TutorialIntro.jpg";>;
//Full screen instruction
Texture2D CaliMaskFull                                  <string ResourceName = "Textures/MaskFull.jpg";>;
Texture2D CalibrationHelperGamma 			            <string ResourceName = "Textures/02.Gamma.jpg";>;
Texture2D CalibrationHelperConfiguration	            <string ResourceName = "Textures/03.Configuration.jpg";>;
Texture2D CalibrationHelperBugReport    	            <string ResourceName = "Textures/04.BugReport.jpg";>;


// Texture for Black and white calibration tool
Texture2D CalibrationHelperBW			                <string ResourceName = "Textures/Black&WhiteLevel.jpg";>;
Texture2D CaliMaskPartial                               <string ResourceName = "Textures/MaskPartial.jpg";>;

//==========//
// Samplers //
//==========//
SamplerState    PointSampler
{
	Filter = MIN_MAG_MIP_POINT;
	AddressU = Clamp;
	AddressV = Clamp;
};
SamplerState    LinearSampler
{
	Filter = MIN_MAG_MIP_LINEAR;
	AddressU = Clamp;
	AddressV = Clamp;
};
SamplerState    WrapSampler
{
	Filter = MIN_MAG_MIP_LINEAR;
	AddressU = Wrap;
	AddressV = Wrap;
};
SamplerState    MirrorSampler
{
	Filter = MIN_MAG_MIP_LINEAR;
	AddressU = Mirror;
	AddressV = Mirror;
};
SamplerState    BorderSampler
{
	Filter = MIN_MAG_MIP_LINEAR;
	AddressU = Border;
	AddressV = Border;
};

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

// ----------------------------------------------------------------------------------------------------------
// vertex shader
// ----------------------------------------------------------------------------------------------------------
VS_OUTPUT_POST VS_Draw(VS_INPUT_POST IN)
{
    VS_OUTPUT_POST OUT;
    OUT.pos = float4(IN.pos.xyz, 1.0);
    OUT.txcoord0.xy = IN.txcoord.xy;
    return OUT;
}

// ----------------------------------------------------------------------------------------------------------
// Helpers functions
// ----------------------------------------------------------------------------------------------------------

#define remap(v, a, b) (((v) - (a)) / ((b) - (a)))
#define linearstep(a, b, v) saturate(remap(v, a, b))
#define min2(v) min(v.x, v.y)
#define max2(v) max(v.x, v.y)
#define min3(v) min(v.x, min(v.y, v.z))
#define max3(v) max(v.x, max(v.y, v.z))
#define min4(v) min(min(min(v.x, v.y), v.z), v.w)
#define max4(v) max(max(max(v.x, v.y), v.z), v.w)
float smin(float a, float b, float k) { float h = max(k-abs(a-b), 0.0) / k; return min(a,b) - h*h*k*(1.0/4.0);}
float3 smin(float3 a, float3 b, float k) { return float3(smin(a.x, b.x, k),smin(a.y, b.y, k),smin(a.z, b.z, k));}
float rand(float x) { return frac(x * 0.024390243); }
float rand21(float2 uv) {float2 noise = frac(sin(dot(uv, float2(12.9898, 78.233) * 2.0)) * 43758.5453); return (noise.x + noise.y) * 0.5;}
float rand11(float x) { return frac(x * 0.024390243);}
float permute(float x) { return ((34.0 * x + 1.0) * x) % 289.0; }


// Get Luma function by TreyM
// Luma Coefficients
#define Rec709      0
#define Rec709_5    1
#define Rec601      2
#define Rec2020     3
#define Lum333      4

// Calculate perceived luminance color by using the ITU-R BT standards
float GetLuma(in float3 color, int btspec)
{
    static const float3 LumaCoeff[5] =
    {
        // 0: HD TV - Rec.709
        float3(0.2126, 0.7152f, 0.0722),
        // 1: HD TV - Rec.709-5
        float3(0.212395, 0.701049, 0.086556),
        // 2: CRT TV - Rec.601
        float3(0.299, 0.587, 0.114),
        // 3: HDR Spec - Rec.2020
        float3(0.2627, 0.6780, 0.0593),
        // 4: Incorrect Equal Weighting
        float3(0.3333, 0.3333, 0.3333)
    };

    //return sqrt(dot(color.rgb * color.rgb, LumaCoeff[btspec])); // Requires sRGB input
    return dot(color.rgb, LumaCoeff[btspec]);
}

float linearDepth(float nonLinDepth, float depthNearVar, float depthFarVar) {
/// Implementation example;
///   VAR = linearDepth(eDepth, fFromFarDepth, fFromNearDepth);

  return (2.0 * depthNearVar) / (depthFarVar + depthNearVar - nonLinDepth * (depthFarVar - depthNearVar));
}


// Depth Linearization (Thanks to Marty and Trey)
float GetLinearizedDepth(float2 coord)
{
    float depth = TextureDepth.Sample(PointSampler, coord);
    depth *= rcp(mad(depth,-2999.0,3000.0));
    return depth;
}

float4 BicubicFilter( Texture2D InputTex, sampler texSampler, float2 texcoord)
{
    // Get size of input tex
    float2 texsize;
    InputTex.GetDimensions( texsize.x, texsize.y );

    float4 uv;
    uv.xy = texcoord * texsize;

    //distant to nearest center
    float2 center  = floor(uv - 0.5) + 0.5;
    float2 dist1st = uv - center;
    float2 dist2nd = dist1st * dist1st;
    float2 dist3rd = dist2nd * dist1st;

    //B-Spline weights
    float2 weight0 =     -dist3rd + 3 * dist2nd - 3 * dist1st + 1;
    float2 weight1 =  3 * dist3rd - 6 * dist2nd               + 4;
    float2 weight2 = -3 * dist3rd + 3 * dist2nd + 3 * dist1st + 1;
    float2 weight3 =      dist3rd;

    weight0 += weight1;
    weight2 += weight3;

    //sample point to utilize bilinear filtering interpolation
    uv.xy  = center - 1 + weight1 / weight0;
    uv.zw  = center + 1 + weight3 / weight2;
    uv    /= texsize.xyxy;

    //Sample and blend
    return ( weight0.y * ( InputTex.Sample( texSampler, uv.xy) * weight0.x + InputTex.Sample( texSampler, uv.zy) * weight2.x) +
             weight2.y * ( InputTex.Sample( texSampler, uv.xw) * weight0.x + InputTex.Sample( texSampler, uv.zw) * weight2.x)) / 36;
}




// Calculates the edges of the supplied texture.
// Feed the function with texcoords and pixelsize of the texture.
// Tipp: Multiply the pixelsize to get thiccer lines.
struct EdgeData
{
    float Mid, Left, Right, Bottom, Top; // Directions
    float Edges;
    float Depths[4];
};

float2    EdgeOffsets[4] =
{
    float2( 1.0,  0.0), // Right
    float2(-1.0,  0.0), // Left
    float2( 0.0,  1.0), // Bottom
    float2( 0.0, -1.0)  // Top
};

float getEdges(Texture2D InputTex, float2 coord, float2 Pixelsize)
{
    EdgeData Edge;

    for (int i = 0; i < 4; i++)
    {
        Edge.Depths[i] = InputTex.Sample(PointSampler, coord + EdgeOffsets[i] * Pixelsize);
    }

    Edge.Mid     = InputTex.Sample(PointSampler, coord);
    Edge.Right   = abs(Edge.Mid - Edge.Depths[0]);
    Edge.Left    = abs(Edge.Mid - Edge.Depths[1]);
    Edge.Bottom  = abs(Edge.Mid - Edge.Depths[2]);
    Edge.Top     = abs(Edge.Mid - Edge.Depths[3]);
    Edge.Edges   = Edge.Right + Edge.Left + Edge.Bottom + Edge.Top;

    return Edge.Edges;
}





float3 triDither(float3 color, float2 uv, float timer, int BIT_DEPTH)
{
    float bitstep = pow(2.0, BIT_DEPTH) - 1.0;
    float lsb = 1.0 / bitstep;
    float lobit = 0.5 / bitstep;
    float hibit = (bitstep - 0.5) / bitstep;

    float3 m = float3(uv, rand21(uv + timer)) + 1.0;
    float h = permute(permute(permute(m.x) + m.y) + m.z);

    float3 noise1, noise2;
    noise1.x = rand11(h); h = permute(h);
    noise2.x = rand11(h); h = permute(h);
    noise1.y = rand11(h); h = permute(h);
    noise2.y = rand11(h); h = permute(h);
    noise1.z = rand11(h); h = permute(h);
    noise2.z = rand11(h);

    float3 lo = saturate(remap(color.xyz, 0.0, lobit));
    float3 hi = saturate(remap(color.xyz, 1.0, hibit));
    float3 uni = noise1 - 0.5;
    float3 tri = noise1 - noise2;

    return float3(
        lerp(uni.x, tri.x, min(lo.x, hi.x)),
        lerp(uni.y, tri.y, min(lo.y, hi.y)),
        lerp(uni.z, tri.z, min(lo.z, hi.z))) * lsb;
}

//////////////////////////////////////////////////
// Techniques Macro                             //
//////////////////////////////////////////////////
#define TECHNIQUE(name, vs, ps) \
    technique11 name \
    { \
        pass p0 \
        { \
            SetVertexShader(CompileShader(vs_5_0, vs)); \
            SetPixelShader(CompileShader(ps_5_0, ps)); \
        } \
    }
#define TECH_NAME(name) string UIName = name
#define TECH_RT(rt) string RenderTarget = TO_STRING(RT(rt))