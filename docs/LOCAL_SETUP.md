# Local Windows setup

This guide describes the current local development setup for the pinned Canary and OTClient source. It is a private, single-PC development environment. It does not make the server public and it does not establish 15.40 support.

## Current result

- Canary 3.6.1 starts from the pinned submodule and stays running.
- MariaDB 11.4.14 is installed as a portable local copy under `%USERPROFILE%\Documents\Codex\TibiaR-OTS-runtime`; it is not a Windows service.
- MariaDB uses port `3307` and binds to `127.0.0.1`.
- Canary uses a separate database named `tibiarots_dev` and the dedicated MariaDB account `tibiarots_dev` at `127.0.0.1:3307`.
- Canary binds its login/status and game listeners to `127.0.0.1`. The verified ports are `7171`, `7172`, `7173`, and `7174`.
- Canary downloaded the map from its configured official OpenTibiaBR release and loaded the world and scripts.
- OTClient starts to its login screen. The installed official Tibia client is 15.40, while pinned OTClient only lists versions through 15.25; its data cannot be treated as the missing 15.25 data. Permission to reuse official Tibia data in OTClient is also not established. Nothing was copied from the installation.

## Folders and files

The Git repository stays in its current project folder. The portable database, credentials and runtime logs are stored separately:

```text
%USERPROFILE%\Documents\Codex\TibiaR-OTS-runtime\
  mariadb-11.4.14-winx64\    MariaDB program files
  mariadb-data\              Local database files
  mariadb-root.cnf            Random local MariaDB administrator password
  tibiarots-dev.cnf           Dedicated Canary database login
  canary.stdout.log           Canary startup and runtime messages
  canary.stderr.log           Canary error output
```

The real `upstream\canary\config.lua` is ignored by Canary's own Git rules. It contains the local database password and must stay uncommitted. The world map downloaded by Canary is also ignored. The database and log files are outside Git.

## Start and stop the server

Open PowerShell at the repository root (the folder containing `README.md`). In that window, run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\local\Start-LocalServer.ps1
```

The first command allows scripts in only that PowerShell window. The start script checks the local database login, starts MariaDB if it is not running, and starts Canary if needed. It does not rewrite `config.lua` or delete database files. Logs are written to the runtime folder above.

To stop the development server and database, open a second PowerShell window at the repository root and run:

```powershell
.\scripts\local\Stop-LocalServer.ps1
```

The stop script targets only the Canary executable in this repository and asks MariaDB to stop cleanly. It leaves the database intact. If the script reports an error, read the named log before trying again.

## One-time database setup already completed on this PC

The portable MariaDB ZIP came from the official MariaDB download service. Its SHA-256 was checked against the official download listing before extraction. A fresh data directory was initialized with a randomly generated root password. The password is stored only in the local `mariadb-root.cnf`; it is not written here or committed.

The upstream `upstream\canary\schema.sql` was imported into the new `tibiarots_dev` database. Canary applied its numbered data-pack migrations at first startup. The result contained 48 tables and the upstream schema's seven sample player rows. The sample `god/god` account is upstream seed data and was not used for a client login.

The local account has database-level privileges only on `tibiarots_dev`. It is not a production account. The server config keeps the schema's `passwordType = "sha1"`, database host `127.0.0.1`, and port `3307`.

### If setting this up on a fresh Windows PC

Download and extract the official [MariaDB 11.4 Windows ZIP release](https://mariadb.com/docs/server/server-management/install-and-upgrade-mariadb/installing-mariadb/binary-packages/installing-mariadb-windows-zip-packages). The tested 11.4.14 archive had SHA-256 `9d9b410eb7b65f6616f29d933d76ee90cf7af4ba179a2d437e0f09f5bf6650df`. In PowerShell at the repository root, initialize only a **new** local data folder:

```powershell
$runtime = Join-Path $env:USERPROFILE 'Documents\Codex\TibiaR-OTS-runtime'
$bin = Join-Path $runtime 'mariadb-11.4.14-winx64\bin'
$data = Join-Path $runtime 'mariadb-data'
if (Test-Path -LiteralPath $data) { throw 'Data already exists. Stop here; do not overwrite it.' }
New-Item -ItemType Directory -Path $data | Out-Null
$bytes = New-Object byte[] 36
[Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
$rootPassword = [Convert]::ToBase64String($bytes).Replace('+','X').Replace('/','Y').TrimEnd('=')
$ini = Join-Path $runtime 'my.ini.template'
@('[mysqld]','bind-address=127.0.0.1','port=3307',"datadir=$($data.Replace('\','/'))") | Set-Content -LiteralPath $ini -Encoding ascii
& (Join-Path $bin 'mariadb-install-db.exe') "--datadir=$data" '--port=3307' "--password=$rootPassword" "--config=$ini"
if ($LASTEXITCODE -ne 0) { throw 'MariaDB initialization failed.' }
@('[client]','user=root',"password=$rootPassword",'host=127.0.0.1','port=3307') |
  Set-Content -LiteralPath (Join-Path $runtime 'mariadb-root.cnf') -Encoding ascii
$rootPassword = $null
$bytes = $null
```

The script creates a private random root password and writes it only to a local option file. Start MariaDB:

```powershell
Start-Process -FilePath (Join-Path $bin 'mariadbd.exe') `
  -ArgumentList @("--defaults-file=$ini", "--datadir=$data", '--console') `
  -WindowStyle Hidden `
  -RedirectStandardOutput (Join-Path $runtime 'mariadb.stdout.log') `
  -RedirectStandardError (Join-Path $runtime 'mariadb.stderr.log')
```

Create the isolated application database and a random password for its dedicated user:

```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
$dbPassword = [Convert]::ToBase64String($bytes).Replace('+','X').Replace('/','Y').TrimEnd('=')
$sql = "CREATE DATABASE tibiarots_dev CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci; CREATE USER 'tibiarots_dev'@'127.0.0.1' IDENTIFIED BY '$dbPassword'; GRANT ALL PRIVILEGES ON tibiarots_dev.* TO 'tibiarots_dev'@'127.0.0.1'; FLUSH PRIVILEGES;"
& (Join-Path $bin 'mariadb.exe') "--defaults-extra-file=$(Join-Path $runtime 'mariadb-root.cnf')" --execute $sql
if ($LASTEXITCODE -ne 0) { throw 'Database or dedicated user creation failed.' }
@('[client]','user=tibiarots_dev',"password=$dbPassword",'host=127.0.0.1','port=3307','database=tibiarots_dev') |
  Set-Content -LiteralPath (Join-Path $runtime 'tibiarots-dev.cnf') -Encoding ascii
$dbPassword = $null
$bytes = $null
```

Import Canary's schema into that empty database:

```powershell
$schema = (Resolve-Path '.\upstream\canary\schema.sql').Path.Replace('\','/')
& (Join-Path $bin 'mariadb.exe') "--defaults-extra-file=$(Join-Path $runtime 'tibiarots-dev.cnf')" --execute "source $schema"
if ($LASTEXITCODE -ne 0) { throw 'Canary schema import failed.' }
```

Finally, copy `upstream\canary\config.lua.dist` to `upstream\canary\config.lua`, edit the settings below, and put the generated application password from `tibiarots-dev.cnf` into `mysqlPass`. Never commit `config.lua`. The start helper checks the localhost settings and database login before it starts Canary.

These initialization commands are for a fresh local database only. Do not use the template's `root/root` credentials. Never run initialization against an existing data folder or database.

Use Canary's `config.lua.dist` only as the template. Before first launch, make a private `config.lua` and set:

```lua
ip = "127.0.0.1"
bindOnlyGlobalAddress = true
loginProtocolPort = 7171
gameProtocolPort = 7172
statusProtocolPort = 7171
mysqlHost = "127.0.0.1"
mysqlUser = "tibiarots_dev"
mysqlPass = "<your private local database password>"
mysqlDatabase = "tibiarots_dev"
mysqlPort = 3307
```

Keep the config and password option files outside version control. Canary's source confirms that `bindOnlyGlobalAddress = true` binds listeners to the configured `ip`; with `127.0.0.1` this keeps them local. The normal template setting is `false`, which binds to all interfaces. Do not click an operating-system prompt that would allow public-network access.

## Map, scripts and data

The configured data pack is `upstream\canary\data-otservbr-global`; Canary also loads core scripts from `upstream\canary\data`. The configured world manifest is `data-otservbr-global\world\otservbr.world.json`. The map file `otservbr.otbm` was not present before startup, so Canary downloaded it from the OpenTibiaBR release URL already present in `config.lua.dist`. The log then reported `Prepared 3931 World objects` and `OTServBR-Global server online!`.

Canary ran its database and game migrations against this new development database. That changes only the disposable local development schema. Do not point this setup at an existing or production database.

## Client data and connection

The pinned client can be opened with:

```powershell
.\upstream\otclient\otclient.exe
```

Pinned OTClient's `modules/gamelib/game.lua` lists client version `1525` (15.25) as its newest supported profile. The C++ `Game::setClientVersion` check rejects values above the configured last-supported version, which the Lua list sets to `1525`; entering `1540` in a setting alone would not enable it. Its source uses two data layouts:

- For older versions below `1281`, `modules/client_assets/client_assets.lua` checks for `data/things/<version>/Tibia.dat` and `Tibia.spr`.
- For versions `1281` and later, the normal path expects `data/things/<version>/catalog-content.json`, `assets.json.sha256`, and the catalog-referenced files. The catalog must include usable appearances and static data. `modules/game_things/things.lua` loads those data. Sound files under `data/sounds/<version>/` are optional for login.

For the pinned 15.25 profile, the expected directory is `upstream/otclient/data/things/1525/`. OTClient's client-assets module checks that the catalog is valid and that files referenced by its required data entries exist. The login code checks loaded game things before sending credentials. The submodule's `data/things/README.md` documents the legacy `spr/dat` and modern catalog layouts.

The client asset helper is enabled by default in `upstream/otclient/init.lua` and names the community repository `dudantas/tibia-client` as an asset source. Its permission status is not established here. Clicking Login with assets missing may invoke that downloader before any login request, so do not use that source or click Login until its licensing is checked. This runtime test did not click Login or download assets.

### Read-only inspection of the installed Tibia client

The installed copy was inspected without launching or changing it. The launcher is under `%LOCALAPPDATA%\Tibia`; its top-level `Tibia.exe` is 1,545,168 bytes and has no Windows file-version resource, so that file alone does not identify the game version. The actual package metadata at `%LOCALAPPDATA%\Tibia\packages\Tibia\package.json` reports `15.40.caad4a`.

The installed data is in `%LOCALAPPDATA%\Tibia\packages\Tibia\assets`. The package has a 64-byte `assets.json.sha256` one directory above `assets\catalog-content.json` (1,063,442 bytes). The catalog is a 5,193-entry JSON array. Its appearances, static-data and proficiency entries each point to a file that exists in the official package. Hashed files include `appearances-…dat`, `staticdata-…dat`, and `proficiencies-…json`. No `Tibia.dat` or `Tibia.spr` file was found in the installed Tibia package. The modern catalog structure resembles the type of layout OTClient uses for client versions above 12.80, but the installed package is version 15.40, not the 15.25 data profile supported by this pinned OTClient. In addition, OTClient expects the catalog and manifest together under `data/things/<version>/`; the official package stores them at different levels. Similar file formats do not make the version or protocol compatible.

### Permission and next step

The [Tibia Service Agreement](https://www.tibia.com/support/agreement.php) describes access to the Tibia service and acceptance of its terms when downloading the client. I could not verify from the publicly available agreement that the client assets may be reused with a separate OTClient build. Therefore this project does not copy, point OTClient at, unpack, or otherwise reuse the installed assets. This is a permission question, not a claim that the files are technically unreadable.

To continue, either obtain written permission or a clear license that allows this use, or provide assets with a license that permits local OTClient testing. Keep any permitted data in a separate local development copy outside the Git repository. If the only available data is this 15.40 package, OTClient first needs independently verified 15.40 support; changing its version setting alone would not establish that support. Do not download unofficial asset packs or use real Tibia credentials.

Once legally usable client data matching a version actually supported by both projects is available, configure the login form for host `127.0.0.1`, login port `7171`, and that verified version. The current server log reports 15.25. This is not evidence of 15.40 compatibility.

## Safe reset and backups

No reset command is provided because deleting a database folder or dropping a database destroys data. To preserve a backup before any future reset, stop the server, then use MariaDB's dump tool with the local database credentials:

```powershell
$runtime = Join-Path $env:USERPROFILE 'Documents\Codex\TibiaR-OTS-runtime'
& (Join-Path $runtime 'mariadb-11.4.14-winx64\bin\mariadb-dump.exe') `
  "--defaults-extra-file=$(Join-Path $runtime 'tibiarots-dev.cnf')" `
  --databases tibiarots_dev `
  --result-file (Join-Path $runtime 'tibiarots_dev-backup.sql')
```

Do not remove `mariadb-data`, drop `tibiarots_dev`, or replace `config.lua` while the server is using it. If you want a fresh world later, first preserve the backup and confirm the exact local database to reset.

## Troubleshooting

- **Database connection refused:** make sure MariaDB is listening on `127.0.0.1:3307`, then check `mariadb.stderr.log`.
- **Canary says database credentials are missing or denied:** compare only the field names and port in the ignored `upstream\canary\config.lua` with the values above. Do not paste a password into chat or a Git file.
- **Map download or load fails:** inspect `canary.stdout.log` and `canary.stderr.log`; keep the exact failure for investigation. Do not replace the map with proprietary Tibia files.
- **Client says things are not loaded:** this is the current expected client blocker. Supply client data only when its license permits this use, then recheck the exact `things/1525` files required by the pinned client.
- **Client cannot connect after client data is installed:** use only `127.0.0.1:7171` and version `1525` for this baseline; capture the client and Canary logs before changing protocol behavior.
