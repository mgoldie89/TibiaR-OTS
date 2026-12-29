$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$runtimeRoot = Join-Path $env:USERPROFILE 'Documents\Codex\TibiaR-OTS-runtime'
$mariaRoot = Join-Path $runtimeRoot 'mariadb-11.4.14-winx64'
$mariaBin = Join-Path $mariaRoot 'bin'
$mariaServer = Join-Path $mariaBin 'mariadbd.exe'
$mariaClient = Join-Path $mariaBin 'mariadb.exe'
$rootCredentials = Join-Path $runtimeRoot 'mariadb-root.cnf'
$devCredentials = Join-Path $runtimeRoot 'tibiarots-dev.cnf'
$mariaConfig = Join-Path $runtimeRoot 'my.ini.template'
$mariaData = Join-Path $runtimeRoot 'mariadb-data'
$canaryRoot = Join-Path $repoRoot 'upstream\canary'
$canaryExe = Join-Path $canaryRoot 'canary.exe'
$canaryConfig = Join-Path $canaryRoot 'config.lua'

foreach ($required in @($mariaServer, $mariaClient, $rootCredentials, $devCredentials, $mariaConfig, $mariaData, $canaryExe, $canaryConfig)) {
    if (-not (Test-Path -LiteralPath $required)) {
        throw "Required local runtime file is missing: $required. Follow docs/LOCAL_SETUP.md first."
    }
}

function Test-LocalPort([int]$Port) {
    $client = [System.Net.Sockets.TcpClient]::new()
    try {
        $result = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
        if (-not $result.AsyncWaitHandle.WaitOne(1200)) { return $false }
        $client.EndConnect($result)
        return $client.Connected
    } catch {
        return $false
    } finally {
        $client.Dispose()
    }
}

if (-not (Test-LocalPort 3307)) {
    Start-Process -FilePath $mariaServer -ArgumentList @("--defaults-file=$mariaConfig", "--datadir=$mariaData", '--console') -WindowStyle Hidden -RedirectStandardOutput (Join-Path $runtimeRoot 'mariadb.stdout.log') -RedirectStandardError (Join-Path $runtimeRoot 'mariadb.stderr.log') | Out-Null
    $deadline = (Get-Date).AddSeconds(30)
    while (-not (Test-LocalPort 3307) -and (Get-Date) -lt $deadline) { Start-Sleep -Milliseconds 500 }
    if (-not (Test-LocalPort 3307)) { throw "MariaDB did not open localhost port 3307. Check $runtimeRoot\mariadb.stderr.log" }
}

& $mariaClient "--defaults-extra-file=$devCredentials" --batch --skip-column-names --execute 'SELECT 1;' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'The local development database login failed. Check the local database credentials file and MariaDB log.' }

$configText = Get-Content -LiteralPath $canaryConfig -Raw
if ($configText -notmatch '(?m)^ip\s*=\s*"127\.0\.0\.1"\s*$' -or $configText -notmatch '(?m)^bindOnlyGlobalAddress\s*=\s*true\s*$' -or $configText -notmatch '(?m)^mysqlPort\s*=\s*3307\s*$') {
    throw 'Canary config.lua is not set to the expected localhost development settings. Review docs/LOCAL_SETUP.md; this script will not rewrite the config.'
}

$existing = Get-Process -Name 'canary' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $canaryExe }
if (-not $existing) {
    $server = Start-Process -FilePath $canaryExe -WorkingDirectory $canaryRoot -PassThru -WindowStyle Hidden -RedirectStandardOutput (Join-Path $runtimeRoot 'canary.stdout.log') -RedirectStandardError (Join-Path $runtimeRoot 'canary.stderr.log')
    $deadline = (Get-Date).AddSeconds(90)
    while ((-not (Test-LocalPort 7171) -or -not (Test-LocalPort 7172)) -and -not $server.HasExited -and (Get-Date) -lt $deadline) { Start-Sleep -Seconds 1 }
    if ($server.HasExited) { throw "Canary exited during startup. Review $runtimeRoot\canary.stdout.log and canary.stderr.log" }
}

Write-Host 'Local MariaDB is reachable on 127.0.0.1:3307.'
Write-Host 'Canary is running on localhost (login/status 7171; game 7172, 7173 and 7174).'
Write-Host "Logs are outside the repository: $runtimeRoot"
Write-Host 'The client still needs legally usable client data before login can be tested.'
