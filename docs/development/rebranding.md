# Nymphs Shader rebrand and licensing notes

Nymphs Shader is a fork of Community Shaders (CS). This page records what had to change
for licensing reasons, what changed by choice, what deliberately stays, and what is still
open. It is a working checklist, not legal advice.

## Sources checked

- `COPYING.txt` (GPL-3.0) and `EXCEPTIONS.md` (Modding Exception, GPL-3.0 Linking Exception).
- Upstream `README.md` License section and `TRADEMARKS.md` (the CS trademark policy).
- `package/SKSE/Plugins/CommunityShaders/Licenses/THIRD_PARTY.md`.
- License files and font metadata for every bundled font, image and binary under
  `package/` and `features/`.

## Required for licensing

| Item | Why | Status |
| --- | --- | --- |
| CS logo (`Icons/Community Shaders Logo/cs-logo.png`, its `Monochrome/` copy, `Themes/Light/cs-logo.png`) | Not GPL. Upstream README: personal use only, no licence to distribute. TRADEMARKS: remove the logo and brand artwork from redistributed builds. | Removed. Replaced by the Nymph logo in `Icons/Nymphs Shader Logo/nymphs-logo.png` (plus `Monochrome/` and `Themes/Light/nymphs-logo.png`). |
| Product name "Community Shaders" in the UI, messages and logs | GPL-3.0 §7(e) lets CS withhold trademark rights; their policy requires forks to ship under a different name and not imply endorsement. | Changed to "Nymphs Shader" (see below). |
| Links that present upstream as this build's support channel (Nexus, Discord, GitHub) | Implies affiliation or endorsement. | Home links point at Nymphs Nerds: Discord → discord.gg/ezJVqBJvVj, GitHub → cagetv.github.io/Nymph-Installer, Website → nymphnerds.com. Nexus still points at mods/86492 until a Nymphs Shader page exists. |
| README and TRADEMARKS.md | Upstream versions present the project as CS and point at the removed logo. | README header and licence subsections rewritten; TRADEMARKS.md replaced with a fork notice that defers to the CS policy. |
| Source availability (GPL-3.0 §6) | Every binary release must come with the Corresponding Source, or a written offer for it. | **Open.** The fork repository is private. Make it public, or ship the exact source with each release, before publishing on Nexus. |

## Licence-compliance gaps found (inherited from upstream)

| Item | Finding | Status |
| --- | --- | --- |
| Roboto Slab font | Apache-2.0 (from the font's name table); Apache requires the licence text to ship with it. No licence file was bundled. | Added `Fonts/RobotoSlab/LICENSE.txt` (standard Apache-2.0 text). |
| Crimson Pro font | OFL-1.1; the notice is only in the font's metadata, which OFL allows. | Compliant. Adding an `OFL.txt` would be tidier. |
| NVIDIA DLSS (`nvngx_dlss.dll`) | Its licence requires attributing DLSS use, with the NVIDIA marks, in the about box or credits. | **Open.** Add a DLSS credit to the Nexus page and in-menu credits. |
| Other bundled binaries (Streamline, FidelityFX, RenderDoc) | Each ships with its licence file. | Compliant. |
| Other fonts (IBM Plex, Inter, Jost, OpenDyslexic, Roboto, Rubik, Sovngarde, Sanguis) | OFL-1.1 with licence files present; Sovngarde and Sanguis have no reserved font name. | Compliant. |
| Action and category icons | Committed as in-house work by upstream contributors with no separate licence, so they fall under the repository licence. | Compliant (GPL). |
| `discord.png` | Discord's mark, used only to link to a Discord server. | Acceptable under Discord's brand guidelines; not verified against their current text. |
| Upstream README "AI use and attribution" section | Prose in the README, not a term in `COPYING.txt` or `EXCEPTIONS.md`. | No change needed. Upstream credit is kept anyway (README, TRADEMARKS.md, source headers). |

## Changed by choice

- `Plugin::DISPLAY_NAME` ("Nymphs Shader") and `Plugin::LOG_NAME` ("NymphsShader") come
  from `CMakeLists.txt`. The log file is now `NymphsShader.log`.
- "CS Editor" labels become "Nymphs Editor"; "CS Passes" becomes "Nymphs Passes"; "Restart CS"
  becomes "Restart the game".

## Kept on purpose

- **Plugin and file identity:** `project(CommunityShaders)` / `CommunityShaders.dll`,
  `Data/SKSE/Plugins/CommunityShaders/`, `Data/Interface/CommunityShaders/`,
  `CommunityShaders_ImGui.ini`, feature ids such as `GetName() == "CS Editor"`, page id
  `kCSEditor`, and format tags such as `CommunityShaders.SkinMaterial`. Renaming them would
  break existing settings, themes, presets and other mods' integrations. They are identifiers,
  not the product name.
- **Preset format:** the "CS" preset type and "CS Preset(s)" labels describe the pack format
  shared with CS. "Made for Community Shaders X" compatibility text describes what a pack was
  built for.
- **Attribution:** theme `"Author": "Community Shaders Team"`, HLSL author headers, version
  history such as "the default in Community Shaders < 0.7.0", THIRD_PARTY.md, and the
  Modding and Linking Exceptions.
- **Code comments** that mention CS: not user-visible.
- **Upstream documentation credits and attribution** stay in the README and source headers.
  The Home strip replaces the upstream wiki chip with the Nymphs Nerds website link.

## Still to do

1. CI and release: `.github/workflows` and `.github/configs` still name CS, its Nexus id and
   its Discord webhooks; gate or repoint them before any automated release.
2. Logo art: the Nymph logo is in place in `Icons/Nymphs Shader Logo/` and
   `Themes/Light/`.
3. GPL source availability and the DLSS credit (see above).

Done: the menu title, header, Home intro, log name and messages, overlay, status bar and
devbench tool descriptions. The overlay now finds the main window by its `###CommunityShaders`
id instead of its translated title. Translated values were carried over only for keys whose
English text changed, including localized "CS Editor" forms.
