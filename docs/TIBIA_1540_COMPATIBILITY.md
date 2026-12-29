# Tibia 15.40 compatibility investigation

## Scope and conclusion

This is a source-based investigation of the pinned project foundations, not a compatibility implementation or a claim that the official client can connect. The inspected revisions remain pinned at Canary `d99693e981e623be80d7c09e14316f11aec02e33` and OTClient Redemption `bce8cd213cf2e309137f3be5d4431a562626971c`.

**Recommendation:** keep Canary and OTClient as the project foundations for now, but treat them as a documented 15.25 baseline. Do not switch foundations just because 15.40 support is missing: no alternative inspected here is verified to provide a complete, legally usable and maintainable 15.40 client/server pair. The work to reach 15.40 is **high complexity** and should start only after this evidence and the legal/data questions have been reviewed.

**Stage 6/7 asset test update:** the local ignored junction exposes the installed asset folder at OTClient's expected `/data/things/1540/` path without copying the package. Stage 7 used the normal desktop launch and the built-in Lua terminal to call existing loaders against that path. The catalog and appearances parsed; the item appearance list then reported 56,244 slots. Static-data parsing failed, proficiency file lookup passed, and sprite decoding/rendering remain unverified. The separate isolated-runtime launch error remains unresolved. See [Stage 6 results](STAGE_6_ASSET_LOADING_RESULTS.md) and [Stage 7 results](STAGE_7_ASSET_TEST_RESULTS.md).

The installed package metadata was inspected read-only in Stage 5. It reports `15.40.caad4a` and a modern catalog with appearance, static-data, proficiency and sprite entries. Stage 7 now confirms that this pinned client can parse the catalog and appearances in a local process, but its static-data protobuf parser rejects the 15.40 payload. OTClient still rejects version 1540 for the normal client/protocol profile. The official 15.40 release notes describe new quests/regions and Gem Atelier changes, but do not publish protocol layouts. [Stage 5 research results](STAGE_5_RESEARCH_RESULTS.md), [Tibia Winter Update 2026](https://www.tibia.com/news/?id=9067&subtopic=newsarchive)

## Evidence labels

- **Verified** means directly present in the pinned source or in a primary public source.
- **Likely** means the evidence points to an impact, but the exact 15.40 behavior is not documented or tested.
- **Unknown** means the available evidence does not establish the behavior.

## Confirmed existing capabilities

| Status | Finding | Evidence and consequence |
| --- | --- | --- |
| Verified | Pinned Canary identifies its current client version as `1525`. | `upstream/canary/src/core.hpp`; this is the source-level current profile version, not 1540. |
| Verified | Canary has a runtime protocol profile design that separates transport framing, login layout, and game payload features. It currently registers a `Current` profile plus legacy profiles. | `upstream/canary/src/server/network/protocol/protocol_profile.cpp` and `protocol_profile.hpp`; [Canary multiprotocol design](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/docs/systems/multiprotocol.md). This architecture offers places to add a future profile, but does not itself provide one. |
| Verified | Canary resolves account and game login layouts by numeric client version and rejects an unresolved/disabled profile. | `protocollogin.cpp`, `protocolgame.cpp`, and `protocol_profile.cpp` in the pinned source. No 1540 layout is registered in that source. |
| Verified | Canary protocol output and input are extensively selected by a profile and feature flags; version-specific payload logic exists. | `protocolgame.cpp` and `protocol_profile.hpp`. A concrete example is a helper that recognizes two specific 15.25 client build prefixes for a weapon-proficiency detail list. Canary’s own comment explains that 15.25 builds are not byte-identical in that payload. This is evidence that a release number alone may not identify every wire detail. |
| Verified | OTClient’s supported-client list ends at `1525`, and that final entry sets the maximum supported version. | `upstream/otclient/modules/gamelib/game.lua`. `src/client/game.cpp` rejects client or protocol version values above that maximum. A configured value of 1540 is not supported by the pinned source. |
| Verified | OTClient maps client versions to protocol versions separately and enables client features using version thresholds. | `modules/gamelib/game.lua` and `modules/game_features/features.lua`. The source comments warn that client and protocol versions have not always matched and need verification. No 15.40 mapping or feature thresholds are present. |
| Verified | OTClient has separate modern asset loading and game-thing/appearance handling, in addition to older `Tibia.dat`/`Tibia.spr` support. | Pinned client asset and game-things modules. The modern path expects versioned catalog/appearance data. This does not show that 15.40 catalogs or formats are supported. |
| Verified | Public current upstream state does not close the gap: Canary’s inspected current `main` source declares `CLIENT_VERSION = 1532`; OTClient’s current `main` matches the pinned OTClient commit and its README support table ends at 15.25. | [Canary current source](https://github.com/opentibiabr/canary/blob/edb0b3b081a2ef16017e692a1b7cdc2453998bf3/src/core.hpp), [OTClient current README](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/README.md). This is a read-only snapshot, not a request to change submodule pins. |
| Verified | Official 15.40 release notes list new world areas/quests and Gem Atelier changes. | These confirm content and user-interface/gameplay work exists at 15.40, not how it is encoded on the network. [Official update notes](https://www.tibia.com/news/?id=9067&subtopic=newsarchive). |
| Verified | The installed package metadata reports version `15.40.caad4a`, uses a second-generation package manifest, and has a modern asset catalog with appearance, static-data, proficiency and sprite entries. | Read-only metadata under `%LOCALAPPDATA%\Tibia\packages\Tibia`; the asset payloads were not opened or extracted. Details and limits are in [Stage 5 research results](STAGE_5_RESEARCH_RESULTS.md). |
| Verified | The installed 15.40 asset directory can be exposed at OTClient’s expected versioned path using a local Windows directory junction. | Stage 6 created the junction under ignored `.local-development/`; filesystem checks showed the catalog and referenced filenames through it. No asset payload was copied. This verifies path access only, not OTClient parsing. |
| Verified | The 15.40 catalog and appearances data load in the pinned OTClient process through its existing modern loader. | Stage 7 called `g_things.loadAppearances` through the Lua terminal and confirmed 56,244 item appearance slots. The loader reported that the checksum manifest was missing at the projected path and used its source-defined fallback. |
| Verified | The pinned client’s static-data loader rejects the 15.40 static-data payload. | Stage 7 observed `Couldn't parse staticdata lib.` from `ThingTypeManager::loadStaticData`. The cause is not established; this is a confirmed failure, not proof of a particular schema change. |
| Verified | The proficiency data file is discoverable by the pinned loader. | Stage 7 `resolveProficienciesFile` returned `true`. This does not validate the full data semantics. |
| Unknown | 15.40 sprite sheet bytes can be opened, decompressed and rendered by OTClient. | Stage 7 did not directly execute `SpriteAppearances::loadSpriteSheet` or observe a definite sprite render. |
| Verified | OTClient’s automatic modern-asset completeness check expects `assets.json.sha256` inside the versioned asset directory. | `modules/client_assets/client_assets.lua`, `hasModernClientFilesAtPath`. The installed checksum is outside the `assets` directory, so this junction alone does not satisfy that automatic check. Stage 7 observed `loadAppearances` warn about the missing checksum and continue through its fallback. |

## Confirmed missing capabilities in the pinned revisions

- **Verified:** OTClient has no supported-client entry for 1540, no 1540 client-to-protocol mapping, and no 15.40 feature gates in the inspected version tables.
- **Verified:** Canary’s compile-time current version is 1525 and its profile registry has no 1540 profile. Profile resolution and the login path therefore do not establish support for the installed 15.40 client.
- **Verified:** the pinned source does not establish 15.40 network compatibility. The OTClient version ceiling remains 1525; Stage 7 did not change it.
- **Verified:** neither project has been shown in this investigation to pass a 15.40 login, enter a world, or exchange game messages with a 15.40 client. No such test was performed.
- **Verified:** source code cannot establish permission to use proprietary official client assets in OTClient. Stage 7 used the local 15.40 data through OTClient’s loaders for private testing without copying or exporting the package. This is not a legal determination or permission to redistribute.
- **Verified:** Stage 6 created a local directory junction and confirmed path-level visibility. Stage 7 then parsed the catalog and appearances in a normal desktop-launched OTClient process, but did not establish a read-only OS permission boundary.
- **Verified:** normal OTClient launch from its upstream work directory succeeded. Starting it from the isolated runtime directory produced a Windows application error before an OTClient log was written; the cause is unknown and is not evidence of an asset-format failure.
- **Unknown:** whether the pinned sprite decoder can open, decompress and render the installed 15.40 sheets. Catalog and appearance parsing passed; static-data parsing failed as recorded above.

## 15.25-to-15.40 gap by area

| Area | Status | What can be said now |
| --- | --- | --- |
| Version negotiation | Verified gap | OTClient tops out at 1525, Canary is compiled for 1525, and no 1540 profile/mapping is registered. The required numeric/client build values and negotiation behavior for 15.40 need reliable evidence. |
| Login and authentication | Unknown exact difference; confirmed unsupported path | Canary has profile-based account and game login layouts, challenges and transport handling. Pinned OTClient has 15.25 login implementation. No 15.40 login trace/spec or successful test is available, so the exact differences in challenge, authentication, encryption, session data, or login response are unknown. Do not use real Tibia credentials. |
| Transport and message structures | Unknown exact difference; high risk | Canary separates transport framing from message payload, and OTClient has corresponding protocol/transport code. The pinned source does not define a 15.40 transport profile or packet structures. No opcodes or message fields are asserted here. |
| Client-to-server game communication | Unknown exact difference | Canary has profile-gated game message parsing and serialization; OTClient has Lua/C++ game protocol readers and writers. The exact 15.40 changes, if any, across movement, status, inventory, market, combat or other messages are not publicly established by the sources examined. |
| Items and item attributes | Likely impact; exact format unknown | Canary and OTClient both use version-sensitive item/game-thing representations. 15.40 has a documented Gem Atelier overhaul and new supreme mods, but public release notes do not say how these are represented in asset catalogs or wire messages. Item IDs and attributes must not be guessed. |
| Outfits and creatures | Unknown | Source has serializers/parsers and appearance handling, but the inspected evidence does not establish whether 15.40 changes outfit/creature identifiers, attributes, appearance layouts or their network encoding. |
| Asset catalogs and data loading | **Partial verified success; static data fails; sprites unknown** | Stage 7 directly parsed catalog and appearances data; the item appearance list contained 56,244 slots. The static-data protobuf parse failed. Proficiency file lookup returned true. The missing checksum warning/fallback was observed. Sprite decode/render is unverified. Permission for private use remains subject to applicable terms. |
| Maps and rendering | Likely impact; exact differences unknown | The 15.40 release includes new world regions. That implies new world content would be needed to reproduce those areas, but does not prove a renderer or map file format change. No map data was inspected or copied. |
| Mechanics, spells and combat | Likely impact; wire impact unknown | The official notes describe Gem Atelier changes and other 15.40 features. Server-side rules and client presentation may need updates, but the release notes do not specify protocol or exact mechanics. A feature-by-feature approved specification is required. |
| UI | Likely impact | The Gem Atelier overhaul and other client-facing changes indicate UI work for 15.40-like behavior. It is unknown which UI changes can be implemented purely in OTClient Lua versus requiring new server messages or data. |

## Unknowns that need evidence

1. A legally accessible, reliable specification or explicitly authorized test evidence for the exact `15.40.caad4a` client build: login, transport, message formats, version negotiation, and server/client feature behavior.
2. Whether the 15.40 client’s client version and protocol version are equal. OTClient itself warns that these values can diverge; no 15.40 value is inferred here.
3. Which messages or serializers changed between 15.25 and the 15.40 build, and whether changes are additive, conditional, or incompatible.
4. The 15.40 appearance/catalog schemas and which parts of the pinned OTClient loaders can parse them. This cannot be answered by assuming the 15.25 data format stays stable.
5. The authoritative 15.40 item, outfit, creature, spell and world-data definitions and their permitted sources. No IDs or definitions are supplied by this assessment.
6. Whether a lawful, licensed 15.25-compatible client-data set can be used for an end-to-end baseline. A 15.25 pack downloaded from the OTClient prompt is present locally and was not used in the 15.40 test; its licensing remains unverified.
7. Whether 15.40-compatible implementation can be validated without prohibited asset use or real Tibia credentials. A test plan needs to define permitted inputs before any integration test.

**Additional Stage 5–7 finding:** OTClient can parse the 15.40 catalog and appearance protobuf in a normal desktop-launched process, but its static-data protobuf parser fails. Sprite sheet decoding and display are still unknown. The isolated-runtime launch problem remains unresolved. Applicable asset-use terms remain an ongoing risk to reassess before public or commercial distribution.

## Complexity and risks

**Estimated complexity: High.** This is an estimate, not a commitment. The client currently refuses versions beyond 1525, the server’s active profile is 1525, login/transport/game formats have no verified 1540 contract, and data/UI/gameplay changes may cross both programs. Canary source also shows build-specific variation within 15.25. A version-number bump would not safely solve any of these issues.

Main risks:

- A guessed packet or login change can cause silent desynchronization, crashes, or incorrect game state. Authentication and network parsing also have security implications.
- Maintaining a custom fork creates ongoing work to incorporate upstream fixes. Protocol-specific changes should be isolated and documented.
- A client-only version switch could make the program accept 1540 while still reading/writing the wrong data.
- The official 15.40 client assets and any test traces may have usage restrictions. Do not copy, unpack, upload, commit or redistribute them without first establishing permission.
- Without permitted 15.40 test inputs, compatibility cannot be independently demonstrated even if source compiles.
- Switching foundations now would discard known build/runtime progress while not solving the lack of a verified 15.40 protocol contract.

## Alternative foundation assessment

No better replacement was verified in this investigation. The known OpenTibia alternatives and related OTClient forks inspected through public documentation advertise older protocol ranges or lack evidence for a complete 15.40 pair. A recently indexed OTClient fork describes itself as targeting 15.40, but its GitHub metadata reports an unspecified (`NOASSERTION`) license and its description mentions windows recreated from the official client. That is not enough to verify protocol completeness, rights to included material, reproducible builds, test coverage, or server compatibility. It is therefore not a recommended foundation without a separate source and licensing review. [Candidate repository metadata](https://github.com/lucasgiovannibr/kinetix-otc)

The current foundations are the better option **for the next evidence and prototype stage**, not because 15.40 is already close or guaranteed. Canary has a profile architecture intended to accommodate multiple contracts, and OTClient has version tables and modular client code; these are reasonable places to investigate a bounded extension. Still, adding 15.40 will likely require coordinated client and server changes and ongoing maintenance. Reassess only if a candidate alternative can demonstrate an auditable source tree, clear license, reproducible build, documented 15.40 contract and successful lawful end-to-end test.

## Recommended implementation sequence

1. **Review this assessment and the Stage 5 report.** Keep both submodule commits unchanged.
2. **Resolve the static-data and sprite gaps.** Keep the ignored `.local-development/` junction. Compare the static-data failure with pinned protobuf definitions and obtain a non-exporting sprite decode/render test. Also resolve the separate launch-method discrepancy. Do not change version gates or connect to a server as part of asset tests. Use official assets only if applicable terms permit private use; do not copy them or modify the original install.
3. **Complete the 15.25 end-to-end baseline** where matching data with established use rights is available, using local generated accounts.
4. **Obtain a reliable 15.40 protocol contract** for the exact build. Build the source-backed login/transport/game-message matrix and leave unsupported details unknown.
5. **Only after review, create an isolated prototype branch.** Add one evidence-backed client/server protocol slice at a time and retain only lawful tests/fixtures.
6. **Add project-owned 15.40 content and UI** after data/behavior specifications are clear.
7. **Reassess the foundation** only if evidence shows the changes are too invasive or a clearly licensed and independently tested alternative becomes available.

## Source references

- Pinned [Canary source](https://github.com/opentibiabr/canary/tree/d99693e981e623be80d7c09e14316f11aec02e33), especially `src/core.hpp`, `src/server/network/protocol/protocol_profile.cpp`, `protocol_profile.hpp`, `protocollogin.cpp` and `protocolgame.cpp`.
- Pinned [Canary multiprotocol design](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/docs/systems/multiprotocol.md).
- Pinned [OTClient source](https://github.com/opentibiabr/otclient/tree/bce8cd213cf2e309137f3be5d4431a562626971c), especially `modules/gamelib/game.lua`, `modules/game_features/features.lua`, `modules/gamelib/protocollogin.lua`, `modules/gamelib/protocolgame.lua` and `src/client/game.cpp`.
- [Official Tibia Winter Update 2026 announcement](https://www.tibia.com/news/?id=9067&subtopic=newsarchive).
