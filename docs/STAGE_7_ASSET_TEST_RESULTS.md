# Stage 7 — Local asset-loading test results

## Summary

The pinned OTClient opened normally from its regular desktop launch. In its Lua terminal, I added the existing ignored local data projection to the in-memory resource search path and called the pinned client’s existing asset-loading functions. No client or server source, version table, network settings, or submodule pin was changed.

**Partial result:** OTClient parsed the 15.40 catalog and appearances data. The item appearance list then contained 56,244 slots. Static-data loading failed because OTClient could not parse the catalog-selected static-data protobuf. Proficiency metadata path resolution succeeded. Sprite-sheet metadata is handled by the appearance loader, but sprite file decompression and a clear visible sprite render were not verified.

The isolated working-directory launch problem from Stage 6 remains unresolved. This test used the normal desktop launch and a temporary in-memory path addition, so it does not establish that a separate isolated runtime starts reliably. It does establish that the running client can reach and invoke parts of the 15.40 asset loader through the local junction.

## Inputs and preservation

- Branch: `codex/project-foundation`.
- OTClient pin: `bce8cd213cf2e309137f3be5d4431a562626971c`.
- Canary pin: `d99693e981e623be80d7c09e14316f11aec02e33`.
- Tested data: the installed 15.40 asset directory, reached through `.local-development/stage6-1540-runtime/data/things/1540`.
- The client’s login screen still showed its existing 1525 profile. No version was changed to 1540, no login was submitted, and no server connection was attempted.
- No official asset was copied, exported, uploaded or committed. The original installation was not modified. Private use remains subject to applicable licence terms.
- The download initiated from the client prompt is a separate **15.25** pack stored under `upstream/otclient/data/things/1525`. It was not used in the 15.40 test. The upstream `.gitignore` ignores the data payloads; their licensing has not been established, so do not redistribute them.
- No tracked submodule files changed. `.local-development/` remains ignored.

## How the test was run

1. Opened the existing Release executable with the Windows desktop app launcher from its normal upstream working directory. The login screen appeared and the client remained running.
2. Opened OTClient’s built-in Lua terminal with `Ctrl+T`.
3. Added the local projection’s `data` folder to `g_resources` for the current process only.
4. Called `g_things.loadAppearances('/things/1540/')`, `g_things.loadStaticData('/things/1540/')`, and `g_things.resolveProficienciesFile('/things/1540/')` directly. These functions are bound in `src/client/luafunctions.cpp`; the test did not call `g_game.setClientVersion` or change the protocol.
5. Queried the loaded item appearance list length. The client printed `56244` after the appearance call.

The Lua calls and their results were visible in OTClient’s terminal. The startup log file was empty during this run, so the terminal output is the primary runtime evidence.

## Results by stage

| Test | Result | Evidence and limit |
| --- | --- | --- |
| Normal OTClient launch | **Pass** | `OTClient - Redemption` opened through the desktop launcher and stayed open. Earlier PowerShell launch attempts still produced a Windows application error. The differing launch behavior is not explained yet. |
| Local projection search path | **Pass** | `g_resources.addSearchPath(..., true)` returned `true` for the ignored Stage 6 data projection. No files were copied. |
| Catalog discovery and JSON parsing | **Pass** | `loadAppearances` called the catalog reader and completed without a catalog or appearance parse error. It emitted only the known missing-checksum warning. |
| Appearance protobuf parsing | **Pass** | After the call, `#g_things.getThingTypes(ThingCategoryItem)` returned `56244`. This verifies the appearance objects were loaded into the client for this process. |
| Static-data protobuf parsing | **Fail** | `g_things.loadStaticData` logged `Failed to load ... (StaticData): Couldn't parse staticdata lib.` and returned `false`. The exact reason is unknown; the result alone does not identify whether the protobuf schema, payload encoding, or another format assumption differs. |
| Proficiency metadata lookup | **Pass** | `g_things.resolveProficienciesFile('/things/1540/')` returned `true`, meaning the enabled feature found the catalog entry and its referenced file. This checks location/existence, not semantic compatibility of every proficiency record. |
| Sprite metadata registration | **Partially verified** | The appearance loader reads sprite catalog entries and registers sprite sheets in `ThingTypeManager::loadAppearances`. The appearance call completed, but this build exposes no read-only Lua query for the registered sheet count. |
| Sprite file opening/decompression | **Not verified** | `SpriteAppearances::loadSpriteSheet` was not directly callable through the available Lua bindings. I did not use the export-to-file functions because that would create a copy of official sprite data. |
| Visible object rendering | **Not verified** | A temporary UI widget probe did not produce a clearly identifiable visible sprite. Its test value was not established as a meaningful appearance, so it is not evidence of successful rendering. No item ID or game content is claimed by that probe. |
| Login, game connection, or 15.40 protocol | **Not tested** | No credentials were entered and no network login or game connection was attempted. |

## Source locations reviewed

- `modules/game_things/things.lua` — selects the modern asset path and invokes appearance, static-data and optional proficiency loaders.
- `src/client/luafunctions.cpp` — exposes the three loader functions and confirms that `g_spriteAppearances` exposes save operations, not a read-only sprite-image accessor.
- `src/client/thingtypemanager.cpp` — `getCatalogContent`, `loadAppearances`, `loadStaticData`, `resolveProficienciesFile`, and `getThingTypes`.
- `src/client/spriteappearances.cpp` — `loadSpriteSheet` opens and decodes the catalog-referenced LZMA sprite sheet; this path was not reached directly in the test.
- `modules/gamelib/game.lua` and `src/client/game.cpp` — the supported version ceiling remains 1525. This test deliberately did not bypass it.

## Remaining questions and next step

1. Find a safe, non-exporting test seam for one sprite sheet, such as a narrowly scoped diagnostic in project-owned test tooling or an approved temporary client-side debug hook. Do not add a permanent source change until the exact need and output are reviewed.
2. Determine why the 15.40 static-data protobuf fails to parse. First compare only documented schema/build evidence and the pinned generated protobuf definitions; do not infer a format change from this one failure.
3. Resolve why the executable launched by the desktop app works while the earlier isolated/PowerShell launch does not. Compare process launch method and working directory without changing Windows security settings.
4. Keep the 15.25 prompt-downloaded pack separate from the 15.40 test. Do not use either pack in public builds until use and redistribution permissions are established.

This result moves asset investigation forward: catalog and appearances loading are demonstrated, while static data is a concrete blocker and sprites remain unverified. It does not establish a working 15.40 client, login, or network compatibility.
