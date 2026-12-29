# Stage 6 — Local Tibia 15.40 asset loading results

## Summary

The installed client is still identified as `15.40.caad4a`. Its catalog metadata has the same broad modern categories and sprite fields that the pinned OTClient loader reads. I created an ignored, local directory-junction projection so the files can be reached at OTClient's expected version path without copying them.

**The actual 15.40 asset load did not complete.** The built OTClient opened normally from its regular upstream working directory, but attempts to start it with the isolated projection as its working directory ended in a Windows application error before OTClient wrote a log. As a result, the C++ catalog parser, appearance/static-data parsers, sprite decoder and rendering have not been exercised against 15.40. Matching names and present files are not proof of successful loading.

No tracked source code, submodule pins, official installation files or upstream data were changed. No network login was attempted.

## Scope and evidence labels

- **Observed/tested** means a local action completed and its result was checked.
- **Source-confirmed** means the behavior is visible in the pinned OTClient source.
- **Not tested** means no claim is made about runtime compatibility.
- **Unknown** means the evidence collected so far cannot resolve the question.

This test concerns local asset access only. It does not test or imply 15.40 login, protocol, server or gameplay compatibility. Private use of official assets remains subject to the applicable licence terms; this project does not make a legal determination.

## Environment and preservation checks

- Development branch: `codex/project-foundation`.
- OTClient pin: `bce8cd213cf2e309137f3be5d4431a562626971c`.
- Canary pin remains `d99693e981e623be80d7c09e14316f11aec02e33`.
- Existing Windows Release executable: `upstream/otclient/otclient.exe` (no rebuild was needed for this attempt).
- Existing `.gitignore` excludes `/.local-development/`.
- The projection and launch artifacts are under `.local-development/stage6-1540-runtime/` and are ignored by Git.
- The installed package directory was read only. No official asset file was copied, uploaded, committed, unpacked or modified.
- The appearance, static-data and sprite payloads were not opened for inspection outside the attempted client load.

## What OTClient expects (pinned source)

1. `modules/gamelib/game.lua` lists supported client versions and sets the final entry as the maximum supported version. The list ends at 1525. `src/client/game.cpp` (`Game::setClientVersion` and `Game::setProtocolVersion`) rejects nonzero versions above that maximum. The usual game-version path therefore cannot select 1540.
2. `modules/game_things/things.lua` uses the modern path for versions at or above 1281 when `GameLoadSprInsteadProtobuf` is off. It calls `g_things.loadAppearances`, `g_things.loadStaticData`, and, when the proficiency feature is enabled, `g_things.resolveProficienciesFile` using `/data/things/<version>/`.
3. `modules/client_assets/client_assets.lua` checks for `catalog-content.json`, `assets.json.sha256`, and the catalog's appearances/static-data/proficiency payloads at that version path. Its installer/discovery check expects the checksum file alongside the catalog.
4. `src/client/thingtypemanager.cpp` (`getCatalogContent`) reads and JSON-parses `catalog-content.json`. `loadAppearances` locates the appearances catalog entry, parses its protobuf, and builds sprite-sheet entries from `firstspriteid`, `lastspriteid`, `spritetype` and `file`. It warns and continues if `assets.json.sha256` is absent. `loadStaticData` locates and protobuf-parses the static-data entry. `resolveProficienciesFile` finds and checks the proficiency entry when that feature is enabled.
5. `src/client/spriteappearances.cpp` (`loadSpriteSheet`) joins the sprite entry's filename to the configured asset directory, opens it, and runs its LZMA decode path. Loading sprite metadata alone does not prove that a sheet can be decoded or drawn.

The 15.40 installed package has its checksum manifest beside the `assets` directory, while the catalog and payloads are inside `assets`. The projection points `data/things/1540` to that `assets` directory. Consequently, the loader's direct appearance call can reach the catalog and payloads, and its missing-checksum fallback is present in source. The automatic `client_assets` completeness check would still not find the sibling checksum through this projection. That automatic check was not invoked in this run.

## Projection created

The ignored directory `.local-development/stage6-1540-runtime/data/things/1540` is a Windows directory junction to the installed package's `assets` directory. It exposes files by reference; it does not duplicate their contents. A Windows junction is **not** an operating-system read-only control: a program with write access could write through it. During this stage we only inspected names and attempted client startup; no write through the junction was performed. A strictly enforced read-only test would need an isolated Windows account or another permission boundary that does not change the original installation. OTClient's own `init.lua`, configuration, module folders and standard data folders are staged or junctioned locally to make an isolated work directory. No official file is in the repository's tracked tree.

To remove the projection, first close any OTClient process that uses this local runtime. In PowerShell from the repository root, inspect the link target before removing it:

```powershell
Get-Item .local-development\stage6-1540-runtime\data\things\1540 |
  Format-List FullName, LinkType, Target
```

If `LinkType` is `Junction` and `Target` is the installed package's `assets` directory, remove the junction itself with:

```powershell
Remove-Item -LiteralPath .local-development\stage6-1540-runtime\data\things\1540
```

That removes the local link, not the target directory. Other local junctions in this runtime point to the pinned OTClient checkout and should also be inspected before removing them. Do not use recursive deletion on a junction. The original Tibia installation is not part of the cleanup.

## Test results

| Stage | Result | Evidence |
| --- | --- | --- |
| 1. Catalog discovery | **Pass, filesystem only** | The junction resolves `data/things/1540/catalog-content.json` and catalog-referenced files from the installed package. This only proves that Windows can reach those names. |
| 2. Catalog parsing by OTClient | **Not tested** | `ThingTypeManager::getCatalogContent` was not reached. Prior PowerShell catalog inspection from Stage 5 is not a test of OTClient's C++ JSON parser. |
| 3. Appearance loading | **Not tested** | `g_things.loadAppearances` was not invoked; protobuf parsing and object construction are unverified. |
| 4. Static data loading | **Not tested** | `g_things.loadStaticData` was not invoked; protobuf parsing and creature-bank loading are unverified. |
| 5. Sprite metadata loading | **Not tested** | Sprite-sheet entries are normally registered inside `loadAppearances`, which did not run. |
| 6. Sprite file access/decompression | **Not tested** | `SpriteAppearances::loadSpriteSheet` did not run against an installed sprite payload. |
| 7. Object rendering | **Not tested** | No 15.40 object was loaded into a rendered scene or UI. |
| OTClient normal launch | **Pass** | The existing Release client opened from its normal upstream work directory and showed its login screen. No credentials were entered and no login was submitted. |
| OTClient launch from the isolated runtime | **Fail** | Windows displayed an application error stating that an instruction referenced address `0x0000000000000000`. No OTClient log was produced in the local runtime. The cause is unknown; this does not identify an asset-format error. |
| Build | **Not repeated** | A previously built executable was present and normal launch succeeded. No source or build configuration changed. |

## Compatibility assessment

**Likely, but not demonstrated:** the catalog's entry categories and sprite metadata fields are compatible enough to attempt the existing modern loader. This is supported by the catalog metadata observed in Stage 5 and by the fields read in `thingtypemanager.cpp`.

**Unknown:** whether 15.40 appearances and static-data protobuf payloads match the schemas compiled into this pinned OTClient; whether sprite sheet headers and compressed bytes follow the decoder's supported format; whether IDs, animation/layout values or catalog conventions fall within the client's assumptions; and whether representative items and creatures render correctly.

The installed 15.40 assets are therefore **not yet confirmed usable** with this OTClient build. The next safe step is to resolve the local runtime launch error, then invoke the existing loader functions without changing client/protocol version tables. Keep any diagnostic output local and do not export or commit official payloads. Once parsing succeeds, exercise one sprite sheet and a small representative set of item/creature appearances without connecting to any server.

## Changes made

- Created only ignored local runtime/junction files under `.local-development/`.
- No tracked client/server source, configuration, asset, pin or protocol changes were made.
- This report and the compatibility/roadmap documentation are the only intended tracked changes for Stage 6.

