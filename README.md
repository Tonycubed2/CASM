# SOT CASM - Cipscis' Automatic Save Manager for SSE on Steroids

Timed autosaves, event saves (weapon drawn, location change, sleep, fast travel, spells) and quicksave / quickload keys for Skyrim SE / AE, set up in the MCM.

Nexus Mods: https://www.nexusmods.com/skyrimspecialedition/mods/29877

Requires SKSE and SkyUI. Address Library is needed only for quickloading with "Use Real Autosaves" on (`CASM.dll`); without it that key loads the last numbered CASM save.

## In this repository
- `Data` - the mod: plugin, scripts with source, menu text, `CASM.dll`
- `src` - source of `CASM.dll`
- `dist` - release zips and changelogs. A push that adds one uploads it to Nexus (`.github/workflows/nexus-upload.yml`)

## Building CASM.dll
Visual Studio 2022, CMake, vcpkg, CommonLibSSE NG (https://github.com/alandtse/CommonLibSSE-NG, branch `ng`; set `CommonLibSSEPath_NG` or place it at `C:/dllmaker/CommonLibSSE-NG`).
```
cmake --preset vs2022-windows
cmake --build build --config Release
```

## License
CASM is by Mark Hanna (Cipscis), MIT License (`licenses/CASM-MIT.txt`); first SSE port by Eliijahz. `CASM.dll` is GPL-3.0-or-later (`LICENSE.txt`, `NOTICE.txt`) and is built with CommonLibSSE NG, GPL-3.0-or-later with the Modding Exception and GPL-3.0 Linking Exception (`licenses/CommonLibSSE-NG-EXCEPTIONS.md`).
