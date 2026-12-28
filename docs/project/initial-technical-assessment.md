# TibiaR-OTS: initial technical assessment

**Prepared:** 2026-12-29  
**Purpose:** Establish a safe, evidence-based starting point for development toward the stated Global Tibia 15.40 target. This is a planning document, not a protocol specification.

## Summary

- The existing GitHub repository is public and currently contains one commit on `main` (commit `aca2a2a851097fba2046fc5ab1fb17cf0c6e519f`, “Initial commit”) and one tracked file, `.gitattributes`.
- OpenTibiaBR Canary documents itself as a 15.25 server. OpenTibiaBR OTClient documents protocol support through 15.25. Neither upstream statement establishes support for 15.40.
- The recommended first engineering milestone is to make a reproducible 15.25 baseline with the exact upstream revisions pinned, then investigate 15.40 using official, legally obtained evidence before making protocol changes.
- No gameplay code, proprietary CipSoft code, or CipSoft assets were changed or copied.

## Existing TibiaR-OTS repository

| Check | Finding |
| --- | --- |
| Visibility | Public |
| Default branch | `main` |
| Branches visible | `main` only |
| Latest/only commit | `aca2a2a851097fba2046fc5ab1fb17cf0c6e519f` |
| Commit message | Initial commit |
| Tracked file structure | `.gitattributes` |
| Working tree | No local checkout was available in the workspace at assessment time |
| Development branch | `codex/project-foundation` created after the assessment; `main` remains unchanged |

Repository tree reported by GitHub:

```text
TibiaR-OTS/
└── .gitattributes
```

The connected GitHub integration now has sufficient access to create a development branch and write repository files. No push from a local Git checkout was needed for this foundation branch.

## Upstream project assessment

### Canary server

- Repository: [opentibiabr/canary](https://github.com/opentibiabr/canary)
- Default branch: `main`
- Current observed head: `d99693e981e623be80d7c09e14316f11aec02e33` (observed 2026-12-29)
- The README describes Canary as a C++20 and Lua server emulator and identifies its supported project baseline as **15.25**.
- The README says the repository contains the server core, datapacks, Lua scripts, database schema, build presets, tests, and development tooling.
- License file is GNU GPL version 2. The full upstream license must be retained and reviewed before distributing a derivative.
- Latest release metadata observed in the API response was v3.6.1; release assets are platform-specific. A release tag is not a substitute for selecting and recording a source commit.
- Canary is therefore a reasonable server foundation to evaluate for a 15.25 baseline, but this review does not verify a successful local build or runtime connection.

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

Keep upstream code identifiable and keep project documentation separate from upstream-owned code. A practical first layout is:

```text
TibiaR-OTS/
├── README.md
├── CONTRIBUTING.md
├── docs/
│   ├── getting-started.md
│   ├── architecture.md
│   ├── compatibility/
│   │   ├── baseline-15.25.md
│   │   └── target-15.40-evidence.md
│   ├── decisions/
│   └── roadmap.md
├── upstream/
│   ├── canary/       # pinned upstream checkout or documented submodule
│   └── otclient/     # pinned upstream checkout or documented submodule
├── project/
│   ├── server/       # project-owned additions, once approved
│   └── client/       # project-owned additions, once approved
├── tools/
└── .gitignore
```

For beginner-friendly maintenance, the initial setup should record each upstream URL, selected commit/tag, license, and update procedure in `docs/architecture.md`. A Git submodule keeps upstream history separate and makes the chosen revision explicit, but adds a few Git commands to learn. A fork is simpler for editing upstream files, but requires careful attribution and upstream merge tracking. Decide this before importing full upstream trees.

Do not put licensed upstream source in the main repository without choosing how it will be tracked and documenting the license obligations. Do not add proprietary Tibia client assets.

## Beginner-friendly development roadmap

### Stage 0 — Repository foundation
- Open or create a real local checkout of TibiaR-OTS and confirm its remote, branch, clean status, and commit history.
- Create a separate branch for foundation work.
- Add a plain-language README, contribution notes, documentation folders, and a clear upstream tracking method.
- Keep the current initial commit intact.

**Done when:** the repository can be opened locally, its status is understood, and the two upstream revisions and licenses are recorded.

### Stage 1 — Reproducible 15.25 baseline
- Pin Canary and OTClient to specific revisions.
- Follow each upstream’s current build instructions and prerequisites.
- Build each project and run the smallest local connection test using authorized assets and a local test account.
- Record exact commands, versions, results, and any blockers.

**Done when:** another developer can repeat the baseline setup from the documentation.

### Stage 2 — 15.40 evidence and gap analysis
- Collect authorized official documentation for 15.40 and compare it with 15.25.
- Fill the compatibility matrix with links/evidence and confidence labels.
- Separate protocol facts from game-data/content changes.
- Estimate affected client/server areas only after the matrix is reviewed.

**Done when:** every claimed 15.40 requirement has evidence or is clearly marked unknown.

### Stage 3 — Small, isolated compatibility experiments
- Choose one evidence-backed difference at a time.
- Implement only after the assessment is reviewed.
- Add focused tests and preserve a working 15.25 path where practical.
- Review changes and explain them before committing.

**Done when:** each change has a verified test result and a clear rollback path.

### Stage 4 — Content and gameplay development
- Define original project mechanics and content from project-authored specifications.
- Add content in small reviewable steps.
- Keep proprietary CipSoft code and assets out of the project.
- Defer Ronin, USDC, NFTs, and blockchain work until explicitly scheduled later.

### Stage 5 — Release and operations
- Add repeatable builds, backups, server configuration guidance, security review, and deployment procedures.
- Publish only after compatibility, licensing, and operational checks pass.

## Immediate next action

The `codex/project-foundation` branch is the reviewable first repository change. It adds this assessment, beginner setup guidance, and pinned upstream submodule references. No core gameplay code is included.


