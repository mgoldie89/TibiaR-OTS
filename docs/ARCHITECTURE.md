# TibiaR-OTS architecture

## Scope and evidence

This describes the actual upstreams pinned by TibiaR-OTS at Canary `d99693e981e623be80d7c09e14316f11aec02e33` and OTClient `bce8cd213cf2e309137f3be5d4431a562626971c`. “Verified” means the statement is visible in those source trees or their pinned documentation.

The high-level shape is:

```text
Desktop OTClient
  ├─ Lua/OTUI interface and modules
  ├─ C++ game, rendering, networking and protocol code
  └─ TCP game connection ─────────────────┐
                                           ▼
Canary server                          Game world
  ├─ C++ protocol, game systems, storage, maps
  ├─ Lua scripts and data packs
  └─ MariaDB/MySQL database
```

The client displays input and server messages. The server owns the authoritative game state: character state, combat outcomes, inventory changes, world actions and persistence. Client-side display or input must not be trusted as the final result of a game action.

## Server: Canary

**Verified:** Canary uses C++20 for the server engine and Lua for scripts and data-pack behavior. The root README describes the repository as containing the server core, data packs, scripts, database schema, build presets and tests.

Major areas in the pinned source:

- `src/canary_server.cpp`: application startup and service wiring.
- `src/server/`: listeners, sessions and network protocols.
- `src/server/network/protocol/`: account login, game login, game messages and transport profiles.
- `src/game/`, `src/world/`, `src/map/`: world and game orchestration.
- `src/creatures/`, `src/items/`: player, monster, combat and item engine behavior.
- `src/io/`, `src/account/`, `src/database/`: persistence and database access.
- `src/lua/`: Lua engine and bindings into server systems.
- `data-canary/` and `data-otservbr-global/`: separate data packs. The configured default is the Global data pack.

Content is split between engine code and data. For example, Lua spell and monster definitions live in the Global data pack, while combat and creature systems live in C++. Item metadata is under `data/items/`; world manifests and map files are under `data-otservbr-global/world/`.

## Client: OTClient Redemption

**Verified:** OTClient uses C++20 and Lua. C++ implements the application, game state, rendering, networking and protocol parsing/encoding. Lua and OTUI modules provide much of the login flow and in-game interface.

Useful source locations:

- `src/client/game.{h,cpp}`: client game state and connection setup.
- `src/client/protocolgame.{h,cpp}`, `protocolgameparse.cpp`, `protocolgamesend.cpp`: game-session network handling.
- `modules/gamelib/protocollogin.lua`: login request construction and response handling.
- `modules/gamelib/game.lua`: supported client versions and protocol-version selection.
- `modules/game_features/features.lua`: version-conditioned client features.
- `modules/game_*/`: interface and game modules.
- `data/`: client UI resources and data layout. Versioned game data is expected under `data/things/<version>/` as described by the upstream asset documentation.

This repository is an alternative client framework. Its source tree does not itself prove that legally usable official Tibia assets for every version are included.

## Connection and protocol flow

**Verified:** OTClient’s Lua login module builds a login request and its C++ game protocol code opens and manages the game connection. Canary implements corresponding login and game protocol code in `src/server/network/protocol/`. Protocol details vary by version, so the client version and feature settings need to agree with the server’s supported profile.

Canary has a current 15.25 profile and older profiles. In the pinned source, `src/core.hpp` sets `CLIENT_VERSION` to 1525. The server’s game protocol checks the presented client version against that current constant for non-legacy connections. Exact login fields and packet layouts are intentionally not copied into this document; consult the upstream source at the pinned revision when implementing an evidence-backed change.

## Configuration and persistence

**Verified:** Canary’s `config.lua.dist` is the example server configuration. It selects a data pack and world, configures network ports, and contains database settings. The database implementation is in `src/database/`; `schema.sql` defines the starting schema and data-pack migration folders hold schema/data migrations. The project also has a key/value subsystem under `src/kv/`. Follow Canary’s own persistence guidance before adding tables.

OTClient has root `config.ini` and Lua initialization/configuration files. The selected server and client version can also be provided by login/server-list configuration. Keep project-owned client configuration separate from upstream edits.

## Build systems

**Verified:** Both projects use CMake, C++20 and vcpkg manifests. Their Windows CMake presets use Ninja and the MSVC compiler, and specify the v145 toolset. Canary also pins CMake, Ninja, Python and sccache in `.mise.toml` and includes a script to bootstrap vcpkg. See [BUILD_GUIDE.md](BUILD_GUIDE.md) for the Windows setup and the build attempt result.

## Future optional integrations

No blockchain or premium-currency feature is part of the current design. To keep future options open without adding complexity now:

- Keep game rules and balances server-authoritative.
- If a premium balance is ever introduced, keep it distinct from in-game gold and make all balance changes auditable.
- Treat any future payment, ownership or withdrawal system as an external integration with explicit server-side verification and replay-safe transaction records.
- Do not make the client the authority for currency, marketplace settlement or item ownership.

These are future design constraints, not implementation tasks for the initial game.

