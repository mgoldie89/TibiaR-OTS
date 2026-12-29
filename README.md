# TibiaR-OTS

TibiaR-OTS is a desktop MMORPG project based on the Open Tibia ecosystem. The current upstream pins are Canary server and OTClient Redemption. Their documented baseline reaches 15.25; 15.40 remains unverified.

## Start here

- [Technical assessment](docs/project/initial-technical-assessment.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Compatibility gap](docs/COMPATIBILITY_GAP.md)
- [Windows build guide](docs/BUILD_GUIDE.md)
- [Technical roadmap](docs/TECHNICAL_ROADMAP.md)

## Fetch upstream source

The server and client are pinned Git submodules so their code and histories remain attributed to the official projects. After cloning TibiaR-OTS, run:

```sh
git submodule update --init --recursive
```

This fetches the exact upstream revisions selected by the repository. Keep each upstream license with its source. This repository does not include proprietary Tibia client assets.

