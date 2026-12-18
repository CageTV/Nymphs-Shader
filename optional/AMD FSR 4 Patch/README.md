# Optional AMD FSR 4 patch files

The FOMOD installer offers **AMD FSR 4 Patch (AMD GPUs only)** and copies the files in this folder when that choice is ticked. The DLLs are not kept in git.

To fill this folder before building the AIO package:

1. Build the `amd-fsr4-patch` branch.
2. Copy `build/ALL/Release/CommunityShaders.dll` to `SKSE/Plugins/CommunityShaders.dll`.
3. Copy `features/Upscaling/Shaders/Upscaling/FidelityFX/amd_fidelityfx_framegeneration_dx12.dll` and `amd_fidelityfx_loader_dx12.dll` to `Shaders/Upscaling/FidelityFX/`.
4. Download `amd_fidelityfx_upscaler_dx12.dll` v4.1.2.4555 (FidelityFX SDK v2.4.0) to `Shaders/Upscaling/FidelityFX/`. See `FSR4-PORT-README.md` on the `amd-fsr4-patch` branch for the link and SHA-256.
