//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// ENBSeries TES Skyrim SE hlsl DX11 format, sample file of lens
// visit http://enbdev.com for updates
// Author: Boris Vorontsov
// It's works with hdr input and output
// Lens texture is screen size
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//                                                                      
//  Anamorphic Lens Flare (ALF) by kingeric1992
//         inspired by John Chapman,    Pseudo Lens Flare
//                     Boris Vorontsov, Original enblens.fx
//  for more info, visit
//    Crazy Flare (ENB original)
//      http://enbseries.enbdev.com/forum/viewtopic.php?f=7&t=3697
//    Weather FX  (ENB original)
//      http://enbseries.enbdev.com/forum/viewtopic.php?f=7&t=3293
//
//  update: June 19, 2015
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// Skyrim SE preset by Skysan4298
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
#include "Weathers/_ShaderWeatherIndex.fxh"

//+++++++++++++++++++++++++++++
//internal parameters, modify or add new
//+++++++++++++++++++++++++++++
bool WfxHeader01	<string UIName = "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1";> = {false};
bool WfxTitle01 < string UIName = "Weather Fx lens"; > = {false};
bool WfxCredits01 < string UIName = "by Skysan4298 && kingeric1992"; > = {false};
bool WfxHeader02	<string UIName = "~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~1";> = {false};

bool  LUMA_Info1 <
	string UIName= "LUMA: 0(rgb average), 1(Rec.601), 2(Rec.709)";
> = {false};
int	LUMA_MODE <
	string UIName="   Luminance weight";
	float UIMin=0;
	float UIMax=2;
> = {0};

bool 	ENABLE_ALF	  			<string UIName="Enable ALF effects"; > = {true};
int  	ALF_SAMPLE 				<string UIName="   ALF_SAMPLE";float UIMax=100;float UIMin=0;  > = {28};
float   ALF_Width     			<string UIName="   ALF_Width"; float UIMax=0.2;float UIMin=0;  > = {0.07};
float   ALF_Curve     			<string UIName="   ALF_Curve";                 float UIMin=0;  > = {1.85};
float   ALF_Secondary 			<string UIName="   ALF_Secondary";             float UIMin=0;  > = {0.05};
float   ALF_Intensity 			<string UIName="   ALF_Intensity";             float UIMin=0;  > = {1.0};
float3  ALF_Tint      			<string UIName="   ALF_Tint"; string UIWidget="color";         > = {0.376, 0.376, 0.769};
float   ALF_offsetLimit      	= 0.55;

#define WEATHER_RAIN_TYPE       0   //[0,  1], Select rain type, 0== droplets, 1== dynamic lens dirt.

#include "enbWeather.fxh"

bool ENABLE_DIRT <
	string UIName =  "Enable lens dirt";
> = {false};

Texture2D LensMaskTexture
<
	string UIName = "Lens: Mask Texture";
	string ResourceName = "Textures/enblensmask.png";
>;

Texture2D frostTexture
<
	string UIName = "Frost texture";
	string ResourceName = "Textures/frost.png";
>;

Texture2D rainWeather
<
	string UIName = "Rain texture";
	string ResourceName = "Textures/rainDrop.png";
>;

float	ELensReflectionIntensity
<
	string UIName="Lens: ReflectionIntensity";
	string UIWidget="spinner";
	float UIMin=0.0;
	float UIMax=1000.0;
> = {1.0};

float	ELensReflectionPower
<
	string UIName="Lens: ReflectionPower";
	string UIWidget="spinner";
	float UIMin=0.5;
	float UIMax=100.0;
> = {8.0};

float	ELensDirtIntensity
<
	string UIName="Lens: DirtIntensity";
	string UIWidget="spinner";
	float UIMin=0.0;
	float UIMax=1000.0;
> = {1.0};

float	ELensDirtPower
<
	string UIName="Lens: DirtPower";
	string UIWidget="spinner";
	float UIMin=0.0;
	float UIMax=100.0;
> = {2.0};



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
float	FieldOfView;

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
//mod parameters, do not modify
//+++++++++++++++++++++++++++++
Texture2D			TextureDownsampled; //color R16B16G16A16 64 bit or R11G11B10 32 bit hdr format. 1024*1024 size
Texture2D			TextureColor; //color which is output of previous technique (except when drawed to temporary render target), R16B16G16A16 64 bit hdr format. screen size

Texture2D			TextureOriginal; //color R16B16G16A16 64 bit or R11G11B10 32 bit hdr format, screen size. PLEASE AVOID USING IT BECAUSE OF ALIASING ARTIFACTS, UNLESS YOU FIX THEM
Texture2D			TextureDepth; //scene depth R32F 32 bit hdr format, screen size. PLEASE AVOID USING IT BECAUSE OF ALIASING ARTIFACTS, UNLESS YOU FIX THEM
Texture2D			TextureAperture; //this frame aperture 1*1 R32F hdr red channel only. computed in PS_Aperture of enbdepthoffield.fx

//temporary textures which can be set as render target for techniques via annotations like <string RenderTarget="RenderTargetRGBA32";>
Texture2D			RenderTarget1024; //R16B16G16A16F 64 bit hdr format, 1024*1024 size
Texture2D			RenderTarget512; //R16B16G16A16F 64 bit hdr format, 512*512 size
Texture2D			RenderTarget256; //R16B16G16A16F 64 bit hdr format, 256*256 size
Texture2D			RenderTarget128; //R16B16G16A16F 64 bit hdr format, 128*128 size
Texture2D			RenderTarget64; //R16B16G16A16F 64 bit hdr format, 64*64 size
Texture2D			RenderTarget32; //R16B16G16A16F 64 bit hdr format, 32*32 size
Texture2D			RenderTarget16; //R16B16G16A16F 64 bit hdr format, 16*16 size
Texture2D			RenderTargetRGBA32; //R8G8B8A8 32 bit ldr format, screen size
Texture2D			RenderTargetRGBA64F; //R16B16G16A16F 64 bit hdr format, screen size

SamplerState		Sampler0
{
	Filter = MIN_MAG_MIP_POINT;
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

struct VS_OUTPUT_WEATHER
{
    float4 vpos     : SV_POSITION;
    float2 txcoord0 : TEXCOORD0;
    float3 wconst   : TEXCOORD1;
};

//////////////////////////////////////////////////////////////////////////
//  Funstions                                                           //
//////////////////////////////////////////////////////////////////////////

float   Lum(float3 color)
{
	float3 luma_value = float3(0.333, 0.333, 0.333);
	if(LUMA_MODE == 1) {
		luma_value = float3(0.299, 0.587, 0.114);
	}
	if(LUMA_MODE == 2) {
		luma_value = float3(0.2125, 0.7154, 0.0721);
	}
    return dot(color, luma_value);
	
}

float   Random(float2 co)
{
    return frac(sin(dot(co.xy, float2(12.9898, 78.233))) * 43758.5453);
}

float3	FuncBlur(Texture2D inputtex, float2 uvsrc, float srcsize, float destsize)
{
	const float	scale=4.0; //blurring range, samples count (performance) is factor of scale*scale
	//const float	srcsize=1024.0; //in current example just blur input texture of 1024*1024 size
	//const float	destsize=1024.0; //for last stage render target must be always 1024*1024

	float2	invtargetsize=scale/srcsize;
	invtargetsize.y*=ScreenSize.z; //correct by aspect ratio


	float2	fstepcount;
	fstepcount=srcsize;

	fstepcount*=invtargetsize;
	fstepcount=min(fstepcount, 16.0);
	fstepcount=max(fstepcount, 2.0);

	int	stepcountX=(int)(fstepcount.x+0.4999);
	int	stepcountY=(int)(fstepcount.y+0.4999);

	fstepcount=1.0/fstepcount;
	float4	curr=0.0;
	curr.w=0.000001;
	float2	pos;
	float2	halfstep=0.5*fstepcount.xy;
	pos.x=-0.5+halfstep.x;
	invtargetsize *= 2.0;
	for (int x=0; x<stepcountX; x++)
	{
		pos.y=-0.5+halfstep.y;
		for (int y=0; y<stepcountY; y++)
		{
			float2	coord=pos.xy * invtargetsize + uvsrc.xy;
			float3	tempcurr=inputtex.Sample(Sampler1, coord.xy).xyz;
			float	tempweight;
			float2	dpos=pos.xy*2.0;
			float	rangefactor=dot(dpos.xy, dpos.xy);
			//loosing many pixels here, don't program such unefficient cycle yourself!
			tempweight=saturate(1001.0 - 1000.0*rangefactor);//arithmetic version to cut circle from square
			tempweight*=saturate(1.0 - rangefactor); //softness, without it bloom looks like bokeh dof
			curr.xyz+=tempcurr.xyz * tempweight;
			curr.w+=tempweight;

			pos.y+=fstepcount.y;
		}
		pos.x+=fstepcount.x;
	}
	curr.xyz/=curr.w;

	//curr.xyz=inputtex.Sample(Sampler1, uvsrc.xy);

	return curr.xyz;
}

//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
VS_OUTPUT_POST	VS_Quad(VS_INPUT_POST IN)
{
	VS_OUTPUT_POST	OUT;
	float4	pos;
	pos.xyz=IN.pos.xyz;
	pos.w=1.0;
	OUT.pos=pos;
	OUT.txcoord0.xy=IN.txcoord.xy;
	return OUT;
}

VS_OUTPUT_WEATHER	VS_Snow(VS_INPUT_POST IN)
{
    VS_OUTPUT_WEATHER OUT;

    float2 lvl;
    if(Weather.x > (SNOW_1_START - 0.2) && Weather.x < (SNOW_1_ENDS + 0.2))
        lvl.x = 1;
    else if(Weather.x > (SNOW_2_START - 0.2) && Weather.x < (SNOW_2_ENDS + 0.2))
        lvl.x = 2;
    else if(Weather.x > (SNOW_3_START - 0.2) && Weather.x < (SNOW_3_ENDS + 0.2))
        lvl.x = 3;
    else
        lvl.x = 0;
        
    if(Weather.y > (SNOW_1_START - 0.2) && Weather.y < (SNOW_1_ENDS + 0.2))
        lvl.y = 1;
    else if(Weather.y > (SNOW_2_START - 0.2) && Weather.y < (SNOW_2_ENDS + 0.2))
        lvl.y = 2;
    else if(Weather.y > (SNOW_3_START - 0.2) && Weather.y < (SNOW_3_ENDS + 0.2))
        lvl.y = 3;
    else
        lvl.y = 0;
        
    lvl.xy /= 3;
    lvl    *= (1 - EInteriorFactor);
        
    OUT.vpos        = float4(IN.pos.x, IN.pos.y, IN.pos.z, 1.0);
    OUT.txcoord0.xy = IN.txcoord.xy; // + TempParameters.xy;
    OUT.wconst      = lerp(lvl.y, lvl.x, Weather.z);
    
    return OUT;
}

VS_OUTPUT_WEATHER	VS_Rain(VS_INPUT_POST IN, uniform float4 seed, uniform float toffset)
{
	if(!ENABLE_RAIN_FX) 	{
		seed = float4(1,1,1,1);
		toffset = 0;
	}
    VS_OUTPUT_WEATHER OUT;  
	
    float2 rainlvl;
    if(Weather.x > (RAIN_1_START - 0.2) && Weather.x < (RAIN_1_ENDS + 0.2))
        rainlvl.x = 1;
    else if(Weather.x > (RAIN_2_START - 0.2) && Weather.x < (RAIN_2_ENDS + 0.2))
        rainlvl.x = 2;
    else if(Weather.x > (RAIN_3_START - 0.2) && Weather.x < (RAIN_3_ENDS + 0.2))
        rainlvl.x = 3;
    else
        rainlvl.x = 0;
    
    if(Weather.y > (RAIN_1_START - 0.2) && Weather.y < (RAIN_1_ENDS + 0.2))
        rainlvl.y = 1;
    else if(Weather.y > (RAIN_2_START - 0.2) && Weather.y < (RAIN_2_ENDS + 0.2))
        rainlvl.y = 2;
    else if(Weather.y > (RAIN_3_START - 0.2) && Weather.y < (RAIN_3_ENDS + 0.2))
        rainlvl.y = 3;
    else
        rainlvl.y = 0;
    
    rainlvl /= 3;
    rainlvl *= (1 - EInteriorFactor);

    float  frequency = lerp( 0, Rain_Freqency, lerp(rainlvl.x, rainlvl.y, step(Weather.z, 0.5)));
    float  time      = (Timer.x * 16777.216 + toffset) * frequency;
    float2 timeconst = float2(floor(time), frac(time));
    float  random    = Random( float2(timeconst.x, seed.z));       
    float  size      = lerp( Rain_SizeMin, Rain_SizeMax, pow(random, lerp(1, Rain_SizeCurve, rainlvl.y)));
    float2 offset    = float2( Random( float2(timeconst.x, seed.x)), Random( float2(timeconst.x, seed.y))) * 2 - 1;
    float  angle     = Random(float2(timeconst.x, seed.y)); // * 6.28;
    size            *= 1 + timeconst.y * 0.2;//enlarge

#if (WEATHER_RAIN_TYPE == 0)
    float  ratio     = lerp(Droplet_Ratio_Min, Droplet_Ratio_Max, Random(float2(timeconst.x, seed.w)));
    float2 rotate;
    sincos(angle, rotate.y, rotate.x);
    float2 pos       = IN.pos.xy * size * float2(ratio, ScreenSize.z);
    //pos = float2( dot(pos, rotate * float2( 1, -1)), dot(pos, rotate.yx)); // enable this line for rotation
#else
    float2 pos       = IN.pos.xy * size * float2(1, ScreenSize.z);
#endif

    OUT.vpos         = float4(pos - offset, IN.pos.z, 1.0);;
    OUT.txcoord0.xy  = IN.txcoord.xy;
    OUT.wconst       = (frequency > 0 )? pow( 1 - timeconst.y, 0.3) * (abs(Weather.z - 0.5) * 2): 0; //Alpha, fades during transition  
    OUT.wconst.x     = timeconst;
    //OUT.wconst.y     = angle; // enable this line for rotation 

    return OUT;
	
}

#if (WEATHER_RAIN_TYPE == 0)
// Droplets(rainFX) PS
float4 PS_Droplets(VS_OUTPUT_WEATHER IN, float4 v0 : SV_Position0, uniform float2 seed) : SV_Target
{
	clip(!ENABLE_RAIN_FX ? -1 : 1 );  // just exit if WEATHER is not enabled

    clip((IN.wconst.z < 0.001)? -1:1 );//discard if weather constant == 0
    float2 coord = IN.txcoord0.xy;
    float2 sscoord = ScreenSize.y * v0.xy;
    sscoord.y *= (ScreenSize.z > 1.78 ? 1.778 : ScreenSize.z);  

    float  intensity = lerp(Rain_Intensity_N, Rain_Intensity_D, ENightDayFactor);
    
    float2 index = float2(Random(float2(IN.wconst.x, seed.x)), Random(float2(IN.wconst.x, seed.y)));
    index *= WEATHER_DROPLET_GRID;
    index  = floor(index) + coord;

    float3 normal = rainWeather.Sample(Sampler1, index / WEATHER_DROPLET_GRID).rgb - 0.5;
    normal *= 2;
    normal.xy = normalize(normal.xy) * pow(length(normal.xy), Droplet_Offset_Curve);
    
    float2 rotate;
    sincos(-IN.wconst.y, rotate.y, rotate.x);
    normal.xy = float2( dot(normal.xy, rotate * float2( 1, -1)), dot(normal.xy, rotate.yx));

    float4 res = RenderTarget256.Sample(Sampler1, sscoord + normal.xy * Droplet_Offset_Scale);
    res.a = IN.wconst.z * smoothstep(Droplet_Feather.x, Droplet_Feather.y, normal.z);
	res.rgb *= intensity * res.a;
    res.a   *= 0.75;

    return res;
}
#else
// Dynamic Lens Dirt(rainFX) PS
float4 PS_Rain(VS_OUTPUT_WEATHER IN, float4 v0 : SV_Position0) : SV_Target
{
	clip(!ENABLE_RAIN_FX ? -1 : 1 );  // just exit if WEATHER is not enabled

    clip((IN.wconst.z < 0.001)? -1:1 );//discard if weather constant == 0
    
    float2 coord     = IN.txcoord0.xy - 0.5;
    float2 pixelSize = ScreenSize.y;
    pixelSize.y     *= ScreenSize.z;
    float  theta     = ( length(coord) == 0)? 0 : atan2(coord.y, coord.x) + 3.1415926;
    float  leaf      = 6.28318530 / Dirt_ShutterLeaf;
    float  delta     = (theta + Dirt_Angle) % leaf;
    delta           -= leaf * 0.5;
    float  r         = lerp(1, cos(leaf * 0.5) / cos(delta), Dirt_ShutterShape) * 0.5;
    
    float  intensity = lerp(Rain_Intensity_N, Rain_Intensity_D, ENightDayFactor);
    float  curve     = lerp(Dirt_Curve_N, Dirt_Curve_D, ENightDayFactor);
    
    //Lens Dirt coloring by Boris
    float4 templens  = RenderTarget32.Sample(Sampler1, v0 * pixelSize);
    float  maxlens   = max(templens.r, max( templens.g, templens.b));
    float  tempnor   = maxlens / ( 1.0 + maxlens);
    templens.rgb    *= pow(tempnor, curve) * intensity * IN.wconst.z;
    templens.a       = lerp(IN.wconst.z, 0, Dirt_DestWeight);
    templens        *= 1 - smoothstep(r - 0.1, r,length(coord));
    return templens;
}
#endif

//draw in several passes to different render targets
float4	PS_Resize(VS_OUTPUT_POST IN, float4 v0 : SV_Position0,
	uniform Texture2D inputtex, uniform float srcsize, uniform float destsize) : SV_Target
{
	float4	res;

	res.xyz=FuncBlur(inputtex, IN.txcoord0.xy, srcsize, destsize);

	res=max(res, 0.0);
	res=min(res, 16384.0);

	res.w=1.0;
	return res;
}

//ALF + Dirt, FullScreen, reduced res
float4 PS_Draw(VS_OUTPUT_POST IN, float4 v0 : SV_Position0) : SV_Target
{
	float4	LensParameters; //internal variable from skyrim mod
	LensParameters.x=ELensReflectionIntensity;
	LensParameters.y=ELensReflectionPower;
	LensParameters.z=ELensDirtIntensity;
	LensParameters.w=ELensDirtPower;

    float2 coord = IN.txcoord0;
    float4 res   = 0;
	if(ENABLE_DIRT) {
		float3 dirt   = RenderTarget32.Sample(Sampler1, coord.xy).rgb;
		float3 mask   = LensMaskTexture.Sample(Sampler1, coord.xy).rgb;
		float  normal = max(dirt.x, max(dirt.y, dirt.z));
		normal = pow( normal / ( 1.0 + normal), 1 - LensParameters.w / 10);
		res.rgb += mask * dirt * normal * LensParameters.z;
	}  //Lens Dirt

	if(ENABLE_ALF) {
		for(int i=0; i < ALF_SAMPLE; i++)
		{
			float2 offset = float2(i - (ALF_SAMPLE - 1) * ALF_offsetLimit, 0) * ALF_Width;
			offset+= coord;
			float  normal = (abs(offset.x - ALF_offsetLimit) > ALF_offsetLimit)? 0:1;
			
			res.a += pow(Lum(TextureDownsampled.Sample(Sampler1,offset).rgb), ALF_Curve) * normal;
		}
		res.a /= ALF_SAMPLE;
	}

	return res;
}

//Post Process, ALF
float4  PS_PostProcess(VS_OUTPUT_WEATHER IN, float4 v0 : SV_Position0) : SV_Target
{
    float2 coord = IN.txcoord0.xy;
    float4 res = TextureColor.Sample(Sampler1, coord);
    
    res.rgb  = max( min( res.rgb, 32768.0), 0.0);

	if(ENABLE_ALF) {
		res.a = 0;
		coord = IN.txcoord0.xy;
		for(int i=0; i < ALF_SAMPLE; i++)
		{
			float2 offset = float2(i - (ALF_SAMPLE - 1) * ALF_offsetLimit, 0) * ALF_Width / ALF_SAMPLE;
			offset+= coord;
			float weight = (abs(offset.x - ALF_offsetLimit) > ALF_offsetLimit)? 0:1;
			res.a += TextureColor.Sample(Sampler1, offset).a * weight;
			res.a += TextureColor.Sample(Sampler1, 1 - offset).a * ALF_Secondary * weight;
		}
		res.a /= ALF_SAMPLE;
		float3 alf = RenderTarget128.Sample(Sampler1, coord).rgb + RenderTarget512.Sample(Sampler1, coord).rgb;
		res.rgb += alf * res.a * ALF_Tint * lerp(ALF_Intensity, min(0.25, ALF_Intensity), min((alf.rgb < 0.5 ? alf.rgb-0.25 : alf.rgb), 1.0));
	}

	if(ENABLE_FROST_FX) {
		float  r          = length(IN.txcoord0.xy - 0.5);   
		float4 frostmask  = frostTexture.Sample(Sampler1, IN.txcoord0.xy);
		frostmask.rgb += RenderTarget32.Sample(Sampler1, IN.txcoord0.xy).rgb;
		float  frostradii = lerp( 0.7071, Frost_MinRadii, IN.wconst.x);
		float  intensity  = lerp(Frost_Intensity_N, Frost_Intensity_D, ENightDayFactor);
		
		res   += frostmask * intensity * smoothstep( frostradii, 0.7071, r);
		res.a *= smoothstep( frostradii + Frost_FeatherRadii * (sin(Timer.x * 105360.91648 * Frost_Frequency) + 1) * 0.2, frostradii + Frost_FeatherRadii, r);
	}

    return res;
}


//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
// Techniques are drawn one after another and they use the result of
// the previous technique as input color to the next one.  The number
// of techniques is limited to 255.  If UIName is specified, then it
// is a base technique which may have extra techniques with indexing
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//lens example, draw using several techniques and several render targets
technique11 MultiPassLens <string UIName="Kingeric1992"; string RenderTarget="RenderTarget512";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Quad()));
		SetPixelShader(CompileShader(ps_5_0, PS_Resize(TextureDownsampled, 1024.0, 512.0)));
	}
}

technique11 MultiPassLens1 <string RenderTarget="RenderTarget256";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Quad()));
		SetPixelShader(CompileShader(ps_5_0, PS_Resize(RenderTarget512, 512.0, 256.0)));
	}
}

technique11 MultiPassLens2 <string RenderTarget="RenderTarget128";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Quad()));
		SetPixelShader(CompileShader(ps_5_0, PS_Resize(RenderTarget256, 256.0, 128.0)));
	}
}

technique11 MultiPassLens3 <string RenderTarget="RenderTarget32";>
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Quad()));
		SetPixelShader(CompileShader(ps_5_0, PS_Resize(RenderTarget128, 128.0, 32.0)));
	}
}

technique11 MultiPassLens4
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Quad()));
		SetPixelShader(CompileShader(ps_5_0, PS_Draw()));
	}
}

//in last pass output to lens texture of screen size
technique11 MultiPassLens5
{
	pass p0
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Snow()));
		SetPixelShader(CompileShader(ps_5_0, PS_PostProcess()));
	}

	pass p1
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Rain(float4(72, 11, 19, 5), 1.7)));
#if (WEATHER_RAIN_TYPE == 0)
		SetPixelShader(CompileShader(ps_5_0, PS_Droplets(float2(3, 5))));
#else
		SetPixelShader(CompileShader(ps_5_0, PS_Rain()));
#endif
	}

	pass p2
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Rain(float4(88, 3, 500, 11), 2.9)));
#if (WEATHER_RAIN_TYPE == 0)
		SetPixelShader(CompileShader(ps_5_0, PS_Droplets(float2(2, 7))));
#else
		SetPixelShader(CompileShader(ps_5_0, PS_Rain()));
#endif
	}

	pass p3
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Rain(float4(20, 100, 700, 9), 3.7)));
#if (WEATHER_RAIN_TYPE == 0)
		SetPixelShader(CompileShader(ps_5_0, PS_Droplets(float2(11, 13))));
#else
		SetPixelShader(CompileShader(ps_5_0, PS_Rain()));
#endif
	}

	pass p4
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Rain(float4(150, 53, 250, 7), 1.3)));
#if (WEATHER_RAIN_TYPE == 0)
		SetPixelShader(CompileShader(ps_5_0, PS_Droplets(float2(17, 19))));
#else
		SetPixelShader(CompileShader(ps_5_0, PS_Rain()));
#endif
	}

	pass p5
	{
		SetVertexShader(CompileShader(vs_5_0, VS_Rain(float4(66, 220, 250, 19), 0)));
#if (WEATHER_RAIN_TYPE == 0)
		SetPixelShader(CompileShader(ps_5_0, PS_Droplets(float2(23, 29))));
#else
		SetPixelShader(CompileShader(ps_5_0, PS_Rain()));
#endif
	}

}

