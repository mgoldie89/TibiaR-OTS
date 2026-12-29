# Stage 5 research results: installed Tibia 15.40 and compatibility path

## Summary

This was a read-only investigation. The installed package identifies itself as `15.40.caad4a`. Its modern asset catalog contains the same broad asset categories and several of the same catalog fields that pinned OTClient already reads for modern clients. **That makes a local, read-only asset projection technically promising, but it is not a successful OTClient load test.** The client still rejects version 1540, and the exact 15.40 login/game protocol remains unknown.

No asset payload was extracted, copied, modified, uploaded or committed. The original Tibia installation was not changed. The check did not use real Tibia credentials or connect to an official service.

## Repository and branch checks

- Local checkout: `codex/project-foundation`; working files were clean before this stage’s edits.
- Local `HEAD` was `c5303b6` and showed one local documentation commit ahead of the local `origin/codex/project-foundation` tracking ref. This is the separate local documentation commit described in the previous report.
- GitHub API check: PR #1 remained open and draft, not merged, based on `main` at `aca2a2a851097fba2046fc5ab1fb17cf0c6e519f`. The PR branch head was `bb891c6a862632e7198f56e3bc024471b26f06b1` at the time of inspection.
- Canary pin: `d99693e981e623be80d7c09e14316f11aec02e33`.
- OTClient pin: `bce8cd213cf2e309137f3be5d4431a562626971c`.
- No branch, PR, main or submodule changes were made as part of the read-only investigation.

## Installed package metadata

The installed package stores its version in `package.json` and a small `package.json.version` file. Both report `15.40.caad4a`. The package manifest identifies a second-generation client package and lists 1,497 package entries. Its main directories include `assets`, `sounds`, `minimap`, `characterdata` and client runtime files.

The package has a top-level `assets.json` manifest and `assets.json.sha256`. The game asset folder contains `catalog-content.json` and hashed asset files. The content catalog parsed as JSON and had 5,193 entries in these categories:

| Catalog type | Count | Notes |
| --- | ---: | --- |
| sprite | 5,187 | Entries include `file`, `spritetype`, `firstspriteid` and `lastspriteid`; the referenced files exist in the installed asset folder. |
| appearances | 1 | References an `appearances-…dat` file. |
| staticdata | 1 | References a `staticdata-…dat` file. |
| proficiencies | 1 | References a `proficiencies-…json` file. |
| staticmapdata, fullmap, map | 1 each | Additional package catalog categories; OTClient’s inspected thing loader does not consume these categories as appearances or static data. |

The listed version and catalog shape are metadata observations only. The investigation did not read or decode the appearance, sprite, static-data, minimap, sound or map payloads. The inspected catalog file references were present on disk. This does not prove that OTClient can decode their contents.

Use `%LOCALAPPDATA%\Tibia\packages\Tibia` as a machine-local reference when following these notes; do not replace it with a personal absolute path in a tracked file.

## OTClient findings

### Version and configuration gate — Verified

- `upstream/otclient/modules/gamelib/game.lua` defines `supportedClients`, ending at `1525`, and passes that maximum to `g_gameConfig.setLastSupportedVersion`.
- `upstream/otclient/src/client/game.cpp`, `Game::setClientVersion` and `Game::setProtocolVersion`, reject values above that configured maximum.
- `game.lua` also has a separate client-to-protocol mapping. Its comments explicitly warn that client and protocol numbers have not always matched. No 1540 mapping is present.
- `upstream/otclient/modules/game_features/features.lua` enables features by version thresholds through the 15.25 feature set. There is no 15.40 feature definition in the inspected source.

Result: changing a version number alone would only remove an early guard. It would not establish login, protocol, appearance or gameplay compatibility.

### Asset loading — Verified source behavior; 15.40 payload parse untested

- `modules/client_assets/client_assets.lua` checks modern assets under `data/things/<version>/`. It requires `catalog-content.json`, `assets.json.sha256`, catalog-referenced files, and entries for appearances and static data.
- `modules/game_things/things.lua`, `load(version)`, uses `g_things.loadAppearances` and `g_things.loadStaticData` for versions 1281 and newer when protobuf appearances are enabled. It may also resolve a proficiency data file.
- `src/client/thingtypemanager.cpp`, `ThingTypeManager::loadAppearances` and `ThingTypeManager::loadStaticData`, read the modern catalog and parse appearances/static data using the project’s protobuf definitions. `src/client/spriteappearances.cpp` reads the catalog’s sprite sheet metadata and loads the referenced compressed sprite sheets.
- The 15.40 catalog metadata contains these same broad categories and the inspected sprite metadata fields expected by the source. The package places `catalog-content.json` inside `assets/` and its checksum next to the package manifest, while OTClient expects the catalog and checksum in its per-version things directory. A local path projection would need to bridge that directory layout without modifying the official install.
- No 15.40 payload parser run was performed. Binary protobuf schema compatibility, sprite decoding, resource counts and load-time behavior remain unverified.

### Login and game protocol — Verified source boundary; 15.40 behavior Unknown

- `modules/gamelib/protocollogin.lua`, `ProtocolLogin:sendLoginPacket`, constructs the account-login request according to enabled features. Response parsing is also in this Lua module.
- `src/client/protocolgame.cpp`, `ProtocolGame::login`, `onConnect` and `onRecv`, opens the game connection and applies feature-dependent handshake/message handling. Detailed game message parsers and senders are in `src/client/protocolgameparse.cpp` and `protocolgamesend.cpp`.
- These are the pinned client’s current implementations, not a published 15.40 specification. No 15.40 request, response, challenge, authentication or game-message field is inferred here.
- The installed official client’s login protocol is separate from a local Open Tibia test account flow. This project will use only locally generated development accounts for any future local test.

### Items, creatures, outfits, map and UI — Reusable structure, coverage Unknown

- Item/game thing IDs and attributes are loaded by `ThingTypeManager`; map and creature rendering use the client’s `Map`, `Creature`, `Outfit` and `SpriteAppearances` classes. Network state is handled by the game protocol parser/sender.
- Lua modules supply much of the UI. Existing modules cover some modern game systems, but the pinned feature gates and UI modules do not establish full 15.40 behavior.
- The official 15.40 update notes establish new areas/quests and Gem Atelier changes. They do not publish exact item IDs, data schema changes or packet formats. Client UI work and server rules may be needed; the wire impact is unknown.

## Canary findings

- `src/core.hpp` sets `CLIENT_VERSION` to 1525.
- `src/server/network/protocol/protocol_profile.cpp` defines and resolves runtime protocol profiles. `resolveByClientVersion`, `resolveAccountLoginLayout` and `resolveGameLoginLayout` bind a numeric version to known profiles/layouts. Pinned profiles do not establish version 1540.
- `src/server/network/protocol/protocollogin.cpp` resolves account-login layout/profile and rejects unsupported or disallowed profiles. `src/server/network/protocol/protocolgame.cpp`, `ProtocolGame::login`, resolves game-login behavior and performs profile-dependent game handling.
- Canary’s transport/profile separation and feature flags are reusable architecture. The server still needs verified 15.40 login and game contracts before adding a 1540 profile.
- Item definitions and classifications are maintained in the item engine/data pack; protocol serializers read `Item::items` and profile-gate selected fields. Creature and outfit serialization uses `AddOutfit` and related functions in `protocolgame.cpp`; map/world loading runs through `Map::loadMap` and IO/map code. These systems are reusable foundations, not proof that 15.40 content/data is present.
- The 15.25 global datapack does not become a 15.40 world through protocol support alone. Any desired 15.40 regions, items, creatures and mechanics need project-owned data/implementation or a separately established lawful source.

## Work classification and rough effort

The ranges below are planning estimates for one experienced C++/Lua engineer, after the required behavior is evidenced. They are not commitments; missing protocol specifications can invalidate them.

### A. Straightforward changes (low effort, not sufficient for compatibility)

| Area | Rough estimate | Why |
| --- | --- | --- |
| Local-only asset path projection and a file-existence/catalog check | 1–3 days | The modern catalog categories resemble those OTClient already reads. A read-only projection can preserve the original install, but Windows links and all referenced files need validation. |
| Add a separately selectable 1540 client profile/version entry after protocol values are known | 1–3 days | The client has central supported-version and client/protocol tables. This only allows a tested profile to be selected; it does not implement the profile. |
| Record a versioned evidence matrix and regression checklist | 2–5 days | This is documentation/test planning and can be done without protocol changes. |

### B. Significant engineering work

| Area | Rough estimate | Why |
| --- | --- | --- |
| Modern 15.40 assets: catalog, appearances, static data and sprite loader validation/adaptation | 1–4 weeks if schemas match; longer if they do not | Catalog metadata looks familiar, but binary parsing and asset rendering have not been tested. |
| Client/server login and connection profile | 4–12+ weeks | Exact login, version, transport, handshake and authentication differences are unknown. Both sides must agree and be tested. |
| Game message serialization and state updates | 4–16+ weeks | Many client parsers and server serializers may need coordinated, feature-gated changes. The actual change list is unavailable. |
| Items, creatures, outfits and 15.40 game systems | 4–16+ weeks plus content work | Protocol structs, appearance data, server rules and UI may all interact; exact differences and data rights are unknown. |
| World/map/content parity | Several weeks to months | The new 15.40 areas/content require data and mechanics. Existing Canary map loading is reusable, but 15.40 world data is not established in the pinned project. |

### C. Unknowns and blockers

- Exact numeric protocol version/build identity for installed `15.40.caad4a` and whether it differs from its user-facing client version.
- Exact account login, challenge, authentication, game connection and transport behavior for that build.
- Which 15.25-to-15.40 game messages changed and the exact layouts for those changes.
- Whether 15.40 `appearances.dat`, `staticdata.dat`, proficiency JSON and sprite sheets parse with pinned OTClient’s protobuf and sprite implementations.
- Exact item/creature/outfit definitions and the 15.40 implementation of Gem Atelier and other changed game systems.
- The permitted use of official client assets in a third-party client remains a licensing question. This is an ongoing risk to reassess before distribution or commercial launch; it did not prevent this metadata-only investigation.
- End-to-end 15.40 login remains blocked by the client’s version gate and lack of an evidenced protocol profile. No test was attempted.

## Local test plan and safeguards

The current findings are sufficient to plan an asset-only experiment, not to claim compatibility. If proceeding with local asset use is permitted under applicable terms:

1. Keep the original Tibia installation read-only.
2. Put any OTClient local configuration and read-only path projection under the ignored `.local-development/` folder (or another untracked location outside the repository). Do not store official asset copies there.
3. Project, rather than copy, the catalog, checksum and catalog-referenced asset files from the installed package into the OTClient version path. Because file entries are relative to the version directory, the projection needs to make each referenced file visible at the location OTClient expects; a link-based overlay may be required. Verify the links point into the official install and do not write there.
4. First run a metadata/file-existence check. Then, only after a reviewed, isolated asset test change enables loading version 1540 without claiming protocol support, check appearance/static data load and renderer stability offline.
5. Keep login/network tests separate. Use Canary, localhost and generated development accounts only after a 1540 protocol contract exists.

Current code cannot select 1540, so steps 3–4 were **not performed**. No local configuration or projection was created by this stage.

## Recommended order

1. Review this report and the updated compatibility assessment.
2. Decide whether the local-only, read-only asset projection is acceptable under the applicable license terms. This decision is needed before creating a projection, not before continuing source research.
3. If allowed, make a narrow asset-loader test on a separate branch/worktree. Test file discovery and binary parsing independently from networking. Do not alter upstream pins.
4. Obtain primary public documentation or explicitly authorized test specifications for 15.40 login and protocol behavior. No speculative packet work.
5. Build a complete 15.25 baseline with permitted data and local accounts, then implement one proven 15.40 protocol slice at a time with tests.
6. Add 15.40 server data/gameplay and UI only from documented, project-owned specifications. Defer Ronin/USDC/NFT work.

## Sources and evidence

- Pinned Canary: [source at `d99693e`](https://github.com/opentibiabr/canary/tree/d99693e981e623be80d7c09e14316f11aec02e33), particularly `src/core.hpp`, `src/server/network/protocol/protocol_profile.cpp`, `protocollogin.cpp`, `protocolgame.cpp`, `src/items/`, `src/creatures/`, `src/map/` and the Global datapack.
- Pinned OTClient: [source at `bce8cd2`](https://github.com/opentibiabr/otclient/tree/bce8cd213cf2e309137f3be5d4431a562626971c), particularly `modules/gamelib/game.lua`, `modules/game_features/features.lua`, `modules/gamelib/protocollogin.lua`, `modules/game_things/things.lua`, `modules/client_assets/client_assets.lua`, `src/client/game.cpp`, `thingtypemanager.cpp`, `spriteappearances.cpp` and `protocolgame.cpp`.
- Pinned OTClient asset layout guidance: [client asset auto-install](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/docs/client-assets-auto-install.md) and [things data README](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/data/things/README.md).
- Official 15.40 release notes: [Winter Update 2026](https://www.tibia.com/news/?id=9067&subtopic=newsarchive). These notes describe content/UI changes, not packet layouts.
- Local evidence: read-only version/manifest/catalog metadata under `%LOCALAPPDATA%\Tibia\packages\Tibia`; no asset payloads were examined or retained in the repository.

