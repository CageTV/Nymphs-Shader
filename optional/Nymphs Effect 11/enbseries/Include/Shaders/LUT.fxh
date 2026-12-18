//#define LUT_DNIMODE 0 // Set to 0 to disable DNI separation


Texture2D LUTtex1_ExtDay          <string ResourceName="Textures/RevoLUTion/12_Boreal.bmp"; >;
Texture2D LUTtex2_ExtDay          <string ResourceName="Textures/RevoLUTion/13_Marble.bmp"; >;
Texture2D LUTtex3_ExtDay          <string ResourceName="Textures/RevoLUTion/19_Limestone.bmp"; >;
Texture2D LUTtex4_ExtDay          <string ResourceName="Textures/RevoLUTion/21_Coldbrew.bmp"; >;
Texture2D LUTtex5_ExtDay          <string ResourceName="Textures/RevoLUTion/23_Megaloceros.bmp"; >;
Texture2D LUTtex6_ExtDay          <string ResourceName="Textures/RevoLUTion/27_Peachy_Keen.bmp"; >;
Texture2D LUTtex7_ExtDay          <string ResourceName="Textures/RevoLUTion/28_Cleanbean.bmp"; >;
Texture2D LUTtex8_ExtDay          <string ResourceName="Textures/RevoLUTion/24_Guillemot.bmp"; >;

/*
#if LUT_DNIMODE == 1

Texture2D LUTtex1_ExtNight          <string ResourceName="Textures/Ljoss_default.bmp"; >;
Texture2D LUTtex2_ExtNight          <string ResourceName="Textures/RevoLUTion/01_Tlilxochitl.bmp"; >;
Texture2D LUTtex3_ExtNight          <string ResourceName="Textures/RevoLUTion/02_Parchment.bmp"; >;
Texture2D LUTtex4_ExtNight          <string ResourceName="Textures/RevoLUTion/03_Mudpuppy.bmp"; >;
Texture2D LUTtex5_ExtNight          <string ResourceName="Textures/RevoLUTion/04_Cicada.bmp"; >;
Texture2D LUTtex6_ExtNight          <string ResourceName="Textures/RevoLUTion/05_Steppe.bmp"; >;
Texture2D LUTtex7_ExtNight          <string ResourceName="Textures/RevoLUTion/06_Taiga.bmp"; >;
Texture2D LUTtex8_ExtNight          <string ResourceName="Textures/RevoLUTion/07_Cecropia.bmp"; >;
Texture2D LUTtex9_ExtNight          <string ResourceName="Textures/RevoLUTion/08_Habrok.bmp"; >;
Texture2D LUTtex10_ExtNight          <string ResourceName="Textures/RevoLUTion/09_Polypore.bmp"; >;
Texture2D LUTtex11_ExtNight          <string ResourceName="Textures/RevoLUTion/10_November.bmp"; >;
Texture2D LUTtex12_ExtNight          <string ResourceName="Textures/RevoLUTion/11_Chordate.bmp"; >;
Texture2D LUTtex13_ExtNight          <string ResourceName="Textures/RevoLUTion/12_Boreal.bmp"; >;
Texture2D LUTtex14_ExtNight          <string ResourceName="Textures/RevoLUTion/13_Marble.bmp"; >;
Texture2D LUTtex15_ExtNight          <string ResourceName="Textures/RevoLUTion/14_Vamp.bmp"; >;
Texture2D LUTtex16_ExtNight          <string ResourceName="Textures/RevoLUTion/15_Deckard.bmp"; >;
Texture2D LUTtex17_ExtNight          <string ResourceName="Textures/RevoLUTion/16_Samhain.bmp"; >;
Texture2D LUTtex18_ExtNight          <string ResourceName="Textures/RevoLUTion/17_Celeste.bmp"; >;
Texture2D LUTtex19_ExtNight          <string ResourceName="Textures/RevoLUTion/18_Zebra.bmp"; >;
Texture2D LUTtex20_ExtNight          <string ResourceName="Textures/RevoLUTion/19_Limestone.bmp"; >;
Texture2D LUTtex21_ExtNight          <string ResourceName="Textures/RevoLUTion/20_Homestead.bmp"; >;
Texture2D LUTtex22_ExtNight          <string ResourceName="Textures/RevoLUTion/21_Coldbrew.bmp"; >;
Texture2D LUTtex23_ExtNight          <string ResourceName="Textures/RevoLUTion/22_Sassafras.bmp"; >;
Texture2D LUTtex24_ExtNight          <string ResourceName="Textures/RevoLUTion/23_Megaloceros.bmp"; >;
Texture2D LUTtex25_ExtNight          <string ResourceName="Textures/RevoLUTion/24_Guillemot.bmp"; >;
Texture2D LUTtex26_ExtNight          <string ResourceName="Textures/RevoLUTion/25_Petrichor.bmp"; >;
Texture2D LUTtex27_ExtNight          <string ResourceName="Textures/RevoLUTion/26_Grandad.bmp"; >;
Texture2D LUTtex28_ExtNight          <string ResourceName="Textures/RevoLUTion/27_Peachy_Keen.bmp"; >;
Texture2D LUTtex29_ExtNight          <string ResourceName="Textures/RevoLUTion/28_Cleanbean.bmp"; >;
Texture2D LUTtex30_ExtNight          <string ResourceName="Textures/RevoLUTion/29_Mercury.bmp"; >;
Texture2D LUTtex31_ExtNight          <string ResourceName="Textures/LUT_OCE/Autumn.png"; >;
Texture2D LUTtex32_ExtNight          <string ResourceName="Textures/LUT_OCE/Spring.png"; >; 
Texture2D LUTtex33_ExtNight          <string ResourceName="Textures/LUT_OCE/Standard.png"; >;
Texture2D LUTtex34_ExtNight          <string ResourceName="Textures/LUT_OCE/Summer.png"; >; 
Texture2D LUTtex35_ExtNight          <string ResourceName="Textures/LUT_OCE/Winter.png"; >; 



Texture2D LUTtex1_Int          <string ResourceName="Textures/Ljoss_default.bmp"; >;
Texture2D LUTtex2_Int          <string ResourceName="Textures/RevoLUTion/01_Tlilxochitl.bmp"; >;
Texture2D LUTtex3_Int          <string ResourceName="Textures/RevoLUTion/02_Parchment.bmp"; >;
Texture2D LUTtex4_Int          <string ResourceName="Textures/RevoLUTion/03_Mudpuppy.bmp"; >;
Texture2D LUTtex5_Int          <string ResourceName="Textures/RevoLUTion/04_Cicada.bmp"; >;
Texture2D LUTtex6_Int          <string ResourceName="Textures/RevoLUTion/05_Steppe.bmp"; >;
Texture2D LUTtex7_Int          <string ResourceName="Textures/RevoLUTion/06_Taiga.bmp"; >;
Texture2D LUTtex8_Int          <string ResourceName="Textures/RevoLUTion/07_Cecropia.bmp"; >;
Texture2D LUTtex9_Int          <string ResourceName="Textures/RevoLUTion/08_Habrok.bmp"; >;
Texture2D LUTtex10_Int          <string ResourceName="Textures/RevoLUTion/09_Polypore.bmp"; >;
Texture2D LUTtex11_Int          <string ResourceName="Textures/RevoLUTion/10_November.bmp"; >;
Texture2D LUTtex12_Int          <string ResourceName="Textures/RevoLUTion/11_Chordate.bmp"; >;
Texture2D LUTtex13_Int          <string ResourceName="Textures/RevoLUTion/12_Boreal.bmp"; >;
Texture2D LUTtex14_Int          <string ResourceName="Textures/RevoLUTion/13_Marble.bmp"; >;
Texture2D LUTtex15_Int          <string ResourceName="Textures/RevoLUTion/14_Vamp.bmp"; >;
Texture2D LUTtex16_Int          <string ResourceName="Textures/RevoLUTion/15_Deckard.bmp"; >;
Texture2D LUTtex17_Int          <string ResourceName="Textures/RevoLUTion/16_Samhain.bmp"; >;
Texture2D LUTtex18_Int          <string ResourceName="Textures/RevoLUTion/17_Celeste.bmp"; >;
Texture2D LUTtex19_Int          <string ResourceName="Textures/RevoLUTion/18_Zebra.bmp"; >;
Texture2D LUTtex20_Int          <string ResourceName="Textures/RevoLUTion/19_Limestone.bmp"; >;
Texture2D LUTtex21_Int          <string ResourceName="Textures/RevoLUTion/20_Homestead.bmp"; >;
Texture2D LUTtex22_Int          <string ResourceName="Textures/RevoLUTion/21_Coldbrew.bmp"; >;
Texture2D LUTtex23_Int          <string ResourceName="Textures/RevoLUTion/22_Sassafras.bmp"; >;
Texture2D LUTtex24_Int          <string ResourceName="Textures/RevoLUTion/23_Megaloceros.bmp"; >;
Texture2D LUTtex25_Int          <string ResourceName="Textures/RevoLUTion/24_Guillemot.bmp"; >;
Texture2D LUTtex26_Int          <string ResourceName="Textures/RevoLUTion/25_Petrichor.bmp"; >;
Texture2D LUTtex27_Int          <string ResourceName="Textures/RevoLUTion/26_Grandad.bmp"; >;
Texture2D LUTtex28_Int          <string ResourceName="Textures/RevoLUTion/27_Peachy_Keen.bmp"; >;
Texture2D LUTtex29_Int          <string ResourceName="Textures/RevoLUTion/28_Cleanbean.bmp"; >;
Texture2D LUTtex30_Int          <string ResourceName="Textures/RevoLUTion/29_Mercury.bmp"; >;
Texture2D LUTtex31_Int          <string ResourceName="Textures/LUT_OCE/Autumn.png"; >;
Texture2D LUTtex32_Int          <string ResourceName="Textures/LUT_OCE/Spring.png"; >; 
Texture2D LUTtex33_Int          <string ResourceName="Textures/LUT_OCE/Standard.png"; >;
Texture2D LUTtex34_Int          <string ResourceName="Textures/LUT_OCE/Summer.png"; >; 
Texture2D LUTtex35_Int          <string ResourceName="Textures/LUT_OCE/Winter.png"; >; 

#endif


Texture2D LUTtex_ExtNight	<string ResourceName="Textures/RevoLUTion/21_Coldbrew.bmp";		>; // for exterior night (Only used if LUT_DNIMODE 1)
//Texture2D LUTtex_ExtDay		<string ResourceName="Textures/RevoLUTion/09_Polypore.bmp";			>; // for exterior day
Texture2D LUTtex_Int		<string ResourceName="Textures/RevoLUTion/24_Guillemot.bmp";	>; // for interior (Only used if LUT_DNIMODE 1)
*/

float3 CLutFunc(float3 colorIN, Texture2D LUTtex)
{
	float2 CLut_pSize = {0.00390625, 0.0625};// 1 / float2(256, 16)
	float4 CLut_UV = 0.0;
	colorIN = saturate(colorIN) * 15.0;
	CLut_UV.w = floor(colorIN.b);
	CLut_UV.xy = (colorIN.rg + 0.5) * CLut_pSize;
	CLut_UV.x += CLut_UV.w * CLut_pSize.y;
	CLut_UV.z = CLut_UV.x + CLut_pSize.y;
	return lerp(LUTtex.SampleLevel(LinearSampler, CLut_UV.xy, 0).rgb, LUTtex.SampleLevel(LinearSampler, CLut_UV.zy, 0).rgb, colorIN.b - CLut_UV.w);
}

/* Add this to your PIXEL SHADER function
For maximum configuration set LUTParam to DNI

#if   LUT_DNIMODE == 1
	if (Lut_State) color.rgb = lerp(color.rgb, 
						lerp(lerp(CLutFunc(color.rgb, LUTtex_ExtNight),CLutFunc(color.rgb, LUTtex_ExtDay),
								ENightDayFactor),CLutFunc(color.rgb, LUTtex_Int), EInteriorFactor), Lut_Weight); 
#else

if (Lut_State) color.rgb = lerp(color.rgb, CLutFunc(color.rgb, LUTtex_ExtDay), Lut_Weight);
#endif
*/