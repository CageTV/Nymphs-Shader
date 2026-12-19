=======================
NMN_DeformableTerrain
=======================


1.Settings and profiles
2.Adding support for your mod
3.Make a preset as a mod


Skyrim material system sets which material the ground is (snow, dirt, stone) but not how deeply a boot should sink into it. Surfaces.ini is where that's decided, per landscape texture, so a retexture mod can tune how its own ground takes a footprint without anyone editing a shared file.

1.
========
Main ini
-----------------------------------------------------------------------------------
SKSE/Plugins/NMN_DeformableTerrain.ini

Here you can tweak base settings that will have major impact how mod works in game
-----------------------------------------------------------------------------------
Surface.ini

SKSE/Plugins/NMN_DeformableTerrain/
- 01A1NMN_base/Surfaces.ini..........shipped defaults
- Northern Roads/Surfaces.ini........one folder per mod
- Your Mod Name/Surfaces.ini
- Patches/
    |- YourModName/Surfaces.ini
	
Patches are always loaded last, so all textures and settings in this ini will win over all other
surfaces.ini's, also usefull for making presets
	
One folder per mod, each containing a Surfaces.ini. Folders load alphabetically, then everything under Patches/ loads after them. Later always wins, so a patch can correct anything a mod shipped.

Surface.ini is applied after the main INI, so my base shipped values get overriden by your settings in Your Mod Name/Surfaces.ini. 

That's deliberate - Landscape tex author who tunes these settings against their own textures knows better how their tex should behave.

I can only provide base settings that work in general, for example some landscape mods have dirt02 as dry and cracked land and other as mud, so no setting i can set will look right for both.
For quick change just modify Depth and/or Rim.

Two kinds of block settings

[StampDefaults] sets ten global values and replaces what's in the main INI:


===================================================================
 This settings HEAVILY change how SNOW trail/trench/floor look like
===================================================================
SnowStampReposeRate = 0.10 ;quick snow collapse effect
SnowStampRimSpan    = 1.5  ;how far bumpy snow spreads
SnowStampRimNoise   = 1.5  ;how much bumpy snow
SnowStampRimLean    = 0.00  ;how lean/sharp rim 
SnowStampChurn      = 1.3 ;snow floor bumpy

===================================================================
 This settings HEAVILY change how ALL OTHER surfaces
 trail/trench/floor look like
===================================================================

StampReposeRate     = 0.01 ;quick collapse of footprint
StampRimSpan        = 0.7  ;how wide noise spread around footprint
StampRimNoise       = 1.0  ;how much noise in footprint
StampRimLean        = 0.1  ;how lean/sharp rim
StampChurn          = 0.0 ;floor messed up 

==========================================================================
This settings group land textures together that use same look of footprint
They define the final look of footprint
==========================================================================

[Snow] --- you can name profile whatever you want, and have as many

Textures  = tex that will share the same look, here you can put one tex, or many 

Type= Snow  by adding this flag any texture in this profile will be raised like snow, 
for example add it to ASH profile and it will make solstheim into place with knee deep Ash

Depth     = how deep in terrain      
Radius    = how wide 
Shoulder  = how sharp edges are
Decay     = how fast it disappears
Rim       = how tall edges are
clearance = how much above ground feet can be and still leave footprint

setting clearance too low can reject footprints on slopes, 
depends on your walk animations, how much you character lifts feet from ground while walking will deterimine the look, continuous trail or each foot


To disable a texture entirely, give it Depth = 0 and Radius = 0.

Examples:

[StampedSnow]
Textures  = NameOfTexture.dds
Depth     = 2.0
Radius    = 2.0

this is enough for textures that are in base game.
all other settings will be pulled from base settings in main.ini

for all other textures that comes in dlc and mods, you need to use full block,
or add one of preset types

Type=dirt
Type=Snow ----adding this will make any texture raise and behave like its snow
Type=Mud
Type=Ash     
Type=Sand    
Type=Dirt   
Type=Grass   
Type=Gravel  
Type=Stone ----adding this is the same as blacklisting it

or full block

[Ash]
Textures  =volcanic_ash_01.dds
Depth     = 0.40        
Radius    = 1.5
Shoulder  = 0.0        
Decay     = 1.0
Rim       = 3.0
clearance = 1.0

2.
Adding support for your mod
------------------------------

Make a folder named after your mod and place a Surfaces.ini in it, 
listing only your own textures with settings you want.

Full path is 
SKSE/Plugins/NMN_DeformableTerrain/Your Mod Name/Surfaces.ini

Don't edit 01A1NMN_base — it's overwritten on update, and your changes would fight anyone else's.

3.
Writing a patch/preset
----------------------
you have an option to ship a preset, you have made increadible looking snow trail or tuned any other surface using settings in surface.ini and want to share it. 

Same thing as 2. but under 

SKSE/Plugins/NMN_DeformableTerrain/Patches/YourPatcheName/Surfaces.ini

Patches load last, so this is how you can apply a preset values without touching anyones files.
