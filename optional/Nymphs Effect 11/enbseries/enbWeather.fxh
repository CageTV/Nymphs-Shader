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
// Skyrim SE preset by Skysan4298: v0.372.4(o)
//++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++
//
// Skyrim Vanilla weather specific settings
//

bool 	ENABLE_FROST_FX 		<string UIName="Enable frost effects"; > = {true};
float   Frost_FeatherRadii      <string UIName="   Frost Feather Radii";   float UIMin=0; float UIMax=0.6; > = {0.15};
float   Frost_MinRadii          <string UIName="   Frost MinRadii";        float UIMin=0; float UIMax=0.6; > = {0.5};
float   Frost_Intensity_D       <string UIName="   Frost Intensity-D";     float UIMin=0; float UIMax=10;  > = {2.25};
float   Frost_Intensity_N       <string UIName="   Frost Intensity-N";     float UIMin=0; float UIMax=10;  > = {1.5};
float   Frost_Frequency         <string UIName="   Frost Frequency(Hz)";   float UIMin=0; float UIMax=2;   > = {0.08};

bool 	ENABLE_RAIN_FX 		    <string UIName="Enable rain effects"; > = {true};
float   Rain_SizeMin            <string UIName="   Rain SizeMin";          float UIMin=0; float UIMax=2;   > = {0.01};
float   Rain_SizeMax            <string UIName="   Rain SizeMax";          float UIMin=0; float UIMax=2;   > = {0.05};
float   Rain_SizeCurve          <string UIName="   Rain SizeCurve";        float UIMin=0; float UIMax=2;   > = {0.25};
float   Rain_Freqency           <string UIName="   Rain Freqency(Hz)";     float UIMin=0; float UIMax=10;  > = {0.8};
float   Rain_Intensity_D        <string UIName="   Rain Intensity-D";      float UIMin=0; float UIMax=100; > = {3.5};
float   Rain_Intensity_N        <string UIName="   Rain Intensity-N";      float UIMin=0; float UIMax=100; > = {2.75};

#if     (WEATHER_RAIN_TYPE == 0)
float   Droplet_Offset_Curve    <string UIName="   Droplet Offset Curve";  float UIMin=0; float UIMax=100; > = {1.5};
float   Droplet_Offset_Scale    <string UIName="   Droplet Offset Scale";  float UIMin=0; float UIMax=100; > = {0.5};
//WEATHER_DROPLET_GRID: 5 means it use 5x5 grid with total 25 textures
int 	WEATHER_DROPLET_GRID	<string UIName="   Droplet Grid Size";     float UIMin=1; float UIStep=1; > = {4};
float   Droplet_Ratio_Min       <string UIName="   Droplet Ratio Min";     float UIMin=0;   > = {0.9};
float   Droplet_Ratio_Max       <string UIName="   Droplet Ratio Max";     float UIMin=0;   > = {1.1};
float2  Droplet_Feather         = {0.25, 1};
#else
int     Dirt_ShutterLeaf        <string UIName="   Shutter Leaf";          float UIMin=5; float UIMax=8;   > = {7};
float   Dirt_ShutterShape       <string UIName="   Shutter Shape";         float UIMin=0; float UIMax=1;   > = {1};
int     Dirt_Angle              <string UIName="   Offset Angle(\xB0)";    float UIMin=0; float UIMax=36;  > = {0};
float   Dirt_Curve_D            <string UIName="   Dirt Curve-D";          float UIMin=0; float UIMax=100; > = {0.5};
float   Dirt_Curve_N            <string UIName="   Dirt Curve-N";          float UIMin=0; float UIMax=100; > = {0.9};
float   Dirt_DestWeight         = 0.2;
#endif

