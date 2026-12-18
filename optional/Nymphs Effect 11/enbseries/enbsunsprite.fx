//////////////////////////////////////////////////////////////////////////
//                                                                      //
//  ENBSeries effect file                                               //
//  visit http://enbdev.com for updates                                 //
//  Copyright (c) 2007-2013 Boris Vorontsov                             //
//                                                                      //
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++//
//                                                                      //
//  enbsunsprite.fx created by kingeric1992                             //
//      dedicate to                                                     //
//          "Frazetta ENB - Human Temporal Glare Sunsprite" by Veeblix  //
//  nexus link:                                                         //
//      http://www.nexusmods.com/skyrim/mods/61405/                     //
//                                                                      //
//  for more info about sunsprite, check                                //
//      http://enbseries.enbdev.com/forum/viewtopic.php?f=7&t=3549      //
//                                                                      //
//  update: Feb.1.2015                                                  //
//////////////////////////////////////////////////////////////////////////
//                                                                      //
//  description                                                         //
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++//
//                                                                      //
//      The purpose of this fx is to mimc human eye, so there are no    //
//  extra sprits/flare/ghost present in complex lens set in camera lens //
//  systems, just a single sun glare cause by diffraction.              //
//                                                                      //
//      This file features dynamic effect, blinking, moire, spikes.etc  //
//  as Veeblix intended.                                                //
//                                                      kingeric1992    //
//////////////////////////////////////////////////////////////////////////
//                                                                      //
//  internal parameters, can be modified                                //
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++//
//                                                                      //
//  place "//" before "#define" to disable specific feature entirely,   //
//  equivalent to setting effect intensity 0, but save some performance //
//  by skipping computation.                                            //
//                                                                      //
//  example:                                                            //
//      //#define example                                               //
//                                                                      //
//////////////////////////////////////////////////////////////////////////

// Include Needes Values
#include "Include/Helper/ENBCommon.fxh"
#include "Include/Helper/ReforgedUI.fxh"
#include "Weathers/_ShaderWeatherIndex.fxh"

#define PARAM_Glare_Intensity      TODI
#define PARAM_Glare_Scale        TODI
#define PARAM_Glare_Tint       TODI


#define PARAM_Moire_Vib_Frequency   SINGLE
#define PARAM_Moire_Vib_Scale   SINGLE
#define PARAM_Moire_Offset   SINGLE
#define PARAM_Dynamic_Rotate_Mod   SINGLE

#define PARAM_Blink_Axis   SINGLE
#define PARAM_Blink_Frequency   SINGLE
#define PARAM_Blink_Timemod   SINGLE
#define PARAM_Blink_AngleMax   SINGLE
#define PARAM_Blink_AngleMin   SINGLE
#define PARAM_Blink_Angle_Width   SINGLE
#define PARAM_Blink_Intensity   SINGLE

#define PARAM_Spike_Intensity  SINGLE
#define PARAM_Spike_Frequency   SINGLE
#define PARAM_Spike_Speed   SINGLE
#define PARAM_Spike_Width   SINGLE

#define UI_SEPARATOR_MODE COLON
#define UI_INDENT_MODE INDENT

#define UI_CATEGORY Statics
UI_SEPARATOR_CUSTOM("Statics")
UI_FLOAT_MULTI(PARAM_Glare_Intensity, Glare_Intensity, "Glare Intensity", -1.0, 1.0, 0.05) //glare intensity
UI_FLOAT_MULTI(PARAM_Glare_Intensity, CloudW_Glare_Intensity, "Cloudy - Glare Intensity", -1.0, 1.0, 0.02) //glare intensity
UI_FLOAT_MULTI(PARAM_Glare_Intensity, RainW_Glare_Intensity, "Rain - Glare Intensity", -1.0, 1.0, 0.02) //glare intensity
UI_FLOAT_MULTI(PARAM_Glare_Intensity, FogW_Glare_Intensity, "Fog - Glare Intensity", -1.0, 1.0, 0.02) //glare intensity
UI_FLOAT_MULTI(PARAM_Glare_Intensity, SnowW_Glare_Intensity, "Snow - Glare Intensity", -1.0, 1.0, 0.02) //glare intensity
UI_FLOAT_MULTI(PARAM_Glare_Intensity, SnowStormW_Glare_Intensity, "Snow Storm - Glare Intensity", -1.0, 1.0, 0.01) //glare intensity

UI_FLOAT_MULTI(PARAM_Glare_Scale, Glare_Scale, "Glare Scale", 0.0, 2.00, 0.9)             //glare scale
UI_FLOAT_MULTI(PARAM_Glare_Scale, CLoudW_Glare_Scale, "Cloudy - Glare Scale", 0.0, 2.00, 0.9) 
UI_FLOAT_MULTI(PARAM_Glare_Scale, RainW_Glare_Scale, "Rain - Glare Scale", 0.0, 2.00, 0.9)             //glare scale
UI_FLOAT_MULTI(PARAM_Glare_Scale, FogW_Glare_Scale, "Fog - Glare Scale", 0.0, 2.00, 0.9)             //glare scale
UI_FLOAT_MULTI(PARAM_Glare_Scale, SnowW_Glare_Scale, "Snow - Glare Scale", 0.0, 2.00, 0.9)             //glare scale
UI_FLOAT_MULTI(PARAM_Glare_Scale, SnowStormW_Glare_Scale, "Snow Storm - Glare Scale", 0.0, 2.00, 0.9)             //glare scale
UI_FLOAT3_MULTI(PARAM_Glare_Tint, Glare_Tint,"Glare Tint",1, 0.557, 0.165)                 //color tint
UI_FLOAT3_MULTI(PARAM_Glare_Tint, CloudW_Glare_Tint,"Cloudy - Glare Tint",1, 0.557, 0.165) 
UI_FLOAT3_MULTI(PARAM_Glare_Tint, RainW_Glare_Tint,"Rain - Glare Tint",1, 0.557, 0.165)                 //color tint
UI_FLOAT3_MULTI(PARAM_Glare_Tint, FogW_Glare_Tint,"Fog - Glare Tint",1, 0.557, 0.165)                 //color tint
UI_FLOAT3_MULTI(PARAM_Glare_Tint, SnowW_Glare_Tint,"Snow - Glare Tint",1, 0.557, 0.165)                 //color tint
UI_FLOAT3_MULTI(PARAM_Glare_Tint, SnowStormW_Glare_Tint,"Snow Storm - Glare Tint",1, 0.557, 0.165)                 //color tint
UI_WHITESPACE(1)

#define UI_CATEGORY Dynamics
UI_SEPARATOR_CUSTOM("Dynamics")
UI_FLOAT_MULTI(PARAM_Moire_Vib_Frequency, Moire_Vib_Frequency, "Moire Vib Frequency(Hz)", 0.0, 5.0, 0.1) //moire vibration frequency
UI_FLOAT_MULTI(PARAM_Moire_Vib_Scale, Moire_Vib_Scale, "Moire Vib Scale", 0.0, 5.0, 1.0)                 //moire vibration scale
UI_FLOAT_MULTI(PARAM_Moire_Offset, Moire_Offset, "Moire Offset", 0.0, 2.0, 0.01)                         //moire offset (screen scale)
UI_FLOAT_MULTI(PARAM_Dynamic_Rotate_Mod, Dynamic_Rotate_Mod, "Rotation Modifier", 0.0, 2.0, 0.25)        //rotate glare according to sun position
UI_WHITESPACE(2)

#define UI_CATEGORY Blinking
UI_SEPARATOR_CUSTOM("Blinking")
UI_FLOAT_FINE_MULTI(PARAM_Blink_Axis, Blink_Axis, "Blink Axis(\xB0)", 0.0, 90.0, 0.0, 1)                    //Rotate blink axis
UI_FLOAT_MULTI(PARAM_Blink_Frequency, Blink_Frequency, "Blink Frequency(Hz)", 0.0, 5.0, 0.1)                //Times per second
UI_FLOAT_MULTI(PARAM_Blink_Timemod , Blink_Timemod , "Blink Speed", 0.0, 1.0, 0.07)                         //blinking speed
UI_FLOAT_FINE_MULTI(PARAM_Blink_AngleMax, Blink_AngleMax, "Blink Starting Angle(\xB0)", 0.0, 90.0, 90.0, 1) //diffraction pattern maximum angle
UI_FLOAT_FINE_MULTI(PARAM_Blink_AngleMin, Blink_AngleMin, "Blink Starting Angle(\xB0)", 0.0, 90.0, 30.0, 1) //diffraction pattern minimum angle
UI_FLOAT_MULTI(PARAM_Blink_Angle_Width , Blink_Angle_Width , "Blink Angle Width", 0.0, 1.0, 0.5)            //diffraction pattern angle width
UI_FLOAT_MULTI(PARAM_Blink_Intensity , Blink_Intensity , "Blink Intensity", 0.0, 1.0, 0.35)                 //diffraction pattern intensity
UI_WHITESPACE(3)

#define UI_CATEGORY Spikes
UI_SEPARATOR_CUSTOM("Spikes")
UI_FLOAT_MULTI(PARAM_Spike_Intensity , Spike_Intensity , "Spike Intensity", 0.0, 5.0, 3.5)     //Spike Intensity
UI_FLOAT_MULTI(PARAM_Spike_Frequency , Spike_Frequency , "Spike Frequency", 0.0, 5.0, 1.0)     //Spike Frequency
UI_FLOAT_MULTI(PARAM_Spike_Speed , Spike_Speed , "Spike Speed", 0.0, 5.0, 1.0)                 //Spike Speed
UI_FLOAT_MULTI(PARAM_Spike_Width , Spike_Width , "Spike Width", 0.0, 5.0, 1.0)                 //Spike Width
UI_WHITESPACE(4)

//////////////////////////////////////////////////////////////////////////
//  external parameters, do not modify                                  //
//////////////////////////////////////////////////////////////////////////

//textures
Texture2D	texColor            //enbsunsprite.bmp/png, .rgb == glare, .a == unused
<
	string UIName = "Sprite texture";
	string ResourceName = "enbsunsprite.bmp";
>;

Texture2D TextureMask;              //hdr color of sun masked by clouds or objects

//////////////////////////////////////////////////////////////////////////
//  Structures                                                          //
//////////////////////////////////////////////////////////////////////////


//////////////////////////////////////////////////////////////////////////
// Functions                                                            //
//////////////////////////////////////////////////////////////////////////

//convert Cartesian into Polar, theta in radians
float2  Polar(float2 coord)
{
    float   r   = length(coord);
    return  float2( r, ( r == 0)? 0 : atan2(coord.y, coord.x));//(r, theta), theta = [-pi, pi]
}

//////////////////////////////////////////////////////////////////////////
//  Shaders                                                             //
//////////////////////////////////////////////////////////////////////////

//VSparameter == moire vector.xy
VS_OUTPUT_POST  VS_Draw( VS_INPUT_POST IN, uniform float2 VSparameter)
{
    float Scale = 0.35;

    if(Weather.x < (CLOUDY_START)) 
    {
        Scale = Glare_Scale; //Rain value
    }
    else if(Weather.x > (CLOUDY_START - 0.1) && Weather.x < (CLOUDY_END + 0.1)) 
    {
        Scale = CLoudW_Glare_Scale; //Rain value
    }
    else if(Weather.x > (RAIN_1_START - 0.1) && Weather.x < (RAIN_3_ENDS + 0.1)) 
    {
        Scale = RainW_Glare_Scale; //Rain value
    }
    else if(Weather.x > (SNOW_1_START - 0.1) && Weather.x < (SNOW_2_ENDS + 0.1)) 
    {
        Scale = SnowW_Glare_Scale; //Snow value
    }
    else if(Weather.x > (SNOW_3_START - 0.1) && Weather.x < (SNOW_3_ENDS + 0.1))
    {
        Scale = SnowStormW_Glare_Scale; //Storm value
    }
    else if(Weather.x > (FOGGY_START - 0.1) && Weather.x < (SR_FOGGY_END + 0.1)) 
    {
        Scale = FogW_Glare_Scale; // fog Value
    }

    VS_OUTPUT_POST OUT;
    float4  pos = float4(IN.pos.xy * Scale, IN.pos.z, 1.0);
//moire starts
    pos.xy += VSparameter * Moire_Offset * (1 + Moire_Vib_Scale * sin(Timer.x * 16777.216 * 6.28 * Moire_Vib_Frequency));
//moire ends
    pos.y  *= ScreenSize.z;//screen ratio fix, output squre
    pos.xy += LightParameters.xy;
    OUT.pos       = pos;
    OUT.txcoord0.xy = IN.txcoord.xy;
    return OUT;
}

//Sun glare shader
float4  PS_Glare( VS_OUTPUT_POST IN, float4 pos : SV_Position0) : SV_Target
{
    float2 coord   = IN.txcoord0.xy;

    float Intensity = 0.1; //Base value
    float3 Gtint = 0.1;

    if(Weather.x < (CLOUDY_START)) 
    {
        Intensity = Glare_Intensity; //Rain value
        Gtint = Glare_Tint; //Rain value      
    }
    else if(Weather.x > (CLOUDY_START - 0.1) && Weather.x < (CLOUDY_END + 0.1)) 
    {
        Intensity = CloudW_Glare_Intensity; //Rain value
        Gtint = CloudW_Glare_Tint; //Rain value
    }
    else if(Weather.x > (RAIN_1_START - 0.1) && Weather.x < (RAIN_3_ENDS + 0.1)) 
    {
        Intensity = RainW_Glare_Intensity; //Rain value
        Gtint = RainW_Glare_Tint; //Rain value
    }
    else if(Weather.x > (SNOW_1_START - 0.1) && Weather.x < (SNOW_2_ENDS + 0.1)) 
    {
        Intensity = SnowW_Glare_Intensity; //Snow value
        Gtint = SnowW_Glare_Tint; //snow value
    }
    else if(Weather.x > (SNOW_3_START - 0.1) && Weather.x < (SNOW_3_ENDS + 0.1))
    {
        Intensity = SnowStormW_Glare_Intensity; //Storm value
        Gtint = SnowStormW_Glare_Tint; //Storm value
    }
    else if(Weather.x > (FOGGY_START - 0.1) && Weather.x < (SR_FOGGY_END + 0.1)) 
    {
        Intensity = FogW_Glare_Intensity; // fog Value
        Gtint = FogW_Glare_Tint; // fog Value
    }

    float  sunmask = pow(TextureMask.Sample(LinearSampler, 0.5).x, 3.0) * Intensity;


/*
    float  sunmask = pow(TextureMask.Sample(LinearSampler, 0.5).x, 3.0) * Glare_Intensity;
        
    if((Weather.x > (SNOW_3_START - 0.1) && Weather.x < (SNOW_3_ENDS + 0.1))||(Weather.x > (ASH_START - 0.1) && Weather.x < (ASH_END + 0.1)))
    float  sunmask = pow(TextureMask.Sample(LinearSampler, 0.5).x, 3.0) * StormW_Glare_Intensity;
    
    if(Weather.x > (FOGGY_START - 0.1) && Weather.x < (SR_FOGGY_END + 0.1))
	float  sunmask = pow(TextureMask.Sample(LinearSampler, 0.5).x, 3.0) * FogW_Glare_Intensity;
*/

    

    clip(  sunmask - 0.002);//skip current pixel if sunmask < 0.002
    float4 res     = texColor.Sample(LinearSampler, coord);
//dynamic starts
    float2 rotate;
    sincos(length(LightParameters.xy) * Dynamic_Rotate_Mod, rotate.y, rotate.x);
    coord -= 0.5;
    res   += texColor.Sample(LinearSampler, float2(dot(coord, rotate * float2(1, -1)), dot(coord, rotate.yx)) + 0.5);
//dynamic ends
    res.rgb *= sunmask * LightParameters.w; //weight
    res.rgb *= Gtint;//tint
//res=float4(1,1,1,1);/////////////////////////////////////////////////////////////
    return res;
}

float4  PS_Blink( VS_OUTPUT_POST IN, float4 pos : SV_Position0) : SV_Target
{
    float2 coord   = IN.txcoord0.xy;

    float Intensity = 0.1; //Base value
    float3 Gtint = 0.1;

    if(Weather.x < (CLOUDY_START)) 
    {
        Intensity = Glare_Intensity; //Rain value
        Gtint = Glare_Tint; //Rain value      
    }
    else if(Weather.x > (CLOUDY_START - 0.1) && Weather.x < (CLOUDY_END + 0.1)) 
    {
        Intensity = CloudW_Glare_Intensity; //Rain value
        Gtint = CloudW_Glare_Tint; //Rain value
    }
    else if(Weather.x > (RAIN_1_START - 0.1) && Weather.x < (RAIN_3_ENDS + 0.1)) 
    {
        Intensity = RainW_Glare_Intensity; //Rain value
        Gtint = RainW_Glare_Tint; //Rain value
    }
    else if(Weather.x > (SNOW_1_START - 0.1) && Weather.x < (SNOW_2_ENDS + 0.1)) 
    {
        Intensity = SnowW_Glare_Intensity; //Snow value
        Gtint = SnowW_Glare_Tint; //snow value
    }
    else if(Weather.x > (SNOW_3_START - 0.1) && Weather.x < (SNOW_3_ENDS + 0.1))
    {
        Intensity = SnowStormW_Glare_Intensity; //Storm value
        Gtint = SnowStormW_Glare_Tint; //Storm value
    }
    else if(Weather.x > (FOGGY_START - 0.1) && Weather.x < (SR_FOGGY_END + 0.1)) 
    {
        Intensity = FogW_Glare_Intensity; // fog Value
        Gtint = FogW_Glare_Tint; // fog Value
    }


    float  sunmask = pow(TextureMask.Sample(PointSampler, 0.5).x, 3.0) * Intensity;
    clip(  sunmask - 0.002);//skip current pixel if sunmask < 0.002
    float4 res     = texColor.Sample(LinearSampler, coord);
    float2 weight  = 0;
    coord = Polar(coord-0.5);
    coord.y += 3.1415926;

//spikes start
    float4 spike[6]=  //rotate frequency, contrast(widh), display frequency, display contrast
    {
        float4(0.025, 25, 0.23, 2),
        float4(0.033, 22, 0.31, 1.5),
        float4(0.041, 18, 0.27, 1.6),
        float4(-0.033, 28, 0.37, 1.4),
        float4(-0.023, 28, 0.47, 1.8),
        float4(-0.037, 30, 0.29, 1.2)
    };
    for(int i=0; i<6; i++)
    {
        float delta = abs(frac(spike[i].x * 16777.216 * Timer.x * Spike_Speed - coord.y / 6.28) - 0.5) * 2;//[0, 1]
        delta       = pow(delta, spike[i].y * Spike_Width) * saturate(1 - coord.x * 3);
        delta      *= cos(saturate((sin(Timer.x * 16777.216 * 6.28 * spike[i].z * Spike_Frequency) + 1) * spike[i].w) * 3.1415926) + 1;
        weight.x   += delta;
    }
//spike ends

//blinking start
    coord.y += Blink_Axis * 0.01745;
    float  timemod = saturate((sin(Timer.x * 16777.216 * 6.28 * Blink_Frequency) + 1) * Blink_Timemod);
    float2 angle   = lerp(Blink_AngleMin, Blink_AngleMax, timemod) * 0.0111;
    angle.y *= 0.333;
    angle   -= 1 - abs(frac(coord.y / 3.1415926) * 2 - 1);
    angle    = 1 - smoothstep(0, Blink_Angle_Width / 10, abs(angle));
    weight.y = (angle.x + angle.y) * (cos(timemod * 3.1415926) + 1);//weight
//blinking ends

    res.rgb *= dot(weight, float2(Spike_Intensity, Blink_Intensity)) * smoothstep(0.05, 0.2, coord.x);
    res.rgb *= Gtint * sunmask * LightParameters.w; //weight, tint
    return res;
}

//////////////////////////////////////////////////////////////////////////
//  passes                                                              //
//////////////////////////////////////////////////////////////////////////
technique11 Draw <string UIName="Draw";>
{
    pass P0//Glare
    {

		SetVertexShader(CompileShader(vs_4_0, VS_Draw(float2(1, 0))));
		SetPixelShader(CompileShader(ps_4_0, PS_Glare()));
/*
        AlphaBlendEnable=TRUE;
        SrcBlend=ONE;
        DestBlend=ONE;

        DitherEnable=FALSE;
        ZEnable=FALSE;
        CullMode=NONE;
        ALPHATESTENABLE=FALSE;
        SEPARATEALPHABLENDENABLE=FALSE;
        StencilEnable=FALSE;
        FogEnable=FALSE;
        SRGBWRITEENABLE=FALSE;*/
    }

    pass P1//Glare
    {

		SetVertexShader(CompileShader(vs_4_0, VS_Draw(float2(-1, 0))));
		SetPixelShader(CompileShader(ps_4_0, PS_Glare()));
/*
        AlphaBlendEnable=TRUE;
        SrcBlend=ONE;
        DestBlend=ONE;

        DitherEnable=FALSE;
        ZEnable=FALSE;
        CullMode=NONE;
        ALPHATESTENABLE=FALSE;
        SEPARATEALPHABLENDENABLE=FALSE;
        StencilEnable=FALSE;
        FogEnable=FALSE;
        SRGBWRITEENABLE=FALSE;*/
    }
    pass P2//Glare
    {

		SetVertexShader(CompileShader(vs_4_0, VS_Draw(float2(0, -1))));
		SetPixelShader(CompileShader(ps_4_0, PS_Glare()));
/*
        AlphaBlendEnable=TRUE;
        SrcBlend=ONE;
        DestBlend=ONE;

        DitherEnable=FALSE;
        ZEnable=FALSE;
        CullMode=NONE;
        ALPHATESTENABLE=FALSE;
        SEPARATEALPHABLENDENABLE=FALSE;
        StencilEnable=FALSE;
        FogEnable=FALSE;
        SRGBWRITEENABLE=FALSE;*/
    }
    pass P3//Glare
    {

		SetVertexShader(CompileShader(vs_4_0, VS_Draw(float2(0, 1))));
		SetPixelShader(CompileShader(ps_4_0, PS_Glare()));
/*
        AlphaBlendEnable=TRUE;
        SrcBlend=ONE;
        DestBlend=ONE;

        DitherEnable=FALSE;
        ZEnable=FALSE;
        CullMode=NONE;
        ALPHATESTENABLE=FALSE;
        SEPARATEALPHABLENDENABLE=FALSE;
        StencilEnable=FALSE;
        FogEnable=FALSE;
        SRGBWRITEENABLE=FALSE;*/
    }
    pass P4//Blink
    {

		SetVertexShader(CompileShader(vs_4_0, VS_Draw(float2(0, 0))));
		SetPixelShader(CompileShader(ps_4_0, PS_Blink()));
/*
        AlphaBlendEnable=TRUE;
        SrcBlend=ONE;
        DestBlend=ONE;

        DitherEnable=FALSE;
        ZEnable=FALSE;
        CullMode=NONE;
        ALPHATESTENABLE=FALSE;
        SEPARATEALPHABLENDENABLE=FALSE;
        StencilEnable=FALSE;
        FogEnable=FALSE;
        SRGBWRITEENABLE=FALSE;*/
    }
    
    
}

