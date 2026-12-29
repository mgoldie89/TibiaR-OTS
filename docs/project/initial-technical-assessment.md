# TibiaR-OTS: initial technical assessment

**Prepared:** 2026-12-29  
**Purpose:** Establish a safe, evidence-based starting point for development toward the stated Global Tibia 15.40 target. This is a planning document, not a protocol specification.

## Summary

- The original `main` branch remains at its initial commit `aca2a2a851097fba2046fc5ab1fb17cf0c6e519f`. The active `codex/project-foundation` branch adds the documentation and pinned upstream submodules.
- OpenTibiaBR Canary documents itself as a 15.25 server. OpenTibiaBR OTClient documents protocol support through 15.25. Neither upstream statement establishes support for 15.40.
- The recommended first engineering milestone is to make a reproducible 15.25 baseline with the exact upstream revisions pinned, then investigate 15.40 using official, legally obtained evidence before making protocol changes.
- No gameplay code, proprietary CipSoft code, or CipSoft assets were changed or copied.

## Existing TibiaR-OTS repository

| Check | Finding |
| --- | --- |
| Visibility | Public |
| Default branch | `main` |
| Branches observed | `main` and `codex/project-foundation` |
| Original `main` commit | `aca2a2a851097fba2046fc5ab1fb17cf0c6e519f` |
| Commit message | Initial commit |
| Initial tracked file | `.gitattributes` |
| Development branch status | `codex/project-foundation` is the head branch for open draft PR #1; `main` remains unchanged |
| Development branch | `codex/project-foundation` created after the assessment; `main` remains unchanged |

At the time of the initial assessment, before the foundation branch was added, the repository tree reported by GitHub was:

```text
TibiaR-OTS/
└── .gitattributes
```

The foundation branch is preserved and `main` remains unchanged. Stage 2 source findings and build verification are documented in [ARCHITECTURE.md](../ARCHITECTURE.md), [COMPATIBILITY_GAP.md](../COMPATIBILITY_GAP.md), [BUILD_GUIDE.md](../BUILD_GUIDE.md), and [TECHNICAL_ROADMAP.md](../TECHNICAL_ROADMAP.md).

## Upstream project assessment

### Canary server

- Repository: [opentibiabr/canary](https://github.com/opentibiabr/canary)
- Default branch: `main`
- Current observed head: `d99693e981e623be80d7c09e14316f11aec02e33` (observed 2026-12-29)
- The README describes Canary as a C++20 and Lua server emulator and identifies its supported project baseline as **15.25**.
- The README says the repository contains the server core, datapacks, Lua scripts, database schema, build presets, tests, and development tooling.
- License file is GNU GPL version 2. The full upstream license must be retained and reviewed before distributing a derivative.
- Latest release metadata observed in the API response was v3.6.1; release assets are platform-specific. A release tag is not a substitute for selecting and recording a source commit.
- Canary is therefore a reasonable server foundation to evaluate for a 15.25 baseline. Both pinned projects compiled in Windows Release mode; a runtime connection has not yet been verified.

### OTClient Redemption

- Repository: [opentibiabr/otclient](https://github.com/opentibiabr/otclient)
- Default branch: `main`
- Current observed head: `bce8cd213cf2e309137f3be5d4431a562626971c` (observed 2026-12-29)
- Its README describes a C++20/Lua client framework and lists support through **15.25** (including the 13.00–15.25 protocol range).
- License file identifies the MIT License. Keep the license and copyright notice with redistributed copies.
- This documented support aligns with Canary’s documented 15.25 baseline, but does not establish 15.40 support or prove compatibility with every feature/configuration at 15.25.

### Compatibility conclusion

**Documented baseline:** Canary 15.25 + OTClient support through 15.25.  
**15.40:** Not documented in the inspected upstream README claims. Treat it as unsupported/unverified until evidence shows otherwise. Do not advertise 15.40 compatibility based on version proximity.

These are statements about the inspected repositories and their documentation, not an independent protocol audit.

## What must be investigated for a 15.40 target

The version gap must be measured from primary, authorized sources. At minimum, create a 15.25-versus-15.40 evidence matrix for:

1. Client/server protocol negotiation and version identifiers.
2. Login and game-session message formats and any security or encryption changes.
3. Incoming and outgoing message types, fields, ordering, and feature negotiation.
4. Map, creature, item, outfit, effect, and UI data formats.
5. Asset and data-file requirements, using only assets the project is licensed to use.
6. Server-side game behavior and data changes that are required for the desired target.
7. Client implementation coverage and configuration required for each verified feature.
8. End-to-end tests showing that the chosen client and server revisions interoperate.

Do not fill in this matrix from guesses, private client files, or copied proprietary materials. If official protocol documentation is unavailable, label each point unknown and seek lawful documentation or independent review before implementation. A 15.40 client connection may require coordinated server and client changes; the scope cannot be estimated reliably until the evidence matrix exists.

## Suggested repository structure

The foundation branch now has the following top-level structure. The upstream directories are submodule working trees, populated by `git submodule update --init --recursive`.

```text
TibiaR-OTS/
├── AGENTS.md
├── README.md
├── .gitmodules
├── docs/
│   ├── ARCHITECTURE.md
│   ├── BUILD_GUIDE.md
│   ├── COMPATIBILITY_GAP.md
│   ├── TECHNICAL_ROADMAP.md
│   └── project/
│       └── initial-technical-assessment.md
└── upstream/
    ├── canary/       # pinned upstream submodule
    └── otclient/     # pinned upstream submodule
```

Project-owned game code and data should be added in clearly named folders only after the compatibility and architecture review. Do not place licensed upstream source into ordinary project folders or add proprietary Tibia client assets.
## Beginner-friendly development roadmap

The initial roadmap below has been superseded by the source-based and build-aware [technical roadmap](../TECHNICAL_ROADMAP.md). That document records the successful Windows Release builds and the next recommended stage. The current compatibility evidence and unknowns are in [COMPATIBILITY_GAP.md](../COMPATIBILITY_GAP.md).
## Current status after Stage 2 investigation

The `codex/project-foundation` branch contains the assessment, beginner setup guidance, pinned submodules, source architecture review, compatibility gap, Windows build guide, technical roadmap, and root agent instructions. Both submodules were fetched recursively and their checked-out commit IDs matched the pins. `origin/main` remains at the original initial commit. No core gameplay code was added. Both projects compiled in Windows Release mode; no database-backed runtime or 15.25 connection test was run. See [BUILD_GUIDE.md](../BUILD_GUIDE.md).

