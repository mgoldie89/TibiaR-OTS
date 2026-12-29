# Runtime test results

Tested on Windows on 2026-12-29 against the repository's existing PR branch and pinned upstream commits. These results describe the actual local environment, not a general compatibility guarantee.

## Passed

| Check | Result | Evidence |
| --- | --- | --- |
| Canary executable starts | Passed | Canary 3.6.1 reported startup and remained running as PID 10836 during verification. |
| Local MariaDB starts | Passed | MariaDB 11.4.14 reported ready on `127.0.0.1:3307`. |
| Canary database login | Passed | Canary logged `Database connection established!` using the dedicated `tibiarots_dev` database account. |
| Schema and migrations | Passed | Imported `upstream/canary/schema.sql`; database contained 48 tables and seven upstream sample player records. Canary ran its game migrations without a fatal error. |
| Map and world data | Passed | Canary downloaded its configured OpenTibiaBR `otservbr.otbm`, loaded scripts, prepared 3,931 world objects, and logged `OTServBR-Global server online!`. |
| Local-only listeners | Passed | Canary source setting `bindOnlyGlobalAddress = true` plus `ip = "127.0.0.1"` produced listeners on `127.0.0.1:7171`, `:7172`, `:7173`, and `:7174`. No wildcard listener remained after the corrected restart. |
| Local TCP reachability | Passed | A local TCP probe connected to each of Canary's four ports. This checks reachability only, not a successful OTClient protocol login. |
| OTClient executable starts | Passed | `otclient.exe` opened the Redemption login screen. |
| Installed Tibia version identified | Passed | Read-only metadata inspection of `%LOCALAPPDATA%\Tibia\packages\Tibia\package.json` reported `15.40.caad4a`. No installation files were changed. |
| Installed data compared with pinned OTClient | Incompatible as configured | Installed package is 15.40 modern catalog data. Pinned OTClient's supported client list ends at 1525; its login cannot use this package as 15.25. |
| Upstream pins | Passed | Canary remained `d99693e981e623be80d7c09e14316f11aec02e33`; OTClient remained `bce8cd213cf2e309137f3be5d4431a562626971c`. |

## Failed or blocked

| Check | Result | Evidence |
| --- | --- | --- |
| OTClient login to Canary | Not attempted | The install has 15.40 data, not the 15.25 profile supported by pinned OTClient. `init.lua` enables an asset downloader pointing at a community repository with unverified licensing; Login was not clicked, so no download or login request was triggered. Permission to reuse official assets in OTClient is also not established, so none were copied or loaded. |
| Test character enters the world | Not tested | This depends on a successful client login, which is blocked by missing client data. No local player account was used to claim otherwise. |
| 15.40 compatibility | Unknown | Canary's startup log reports 15.25, 10.x, and 8.6 protocol profiles. OTClient's configured profile list reaches 1525. No independent 15.40 protocol evidence is available in this runtime check. |

## Errors and warnings observed

- First startup attempt: Canary rejected the empty database password because the local Lua config line was missing quotes. The local ignored config was corrected; the next startup connected successfully.
- First successful startup used the template's `bindOnlyGlobalAddress = false`, which produced wildcard listeners. Source inspection showed the intended secure setting; the local config was changed to `true`, and the verified restart bound all listeners to loopback.
- Final successful startup log had no warning, error, or fatal lines. `canary.stderr.log` was empty.
- The Windows firewall showed an access prompt for Canary; no network access was granted. Canary is bound to loopback.
- OTClient's `otclient.log` was empty. The displayed login screen confirms the GUI launches; source inspection gives the exact pre-login asset blocker.
- The installed Tibia directory was read only. Its launcher executable has no Windows version resource; the installed game package metadata identifies version `15.40.caad4a`. The package includes a modern catalog and hashed data files, not the legacy `Tibia.dat`/`Tibia.spr` pair.
- The installed 15.40 data was not copied, unpacked, uploaded, modified, or used. The public [Tibia Service Agreement](https://www.tibia.com/support/agreement.php) did not establish permission to reuse those assets in a separate OTClient build.

## What this proves

The pinned Canary server can run on this PC with the upstream data pack, its schema, and a local MariaDB database. The server-side world and scripts loaded, and the server is reachable over localhost TCP. The pinned OTClient launches. It does **not** prove that OTClient has connected, authenticated, entered the world, or can communicate with Canary at 15.25. The installed Tibia package is 15.40 and cannot be used as a 15.25 profile; permission for reuse with OTClient is not established. Nothing here verifies 15.40 compatibility.
