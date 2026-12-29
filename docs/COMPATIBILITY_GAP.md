# 15.25 baseline and 15.40 compatibility gap

## Conclusion

**Verified:** The pinned Canary source and documentation are based on 15.25. The pinned OTClient README documents support through 15.25, and its supported-client list ends at 1525.

**Unknown:** This investigation found no reliable, public 15.40 wire-protocol specification or complete 15.40 compatibility matrix. It therefore cannot say which exact packets, assets, item attributes or mechanics changed after 15.25. No 15.40 support claim should be made.

The change from 15.25 to 15.40 cannot safely be handled by changing a version number. The server and client each contain version-sensitive protocol and feature logic, and game data/UI also may need coordinated updates. This is a reason to investigate first, not evidence that a particular protocol change exists.

## Status labels

- **Verified:** confirmed in a pinned source file or reliable public project documentation.
- **Likely:** a reasonable impact area based on the architecture, but the 15.40-specific difference has not been proved.
- **Unknown:** evidence is not sufficient to describe the 15.40 behavior or required change.

## Evidence from pinned projects

- Canary `src/core.hpp` defines `CLIENT_VERSION = 1525`. Its protocol profile registry and login/game protocol handlers are under `src/server/network/protocol/`. Some current-profile checks and version-specific gates are in `protocolgame.cpp`.
- Canary’s pinned README calls it a 15.25 server. Its `docs/systems/multiprotocol.md` describes profile-based handling for supported protocol contracts.
- OTClient’s pinned README lists support through 15.25. `modules/gamelib/game.lua` lists supported client versions through 1525. `modules/game_features/features.lua` enables features based on version. C++ parsing and sending are under `src/client/`.
- Public upstream documentation is useful evidence about what these projects claim. It does not establish behavior for Global Tibia 15.40.


Pinned upstream sources and documentation:

- [Canary 15.25 version constant](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/src/core.hpp)
- [Canary protocol profile registry](https://github.com/opentibiabr/canary/tree/d99693e981e623be80d7c09e14316f11aec02e33/src/server/network/protocol)
- [Canary multiprotocol documentation](https://github.com/opentibiabr/canary/blob/d99693e981e623be80d7c09e14316f11aec02e33/docs/systems/multiprotocol.md)
- [OTClient documented protocol support](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/README.md)
- [OTClient supported-version list](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/modules/gamelib/game.lua)
- [OTClient version feature gates](https://github.com/opentibiabr/otclient/blob/bce8cd213cf2e309137f3be5d4431a562626971c/modules/game_features/features.lua)
## Gap matrix

| Area | Status | What source confirms | What is still needed for 15.40 |
| --- | --- | --- | --- |
| Network protocol and packet handling | Verified baseline; 15.40 unknown | Both projects contain version-aware protocol code. Canary’s current version is 1525; OTClient’s list reaches 1525. | Authorized 15.40 contract evidence, then a field-by-field comparison of framing, messages and feature negotiation. |
| Client/server communication | Verified baseline; 15.40 unknown | The client and server have matching login/game protocol components. | End-to-end evidence for each changed 15.40 exchange and a compatible client configuration. |
| Login and authentication | Unknown delta | Both sides implement login handling and version-dependent login behavior. | Public/authorized evidence for any 15.40 login, session, encryption or authentication changes. Do not infer them from the version number. |
| Game features and mechanics | Unknown delta | Canary has C++ game systems and Lua data-pack scripts. The client has version-conditioned features and UI modules. | Official 15.40 feature descriptions and a determination of which behavior is server logic, client UI, or data. |
| Items and item attributes | Unknown delta | Canary item metadata and appearance data are in `data/items/`; item engine code is in `src/items/`. | Licensed 15.40 data/definitions and evidence of schema, attribute and appearance changes. Do not copy proprietary assets. |
| Monsters and creatures | Unknown delta | Global monster definitions are Lua under `data-otservbr-global/monster/`; engine behavior is under `src/creatures/`. | Verified 15.40 content/behavior requirements and legally usable data. |
| Spells and combat | Unknown delta | Spell definitions are in data-pack scripts; combat behavior is implemented in `src/creatures/combat/`. | Evidence of 15.40 spell/combat changes and tests for server-authoritative outcomes. |
| UI and client functionality | Verified support ends at 15.25; 15.40 unknown | OTClient modules under `modules/game_*/` and feature gates cover documented versions through 15.25. | Official descriptions or lawful test evidence for changed screens, actions, fields and visual/data requirements. |
| Maps and world data | Unknown delta | Canary uses world manifests and map files under `data-otservbr-global/world/`. | Determine whether the target requires map/world changes and ensure data is licensed for this project. |
| Assets and client data | Unknown delta | OTClient has versioned data layout and an asset setup guide. Canary references item appearance data. | A lawful 15.40-compatible asset source and a documented format/compatibility check. |
| Other systems (database, login service, deployment) | Unknown delta | Canary has a MariaDB/MySQL-backed database, schema and migrations; the repository also includes a separate Docker quickstart. | Determine any 15.40-specific persistence or service changes from evidence; do not add schema preemptively. |

## Biggest obstacles

1. **Evidence:** exact 15.40 protocol and data requirements are not established by the public sources reviewed.
2. **Legal assets and test fixtures:** visual and item compatibility may depend on versioned client data. We need a clearly lawful source and cannot bundle proprietary CipSoft assets.
3. **Cross-project coordination:** if evidence shows a wire-format difference, both OTClient serialization/parsing and Canary profile/serialization logic need matching changes.
4. **Build baseline:** both pinned projects compile in Windows Release mode with the verified Visual Studio 2026/MSVC v145, CMake and Ninja toolchain. A database-backed runtime and client/server connection have not yet been tested.

## How to close the unknowns

Use a traceable evidence record for each proposed difference: source URL or authorized test artifact, observed version, relevant pinned code locations, confidence, and a focused interoperability test. Mark the item unknown when no acceptable evidence exists. Do not copy exact packet details from undocumented or proprietary sources and do not make item IDs or mechanics up.

## Foundation recommendation

**Likely:** Canary and OTClient remain realistic foundations for a staged Open Tibia project. The source is modular and explicitly version-aware, and both document a common 15.25 baseline.

**Verified:** neither pinned project documents 15.40 support. A rewrite is not justified by the evidence currently available. The pinned Windows Release builds now pass; next verify the 15.25 client/server runtime connection, then compare authorized 15.40 requirements and estimate the changes. Reassess the foundation only if the evidence shows a major unsupported architectural requirement.

