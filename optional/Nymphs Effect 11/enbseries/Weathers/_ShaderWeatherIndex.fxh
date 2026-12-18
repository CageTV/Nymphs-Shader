//----------------------------------------------------------------------------------------------//
//								    SHADER WEATHER INDEX FILE									//
//----------------------------------------------------------------------------------------------//
//								==================================								//
//								//	based on Silent Horizons ENB //								//
//								//								//								//
//								//		 by LonelyKitsuune      //								//
//								==================================								//
//----------------------------------------------------------------------------------------------//
//Weather index ranges from weatherlist.ini - required for weather specific shader effects


//Cathedral
#define ENABLE_WEATHERFX_SHADERS
#define ENABLE_SUNRAY_WEATHERSEPARATION
//#define DISABLE_AURORA_WEATHERSEPARATION



//change weather id according to _weatherlist.ini [WEATHER###]
//Clear
#define CLEAR_START    1
#define CLEAR_A_START  2
#define CLEAR_END    10
//Cloudy
#define CLOUDY_START   11
#define CLOUDY_A_START 12
#define CLOUDY_END 20
//Rain
#define RAIN_1_START    21
#define RAIN_1_ENDS     21
//Rain (Second intensity level for lens)
#define RAIN_2_START    22
#define RAIN_2_ENDS     26
//Storm Rain (Third intensity level for lens)
#define RAIN_3_START    27
#define RAIN_3_ENDS     31
//for example:
//snow, 9 as lvl 1; 10 as lvl 2; 11 as lvl 3
#define SNOW_1_START    32
#define SNOW_1_ENDS     36
#define SNOW_2_START    37
#define SNOW_2_ENDS     37
//Storm Snow
#define SNOW_3_START    38
#define SNOW_3_ENDS     40
//Foggy
#define FOGGY_START    41
#define SR_FOGGY_END    50
//Ash
#define ASH_START      51
#define ASH_END 60

//----------------------------------------- WEATHER FX -----------------------------------------//

#define WFX_RAINY_WEATHERS_START 21
#define WFX_RAINSTORMS_START     26
#define WFX_RAINY_WEATHERS_END   30

#define WFX_SNOWY_WEATHERS_START 31
#define WFX_SNOWSTORM            35
#define WFX_SNOWY_WEATHERS_END   40