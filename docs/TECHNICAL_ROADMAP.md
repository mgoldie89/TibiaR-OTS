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

## Stage 2 — Technical investigation (complete)

- **Done:** identify 15.25 documented baseline and 15.40 unknowns.
- **Done:** document architecture and likely impact areas without inventing protocol details.
- **Done:** inspect Windows build definitions and check available tools.
- **Done:** compile both pinned projects in Windows Release mode with Visual Studio 2026, MSVC v145, CMake 4.3.1 and Ninja 1.13.2.
- **Not run:** Debug builds, upstream test suites, database startup, client/server launch and 15.25 login/movement verification.

## Stage 3 — Local Windows 15.25 baseline (in progress)

1. **Done:** build Canary and OTClient without changing their source.
2. Set up a local database and only legally usable client data.
3. Launch a local server and client and verify login, character entry and basic movement.
4. Record exact tool versions, commands, outputs and blockers.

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

Continue Stage 3 by setting up the local database and legally usable client data, then launch the pinned 15.25 client and server and verify a basic connection. Both projects now compile, but no runtime connection or 15.40 compatibility has been established.

