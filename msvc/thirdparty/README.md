# Third-party libraries for the MSVC build

The libraries vavoom needs on Windows are kept here as source. Each one is built as a
static library by its own project in `Vavoom.sln` (solution folder **thirdparty**).
The one exception is OpenAL, which is used from its official binary distribution
(import library + runtime DLL) — see `openal/README.md`.

| Project      | Directory      | Version  | Source |
|--------------|----------------|----------|--------|
| zlib         | `zlib`         | 1.4      | https://github.com/madler/zlib |
| libpng       | `libpng`       | 1.6.59   | https://github.com/pnggroup/libpng |
| jpeg         | `jpeg`         | 9f (IJG) | https://www.ijg.org/ |
| libogg       | `libogg`       | 1.3.6    | https://github.com/xiph/ogg |
| libvorbis    | `libvorbis`    | 1.3.7    | https://github.com/xiph/vorbis |
| libFLAC      | `flac`         | 1.5.0    | https://github.com/xiph/flac |
| libFLAC++    | `flac`         | 1.5.0    | https://github.com/xiph/flac |
| libmad       | `libmad`       | 0.15.1b  | https://sourceforge.net/projects/mad/ |
| libmikmod    | `libmikmod`    | 3.3.17   | https://sourceforge.net/projects/mikmod/ |
| libmodplug   | `libmodplug`   | 0.8.9.2  | https://github.com/Konstanty/libmodplug |
| OpenAL       | `openal`       | 1.25.2 (official binaries) | https://github.com/kcat/openal-soft/releases/tag/1.25.2 |

## Layout

* `<library>/` – unmodified upstream release sources (except for the patches listed below).
* `openal/` – the official OpenAL Soft binary distribution: `include/`, import libraries
  (`lib/Win32`, `lib/x64`) and the runtime DLLs (`redist/Win32`, `redist/x64`: the
  `OpenAL32.dll` router plus the `soft_oal.dll` runtime, both unmodified). vavoom links
  `OpenAL32.lib`; a post-build step copies both DLLs next to `vavoom.exe`, where the
  router finds `soft_oal.dll`. See `openal/README.md`.
* `config/<library>/` – configuration headers the upstream build would normally generate
  (`config.h`, `pnglibconf.h`, `jconfig.h`, ...). These were produced once with the upstream
  CMake/autoconf scripts, or copied from the prebuilt templates the libraries ship with.
* `<library>.vcxproj` – static library projects.
* `thirdparty-config.props`, `thirdparty-common.props` – settings shared by the library projects
  (v145 toolset, static CRT `/MT` and `/MTd`, Win32 and x64). The `.lib` files are written to
  `msvc/obj/<Configuration>_<Platform>/lib/`.
* `thirdparty-use.props` – imported by the projects that use the libraries (vavoom,
  vavoom-dedicated, vlumpy, gme, libglbsp). It adds the include directories and the
  static-linking defines (`FLAC__NO_DLL`, `MIKMOD_STATIC`, `MODPLUG_STATIC`). The source
  libraries are linked through project references; OpenAL is linked from `openal/lib` by
  the vavoom project itself.

## Local changes and configuration choices

* **OpenAL** – not built from source; the official OpenAL Soft 1.25.2 binary release is
  used instead (LGPL — the router and runtime DLLs are redistributed unchanged under
  `openal/redist/`, license texts kept in `openal/`). The only local adjustment is the
  `Win64` → `x64` folder rename in `lib/`, so `$(Platform)` resolves directly.
* **libmad** – `config/libmad/mad.h` is the upstream `msvc++/mad.h` with `FPM_INTEL` (x86 inline
  assembly) replaced by `FPM_64BIT`, so the same header works for both Win32 and x64.
* **libmikmod** – the DirectSound/WinMM/WASAPI output drivers are disabled; vavoom registers
  its own driver.
* **libFLAC** – built without Ogg FLAC support (`FLAC__HAS_OGG 0`).

## Updating a library

1. Replace the contents of `<library>/` with the new release.
2. Re-generate the headers in `config/<library>/` if the upstream config changed (for the CMake
   based libraries run `cmake -S <library> -B <temp dir> -A x64` and copy the generated headers).
3. Update the source file list in `<library>.vcxproj` if files were added or removed.
4. Re-apply the local changes above where still needed, and update the version table.
