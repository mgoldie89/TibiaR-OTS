# TibiaR-OTS

TibiaR-OTS is a desktop MMORPG project based on the Open Tibia ecosystem. The current upstream pins are Canary server and OTClient Redemption. Their documented baseline reaches 15.25; 15.40 remains unverified.

## Start here

- [Technical assessment](docs/project/initial-technical-assessment.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Compatibility gap](docs/COMPATIBILITY_GAP.md)
- [Windows build guide](docs/BUILD_GUIDE.md)
- [Technical roadmap](docs/TECHNICAL_ROADMAP.md)
- [Local Windows setup](docs/LOCAL_SETUP.md)
- [Runtime test results](docs/RUNTIME_TEST_RESULTS.md)
- [Development workflow](docs/DEVELOPMENT_WORKFLOW.md)

## Run the local development server

The pinned Canary server and its development-only MariaDB database can run on this PC. From a PowerShell window opened at the repository root, start them with:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\local\Start-LocalServer.ps1
```

This starts Canary and MariaDB on localhost. Stop them with `.\scripts\local\Stop-LocalServer.ps1` from a second PowerShell window. The OTClient opens, but a login and playable character have not yet been verified because lawful, compatible client data is not present. See [the local setup guide](docs/LOCAL_SETUP.md) before changing configuration or database files.

## Fetch upstream source

The server and client are pinned Git submodules so their code and histories remain attributed to the official projects. After cloning TibiaR-OTS, run:

```sh
git submodule update --init --recursive
```

This fetches the exact upstream revisions selected by the repository. Keep each upstream license with its source. This repository does not include proprietary Tibia client assets.

