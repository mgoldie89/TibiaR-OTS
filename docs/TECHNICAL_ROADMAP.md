# Technical roadmap

This roadmap keeps the project in small stages and delays gameplay implementation until the foundation is understood.

## Stage 0 — Repository foundation (done)

- Preserve the existing initial commit and `main`.
- Track official Canary and OTClient through pinned submodules.
- Add project documentation and permanent agent instructions.

## Stage 1 — Source inventory (done for pinned revisions)

- Inspect actual server and client source structure.
- Record protocol/version handling, data locations, configuration, database, scripts, build systems and dependencies.
- Keep findings tied to the two exact submodule commits.

## Stage 2 — Technical investigation (partially complete)

- **Done:** identify 15.25 documented baseline and 15.40 unknowns.
- **Done:** document architecture and likely impact areas without inventing protocol details.
- **Done:** inspect Windows build definitions and check available tools.
- **Blocked:** both CMake configure attempts reached vcpkg dependency installation but stopped because the vcpkg downloader could not fetch Abseil over HTTPS (SSL connection error). Visual Studio v145, CMake and Ninja are available after activating the Developer shell. Neither project source was compiled.

## Stage 3 — Reproducible Windows 15.25 baseline

1. Make vcpkg HTTPS downloads work in the build shell, then use Visual Studio 2026 C++/v145, CMake, Ninja and the pinned vcpkg toolchain.
2. Build Canary and OTClient without changing their source.
3. Set up a local database and only legally usable client data.
4. Launch a local server and client and verify login, character entry and basic movement.
5. Record exact tool versions, commands, outputs and blockers.

**Exit check:** another beginner can follow the guide and reproduce the build and local connection.

## Stage 4 — Evidence-backed 15.40 gap study

1. Find lawful, public or explicitly authorized 15.40 documentation/test evidence.
2. Expand the compatibility matrix with evidence, affected files and confidence.
3. Separate transport/login differences, game messages, client features, game mechanics and content/data.
4. Identify which changes are actually needed before touching code.

**Exit check:** every planned 15.40 change is tied to evidence; unsupported details remain marked unknown.

## Stage 5 — Isolated compatibility prototypes

Only after Stage 4 review, make one small change at a time on a dedicated branch. Add focused tests and preserve the 15.25 baseline where practical. Do not change pinned upstream commits as a shortcut; any required upstream modification must be narrowly scoped, documented and reviewed.

## Stage 6 — Original game content and mechanics

Develop project-owned mechanics, maps and content from clear specifications. Keep the server authoritative. Do not copy CipSoft code or proprietary assets.

## Future consideration — Optional external economy integration

Ronin, USDC, marketplace settlement and NFTs are explicitly out of scope for initial client/server development. If reconsidered later, first define legal, security, custody and accounting requirements. Any integration should remain optional and separate from ordinary server-authoritative game state; in-game gold remains an off-chain game balance. No blockchain implementation is part of this roadmap’s active stages.

## Recommended next stage

Complete Stage 3 in a Windows environment with the required Visual Studio/v145 toolset. The immediate blocker is vcpkg dependency download access from this shell, not a known source-code failure. Once the 15.25 baseline builds and connects, return to the 15.40 evidence study.

