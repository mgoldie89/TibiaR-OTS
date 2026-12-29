$ErrorActionPreference = 'Stop'

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$runtimeRoot = Join-Path $env:USERPROFILE 'Documents\Codex\TibiaR-OTS-runtime'
$canaryExe = Join-Path $repoRoot 'upstream\canary\canary.exe'
$mariaAdmin = Join-Path $runtimeRoot 'mariadb-11.4.14-winx64\bin\mariadb-admin.exe'
$rootCredentials = Join-Path $runtimeRoot 'mariadb-root.cnf'

# Stop only the Canary process built in this repository.
$canaryProcesses = Get-Process -Name 'canary' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $canaryExe }
foreach ($process in $canaryProcesses) {
    Stop-Process -Id $process.Id
    try {
        Wait-Process -Id $process.Id -Timeout 20
    } catch {
        throw "Canary process $($process.Id) did not stop. MariaDB was left running to protect in-flight database work."
    }
    Write-Host "Stopped this repository's Canary process (PID $($process.Id))."
}

# Ask MariaDB to shut down cleanly. The database files are left untouched.
if ((Test-Path -LiteralPath $mariaAdmin) -and (Test-Path -LiteralPath $rootCredentials)) {
    & $mariaAdmin "--defaults-extra-file=$rootCredentials" shutdown
    if ($LASTEXITCODE -eq 0) {
        Write-Host 'Stopped the local MariaDB instance cleanly. Its database files were preserved.'
    } elseif ($LASTEXITCODE -ne 0) {
        Write-Warning "MariaDB did not confirm shutdown. Review $runtimeRoot\mariadb.stderr.log. No database files were deleted."
    }
}
