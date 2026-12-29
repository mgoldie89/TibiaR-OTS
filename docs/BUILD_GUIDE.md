# Windows build and run guide

## Current verification result

**Neither project completed compilation.** Visual Studio Community 2026 is installed. In the default Codex shell its tools were not on `PATH`; after activating Visual Studio’s x64 Developer shell, the available tools were MSVC 19.52 (v145), CMake 4.3.1 and Ninja 1.13.2. `mise` is still unavailable, but it is not required to expose the Visual Studio compiler.

The pinned vcpkg Git repository was fetched at the baseline recorded by both projects. Canary’s bootstrap script could not download its vcpkg executable: Windows reported that no client-certificate credentials were available. I used Visual Studio’s bundled vcpkg executable as a local build-only fallback. CMake configuration then reached dependency installation for both projects, but vcpkg could not download the Abseil source archive: its HTTPS request failed with an SSL connection error. Configuration stopped before either project’s source was compiled. This is a dependency-download/environment blocker, not evidence of a C++ source-code failure.

A long Windows path also caused an earlier vcpkg checkout failure; using a temporary short drive mapping got past that issue. No tracked upstream files were changed. Build outputs and the local vcpkg tool are ignored by the upstream checkout.

The submodule fetch itself passed: both working copies are present and at their pinned commits.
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

Canary’s `mise` setup pins CMake 4.3.4 and Ninja 1.13.2. The Visual Studio installation available during this check supplied CMake 4.3.1 and Ninja 1.13.2; this satisfies the preset’s declared CMake minimum, but the pinned `mise` version could not be verified here. From the Canary submodule:

```powershell
Set-Location upstream\canary
mise install
mise run configure windows-release
mise run build windows-release
```

The pinned `.mise.toml` supplies CMake, Ninja and Python and the configure task bootstraps the pinned vcpkg. The upstream also defines a `windows-debug` preset with tests enabled; after a successful debug build, run:

```powershell
mise run test windows-debug
```

Use Canary’s `config.lua.dist` as the starting configuration. Set up a local database and apply the included schema/migrations according to Canary’s own instructions. Do not expose a development server with default credentials.

## 3. Build OTClient

Install the same Visual Studio C++ workload/toolset. In an x64 Developer PowerShell, install Microsoft vcpkg at the exact baseline pinned by the project manifest and set its environment variable:

```powershell
git clone https://github.com/microsoft/vcpkg.git C:\tools\vcpkg
git -C C:\tools\vcpkg checkout 9eec002df1cd109f8f104cd966a763daf9751489
& C:\tools\vcpkg\bootstrap-vcpkg.bat
$env:VCPKG_ROOT = 'C:\tools\vcpkg'
```

If `C:\tools\vcpkg` already exists, use another empty folder rather than overwriting it. Keep this PowerShell window open so `VCPKG_ROOT` remains set. From the OTClient submodule:

```powershell
Set-Location upstream\otclient
cmake --preset windows-release
cmake --build --preset windows-release
```

The upstream preset uses Ninja and vcpkg manifest mode. The upstream Windows CI workflow uses the same release preset. A debug preset is also defined. Refer to the pinned OTClient README/wiki for any additional asset setup required to launch the client.

## 4. Run locally

Compilation alone does not create a playable local world. For Canary, provide a local database, a valid project configuration, a selected data pack/world, and required licensed data. For OTClient, provide a server entry and compatible client data. Start Canary first, then point the client at the local server using the upstream project’s documented setup.

The upstream Canary repository provides a Docker quickstart that includes MariaDB and supporting services. That can help with server runtime setup, but it is separate from compiling the Windows executable.

## What remains unverified

- Neither CMake configure nor compilation ran here because the required tools are absent.
- No database service was found in the environment.
- No local server/client launch or 15.25 connection test was run.
- A successful 15.25 build would not establish 15.40 compatibility.

