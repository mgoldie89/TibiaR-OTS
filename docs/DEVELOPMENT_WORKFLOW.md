# Development workflow

These steps are for ordinary local work on the existing TibiaR-OTS checkout. They keep runtime output and passwords outside Git.

## Start a work session

1. Open the existing repository folder in Codex or your editor. Keep the current branch and the pinned submodules unchanged.
2. Open PowerShell at the folder containing `README.md`.
3. Start the local database and server:

   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\scripts\local\Start-LocalServer.ps1
   ```

4. Read `canary.stdout.log` in `%USERPROFILE%\Documents\Codex\TibiaR-OTS-runtime`. Look for `Database connection established!`, `Prepared ... World objects`, and `server online!`.
5. Start the client only when legally usable matching client data has been installed:

   ```powershell
   .\upstream\otclient\otclient.exe
   ```

   The current checkout launches the login screen but cannot log in without the required client data. Do not enter real Tibia credentials.

## Stop the local services

Open another PowerShell window at the repository root and run:

```powershell
.\scripts\local\Stop-LocalServer.ps1
```

This stops only the Canary executable from this checkout and requests a clean MariaDB shutdown. It does not remove the database, map, configuration, or logs.

## Change and check project files

- Make project documentation or project-owned script changes on the existing PR branch.
- Treat `upstream/canary` and `upstream/otclient` as pinned third-party sources. Do not edit their source or move their pins without an explicit project decision.
- Keep local config, credentials, database files, downloaded map, logs, and build output out of Git.
- Before asking for review, inspect `git status --short --branch`, `git diff --check`, and `git submodule status`.
- When investigating a runtime error, capture the relevant log lines and the exact command. Never paste a password or private config file into an issue or PR.

## Database and data safety

Use only the local `tibiarots_dev` database for development. The credentials live in `%USERPROFILE%\Documents\Codex\TibiaR-OTS-runtime`; do not copy them to the repository. Back up the database before a reset. There is no automatic reset command because deleting or replacing the database destroys local data.

## Current next step

Find or provide legally usable client data compatible with the pinned 15.25 client baseline. Verify its license and required file layout before using it. Then repeat the local login and character-entry checks and capture both client and server logs. Keep 15.40 research separate; do not change protocol values based on guesses.
