<p align="center">
  <img src="package/Interface/CommunityShaders/Icons/Nymphs%20Shader%20Logo/nymphs-banner.png" alt="Nymphs Shader" width="100%">
</p>

<h1 align="center">Nymphs Shader 2.0.7 "Nerdy"</h1>

<p align="center">A Community Shader for Nymphs Savage World.</p>

<p align="center">
  <a href="https://github.com/CageTV/Nymphs-Shader/releases/latest"><b>Download</b></a> &nbsp;·&nbsp;
  <a href="https://nymphnerds.com"><b>Website</b></a> &nbsp;·&nbsp;
  <a href="https://discord.gg/ezJVqBJvVj"><b>Join our Discord</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/Babyjawz/nymphs-savage-world"><b>Nymphs Savage World</b></a>
</p>

Nymphs Shader is an SKSE graphics plugin for Skyrim SE/AE. It is a fork of
[Open Shaders](https://github.com/alandtse/open-shaders) 2.29.0, which is itself a fork of
[Community Shaders](https://github.com/community-shaders/skyrim-community-shaders).

**It is an independent project, not affiliated with or endorsed by the Community Shaders team,
the Open Shaders team or the authors of any distribution.** Please do not ask those teams for support
with it. If the Community Shaders team would like to incorporate any of it, please go ahead.

## What is different from Open Shaders

- Nymphs name, logo, green theme, banner and links.
- A **Nymphs Quality** page in the System menu.
- Body Deformation (under Characters), ported from [Better Body Deformation](https://github.com/asdasdduck/Better-Body-Deformation) by asdasdduck (GPL-3.0); turn that mod off.
- The **Nymphs Shader** preset, built on Babyjawz's settings for the Nymphs list.
- A **Terrain Physics** page in the shader menu. It edits the settings of the separate
  [Terrain Physics](https://github.com/CageTV/Terrain-Physics) plugin.
- From [Bottled Shaders](https://github.com/InTheBottle) by InTheBottle: rainbows, heat haze, camera effects,
  particle simulation and the underwater look.
- Vanilla depth of field stays on under water, so underwater fog still draws.
- Left out: the Open Shaders physical particle features and Snow Deformation (Terrain Physics covers snow).

## Included LUTs

[Sswaye's Look Up Tables](https://www.nexusmods.com/skyrimspecialedition/mods/181473), by Sswaye. Pick them under Post Processing, Color Grading and Tone Mapping, Finishing LUT.

## Install

Requires SKSE and Address Library. Install the release zip with your mod manager.

Use it **instead of** Community Shaders or Open Shaders, not alongside them: it keeps the
`CommunityShaders.dll` file name so existing settings and presets still work. It does not work with ENB.
Terrain Physics is optional and installed separately.

## Thank you

A big thank you to all the authors and contributors of Community Shaders, of Open Shaders, of
Bottled Shaders and of the distributions.

## Licence

GPL-3.0 with the exceptions in [EXCEPTIONS.md](EXCEPTIONS.md); see [COPYING.txt](COPYING.txt).
The Community Shaders name and logo belong to the Community Shaders team
([their trademark policy](TRADEMARKS.md)). This project does not use their logo.

The source here is a snapshot of Open Shaders commit `c85242498` plus the changes above. Full history and
authorship of the base are in the Open Shaders and Community Shaders repositories.
