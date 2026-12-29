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

## Stage 3 — Local Windows 15.25 baseline (partially verified)

1. **Done:** build Canary and OTClient without changing their source.
2. **Done:** set up a separate MariaDB 11.4.14 development database and dedicated account. Canary applied its migrations.
3. **Done:** start Canary with the upstream data pack and map; verify the world loads and the server remains online.
4. **Done:** bind Canary listeners to `127.0.0.1` and verify local TCP access.
5. **Blocked:** the installed Tibia package is 15.40 (`15.40.caad4a`), but pinned OTClient lists support only through 15.25. Its data is not a substitute for 15.25 data. Permission to reuse the official assets in OTClient has not been established, and none were copied.
6. **Not verified:** login, character entry and movement. Do these only after lawful matching client data is available.
7. **Done:** document commands, logs, results and limitations in the Stage 3 guides.

**Exit check:** server/database/world setup is repeatable. Full client/server play remains blocked until client data with appropriate usage rights is available.

## Stage 4 — Evidence-backed 15.40 gap study (assessment drafted; review required)

1. **Done:** inspect the pinned Canary and OTClient version/protocol source and record what each does and does not claim.
2. **Done:** create [`TIBIA_1540_COMPATIBILITY.md`](TIBIA_1540_COMPATIBILITY.md), separating source-confirmed facts, likely impact and unknowns.
3. **Done:** record that pinned OTClient stops at 1525 and pinned Canary’s current version is 1525; do not treat the current-version profile architecture as proof of 1540 compatibility.
4. **Done:** check public official 15.40 release notes for content/UI changes; they do not provide wire protocol details.
5. **Pending review:** identify permitted primary documentation or explicitly authorized evidence for the exact `15.40.caad4a` build, including login, transport, game messages and asset/data formats. Do not use real Tibia accounts or copy/unpack official assets.
6. **Pending:** evaluate any proposed alternative foundation only after reviewing source, license, build reproducibility, test evidence and actual 15.40 support.

**Exit check:** the gap matrix is evidence-backed and reviewed, each unknown has a lawful investigation path, and no protocol change is proposed without a verified contract.

## Stage 5 — Lawful 15.25 runtime baseline and compatibility prototype

1. If suitable data with established usage rights is available, complete the local 15.25 login, character-entry and movement baseline with generated accounts.
2. After the Stage 4 review and evidence gate, make a separate development branch for small, evidence-backed 15.40 compatibility slices.
3. Keep tests and fixtures limited to material that can lawfully be retained. Preserve the 15.25 behavior where practical and record the exact client build tested.
4. Keep upstream submodule pins unchanged unless separately authorized. Any required upstream modification must be narrow, documented and reviewed.

**Exit check:** no version bump or protocol behavior is considered complete until the exact behavior is tested end to end with permitted inputs.

## Stage 6 — Original game content and mechanics

Develop project-owned mechanics, maps and content from clear specifications. Keep the server authoritative. Do not copy CipSoft code or proprietary assets.

## Future consideration — Optional external economy integration

Ronin, USDC, marketplace settlement and NFTs are explicitly out of scope for initial client/server development. If reconsidered later, first define legal, security, custody and accounting requirements. Any integration should remain optional and separate from ordinary server-authoritative game state; in-game gold remains an off-chain game balance. No blockchain implementation is part of this roadmap’s active stages.

## Recommended next stage

Review [`TIBIA_1540_COMPATIBILITY.md`](TIBIA_1540_COMPATIBILITY.md) before implementation. Keep the current Canary and OTClient foundations for the evidence/prototype stage; do not claim 15.40 support or switch foundations based on an unverified alternative. First close the legal evidence gap and, if permitted matching data is available, verify the 15.25 local client/server baseline. Then prototype only proven 15.40 differences on an isolated branch. Server/database/world tests passed in Stage 3; login and 15.40 compatibility remain unverified.


