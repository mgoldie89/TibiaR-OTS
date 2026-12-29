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

## Stage 4 — Evidence-backed 15.40 gap study (assessment updated; review required)

1. **Done:** inspect the pinned Canary and OTClient version/protocol source and record what each does and does not claim.
2. **Done:** create [`TIBIA_1540_COMPATIBILITY.md`](TIBIA_1540_COMPATIBILITY.md), separating source-confirmed facts, likely impact and unknowns.
3. **Done:** record that pinned OTClient stops at 1525 and pinned Canary’s current version is 1525; do not treat the current-version profile architecture as proof of 1540 compatibility.
4. **Done:** check public official 15.40 release notes for content/UI changes; they do not provide wire protocol details.
5. **Pending review:** identify permitted primary documentation or explicitly authorized evidence for the exact `15.40.caad4a` build, including login, transport, game messages and asset/data formats. Do not use real Tibia accounts or copy/unpack official assets.
6. **Pending:** evaluate any proposed alternative foundation only after reviewing source, license, build reproducibility, test evidence and actual 15.40 support.
7. **Done:** read the installed 15.40 package version and modern asset catalog metadata without decoding/copying asset payloads. The catalog shape looks promising but has not been tested in OTClient.

**Exit check:** the gap matrix is evidence-backed and reviewed, each unknown has a lawful investigation path, and no protocol change is proposed without a verified contract.

## Stage 5 — Local asset research and lawful 15.25 runtime baseline

1. **Done:** read-only inspection of installed 15.40 version/manifest/catalog metadata; no official assets copied or unpacked.
2. **Done:** Stage 6 created a local junction projection under ignored `.local-development/`. The source installation remains unchanged; private use remains subject to applicable terms.
3. If matching 15.25 data with established rights is available, complete local login, character entry and movement with generated development accounts.
4. Preserve 15.25 behavior where practical, retain only lawful test fixtures, record exact client builds, and keep both upstream pins unchanged.

**Exit check:** no version bump or protocol behavior is considered complete until the exact behavior is tested end to end with permitted inputs.

## Stage 6 — 15.40 local asset loading (partial result; continue in Stage 7)

1. **Done:** inspect pinned OTClient catalog, appearance, static-data, sprite and version-gate code.
2. **Done:** create and verify a filesystem-only Windows junction to the installed package assets under the ignored local runtime directory.
3. **Unresolved:** launch OTClient from that isolated runtime; Windows reported a null-address application error before OTClient wrote a log. Normal desktop launch works.
4. Stage 7 tested the existing loader through OTClient’s Lua terminal after adding the local projection as a temporary in-memory search path.
5. **Passed:** catalog and appearances parsing; the item appearance list reported 56,244 slots. Proficiency file lookup returned true.
6. **Failed:** the static-data protobuf parser reported `Couldn't parse staticdata lib.` The exact cause is not known.
7. **Not verified:** sprite file decompression and a definite visible sprite render.

**Exit check:** identify why static-data parsing fails and verify a non-exporting sprite decode/render path. Keep these checks separate from protocol work. Failure output remains local and no proprietary payload is added to Git.

## Stage 7 — Resolve 15.40 asset gaps (active)

1. **Done:** run the existing catalog and appearance loaders against the local 15.40 projection without changing the supported-version list or network code.
2. **Done:** verify that proficiency metadata can be found.
3. **Blocked:** static-data protobuf parsing fails; compare the pinned schemas and documented format evidence before proposing any source change.
4. **Not verified:** sprite sheet decoding and rendering. The current Lua interface does not expose a read-only sprite decode probe, and exporting a sprite to a file is not an acceptable test.
5. **Next:** investigate static-data format evidence and design a non-exporting sprite test. Keep the 15.25 prompt-downloaded pack separate from 15.40 and do not distribute either data set without permission.

**Exit check:** static data parses, one sprite is decoded and visibly rendered without exporting it, and the result is repeatable with no protocol/version workaround.

## Stage 8 — Original game content and mechanics

Develop project-owned mechanics, maps and content from clear specifications. Keep the server authoritative. Do not copy CipSoft code or proprietary assets.

## Future consideration — Optional external economy integration

Ronin, USDC, marketplace settlement and NFTs are explicitly out of scope for initial client/server development. If reconsidered later, first define legal, security, custody and accounting requirements. Any integration should remain optional and separate from ordinary server-authoritative game state; in-game gold remains an off-chain game balance. No blockchain implementation is part of this roadmap’s active stages.

## Recommended next stage

Review [`TIBIA_1540_COMPATIBILITY.md`](TIBIA_1540_COMPATIBILITY.md) and [`STAGE_7_ASSET_TEST_RESULTS.md`](STAGE_7_ASSET_TEST_RESULTS.md). Continue with the current foundations. First investigate the static-data parse failure and obtain a safe sprite decode/render test. Keep the client’s 1525 version gate unchanged; separately establish an authorized 15.25 end-to-end baseline and a verified 15.40 protocol contract before any network change. Server/database/world tests passed in Stage 3; login and 15.40 network compatibility remain unverified.

