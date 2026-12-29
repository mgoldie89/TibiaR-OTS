# Instructions for coding agents

These instructions apply to the TibiaR-OTS repository. When working inside an upstream submodule, also follow that upstream repository’s own instructions.

## Repository and upstream handling

- Preserve the existing Git history and use the current task branch for substantial work.
- Preserve the Canary and OTClient Git submodules and their pinned commits unless the user explicitly authorizes a pin or URL change.
- Do not remove, replace, vendor over, or rewrite submodule contents.
- Avoid modifying upstream code. If a necessary change is proven, keep it as small as possible, explain why, and document it before implementation.
- Keep project-owned additions in TibiaR-OTS docs/tools/project-owned folders rather than silently editing upstream files.

## Accuracy and evidence

- Never invent packet opcodes, protocol fields, item IDs, assets, mechanics, compatibility claims, or build results.
- Label uncertain technical findings as unknown and cite the source file, commit, or reliable public documentation used.
- Distinguish a documented claim from an independently tested result.
- Document important technical decisions in the relevant `docs/` file in plain language.

## Legal and asset boundaries

- Never copy proprietary CipSoft source code or assets into this repository.
- Retain upstream licenses and attribution when distributing upstream code.
- Use only assets and test data that the project is authorized to use.

## Game architecture

- Keep game state and game rules authoritative on the server. The client may request actions and display results; it must not decide final inventory, currency, combat or ownership outcomes.
- Do not introduce Ronin, USDC, NFTs, blockchain, payment, wallet, or withdrawal functionality during the initial server/client development phase.
- Treat any future external economy integration as a separately approved architecture task.

## Changes and verification

- Do not implement gameplay features before the technical foundation and compatibility evidence are reviewed.
- Before committing, explain the intended changes, inspect the diff, and run checks appropriate to the change. Do not claim a build passed unless the executable build completed successfully.
- Never push directly to `main` or merge a pull request unless the user explicitly asks.
- Preserve the user’s work and report blockers clearly in beginner-friendly language.

