# Windows build and run guide

## Current verification result

**Both pinned projects compiled successfully in Release mode on Windows.** The verified toolchain was Visual Studio Community 2026, MSVC 19.52 (v145), CMake 4.3.1 and Ninja 1.13.2. Canary produced `canary.exe` and `world-tool.exe`; OTClient produced `otclient.exe`. `mise` was not needed for these builds.

The first attempts exposed two environment issues and then worked around them without changing upstream source: dependency downloads needed network access in the build process, and OTClient’s ANGLE dependency hit Windows’ path-length limit when Python packages were installed. Retrying with network access and putting OTClient’s build/download folders in shorter paths resolved both. Canary’s build used the pinned vcpkg checkout with the Visual Studio-bundled vcpkg executable as a local fallback because Canary’s bootstrap download could not obtain its executable. No tracked upstream files were changed.

The recursive submodule fetch passed. Both working copies remain at their pinned commits. Build outputs and dependency caches are local build artifacts and are not part of the project changes.

Pinned build references: [Canary Windows preset](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/CMakePresets.json), [Canary tool pins](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/.mise.toml), [OTClient Windows preset](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/CMakePresets.json), and [OTClient Windows CI](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/.github/workflows/reusable-build-windows.yml).

## What is required

Both pinned projects use C++20, CMake and vcpkg. Their Windows presets select Ninja, x64 and the MSVC v145 toolset. The pinned upstream Windows workflow checks for Visual Studio 2026 with the native C++ tools and v145. A compatible Visual Studio installation must provide the C++ desktop workload and Windows SDK.

Other tools:

- Git with submodule support.
- CMake 3.24 or newer (the pinned Canary tool manifest selects CMake 4.3.4).
- Ninja (Canary pins 1.13.2).
- vcpkg at the baseline in each `vcpkg.json` (both currently specify `9eec002df1cd109f8f104cd966a763daf9751489`).
- Python 3.14.6 is pinned in Canary’s `.mise.toml` and used by its vcpkg bootstrap script.
- Sufficient disk space and network access for vcpkg to build/download dependencies.

Canary dependencies include MariaDB client libraries, LuaJIT, protobuf, mbedTLS, curl, asio, pugixml, spdlog, zlib and other C++ libraries. OTClient also needs graphics/audio/filesystem libraries including OpenGL/GLEW/ANGLE, OpenAL, PhysFS, PNG, FreeType and LuaJIT. vcpkg manifests are the authoritative complete lists.

A running MariaDB/MySQL service is needed to run a configured Canary game server, though not to compile the server. Canary’s config template and schema/migrations are the source of truth for database setup. A usable client also needs compatible client data that the project is legally allowed to use.

## 1. Fetch the pinned sources

From the TibiaR-OTS root:

```powershell
git submodule update --init --recursive
git submodule status --recursive
```

The second command should show the pins recorded in `.gitmodules`’s gitlink entries:
- Canary: `d99693e981e623be80d7c09e14316f11aec02e33`
- OTClient: `bce8cd213cf2e309137f3be5d4431a562626971c`

## 2. Build Canary

Install Visual Studio 2026 with the Desktop development with C++ workload and v145. To expose its compiler tools in a PowerShell session, run:

```powershell
$vsPath = & 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe' -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
Import-Module "$vsPath\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation -DevCmdArguments '-arch=x64'
Get-Command cl, cmake, ninja
```

Canary’s `mise` setup pins CMake 4.3.4 and Ninja 1.13.2. The verified Visual Studio installation supplied CMake 4.3.1 and Ninja 1.13.2; CMake 4.3.1 satisfies the preset’s declared minimum. These commands were used for the successful build, with `T:` as a temporary short drive mapped to the Canary submodule:

```powershell
$vsPath = 'C:\Program Files\Microsoft Visual Studio\18\Community'
Import-Module "$vsPath\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation -DevCmdArguments '-arch=x64'
$canary = (Resolve-Path .\upstream\canary).Path
$env:VCPKG_ROOT = Join-Path $canary '.tools\vcpkg'
$env:VCPKG_FORCE_SYSTEM_BINARIES = '1'
# Make sure 7-Zip is installed and its folder is on PATH.
subst T: $canary
try {
    cmake -S T:\ -B T:\b\canary -G Ninja -DCMAKE_BUILD_TYPE=Release
    if ($LASTEXITCODE -eq 0) { cmake --build T:\b\canary --parallel }
} finally {
    subst T: /D
}
```

The short drive mapping keeps generated paths short. The actual verification used the vcpkg executable bundled with Visual Studio because Canary’s bootstrap script could not download one in this environment. The upstream also defines a `windows-debug` preset with tests enabled; that separate test build was not run. After a successful debug build, run:

```powershell
mise run test windows-debug
```

Use Canary’s `config.lua.dist` as the starting configuration. Set up a local database and apply the included schema/migrations according to Canary’s own instructions. Do not expose a development server with default credentials.

## 3. Build OTClient

Install the same Visual Studio C++ workload/toolset. OTClient’s preset uses vcpkg manifest mode. The successful build used the vcpkg checkout pinned by Canary and stored build/download data in shorter folders to avoid Windows’ path limit:

```powershell
$vsPath = 'C:\Program Files\Microsoft Visual Studio\18\Community'
Import-Module "$vsPath\Common7\Tools\Microsoft.VisualStudio.DevShell.dll"
Enter-VsDevShell -VsInstallPath $vsPath -SkipAutomaticLocation -DevCmdArguments '-arch=x64'
$env:VCPKG_ROOT = (Resolve-Path .\upstream\canary\.tools\vcpkg).Path
$env:VCPKG_DOWNLOADS = Join-Path $env:USERPROFILE 'Documents\Codex\vcpkg-downloads'
$env:VCPKG_FORCE_SYSTEM_BINARIES = '1'
# Make sure 7-Zip is installed and its folder is on PATH.
$clientBuild = Join-Path $env:USERPROFILE 'Documents\Codex\build\otsclient'
cmake --preset windows-release -S .\upstream\otclient -B $clientBuild
if ($LASTEXITCODE -eq 0) { cmake --build $clientBuild --parallel }
```

The upstream Windows CI workflow uses the same release preset. A debug preset is also defined. Refer to the pinned OTClient README/wiki for any additional asset setup required to launch the client.

## 4. Run locally

Compilation alone does not create a playable local world. For Canary, provide a local database, a valid project configuration, a selected data pack/world, and required licensed data. For OTClient, provide a server entry and compatible client data. Start Canary first, then point the client at the local server using the upstream project’s documented setup.

The upstream Canary repository provides a Docker quickstart that includes MariaDB and supporting services. That can help with server runtime setup, but it is separate from compiling the Windows executable.

## What remains unverified

- A clean Debug build and the upstream test suites were not run.
- No database service was found in the environment.
- No local server/client launch or 15.25 connection test was run.
- A successful 15.25 build would not establish 15.40 compatibility.

