# OpenAL — official binary distribution

Unlike the other libraries in `msvc/thirdparty`, OpenAL is not built from source.
These files come from the official prebuilt Windows binary release of OpenAL Soft,
used through its import library and runtime DLLs. All files are unmodified except
for the `libs/Win64` → `lib/x64` folder rename noted below.

* Version:   1.25.2
* Source:    https://github.com/kcat/openal-soft/releases/tag/1.25.2
  (asset `openal-soft-1.25.2-bin.zip`, SHA-256
  `67a0c4b800bd860c93c04f38caf8cbe4875f9c84700ac430efc451f70e265434`)
* License:   LGPL-2.0 (`COPYING`); the bundled PFFFT library is under
  `LICENSE-pffft`. Both apply to the distributed DLLs.

## Layout

| Path | Origin in the release zip | Notes |
|------|---------------------------|-------|
| `include/AL/` | `include/AL/` | unchanged |
| `lib/Win32/OpenAL32.lib` | `libs/Win32/OpenAL32.lib` | unchanged (import library, binds to `OpenAL32.dll`) |
| `lib/x64/OpenAL32.lib` | `libs/Win64/OpenAL32.lib` | folder renamed `Win64` → `x64` to match the MSBuild `$(Platform)` value |
| `redist/Win32/OpenAL32.dll` | `router/Win32/OpenAL32.dll` | the router |
| `redist/Win32/soft_oal.dll` | `bin/Win32/soft_oal.dll` | the OpenAL Soft runtime |
| `redist/x64/OpenAL32.dll` | `router/Win64/OpenAL32.dll` | the router |
| `redist/x64/soft_oal.dll` | `bin/Win64/soft_oal.dll` | the OpenAL Soft runtime |

## Deployment

vavoom links `OpenAL32.lib` and talks to `OpenAL32.dll` — the router. The build
copies both `redist\$(Platform)\*.dll` next to `vavoom.exe`; the router searches
its own directory for drivers matching `*oal.dll`, so it finds the app-local
`soft_oal.dll`. It also picks up any system-installed OpenAL implementations
(search order: router's directory, working directory, exe directory, system
directory), so users can still select other devices if they have them.

## Updating

1. Download the `-bin.zip` of the new release from the URL above.
2. Replace `include/`, `lib/` and the four `redist/` DLLs, keeping the `x64`
   folder name.
3. Update the version and SHA-256 in this file and in `..\README.md`.
