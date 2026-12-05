# Tests for install.ps1 on Windows. Runs it against stub node, npx and claude
# commands that only log how they were called, so nothing is installed.
#
#   pwsh -NoProfile -File tests/install.test.ps1
#   powershell -NoProfile -File tests/install.test.ps1
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$installer = Join-Path $root 'install.ps1'
$shell = (Get-Process -Id $PID).Path
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("ccsr-test-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $work | Out-Null

$script:pass = 0
$script:fail = 0

function New-Stubs([string]$dir, [string]$nodeVersion, [bool]$withClaude = $true) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    Set-Content -Path (Join-Path $dir 'node.cmd') -Encoding ASCII -Value "@echo off`r`nif ""%1""==""--version"" echo $nodeVersion"
    Set-Content -Path (Join-Path $dir 'npx.cmd') -Encoding ASCII -Value "@echo off`r`necho npx %*>>""%CALLS%"""
    if ($withClaude) {
        Set-Content -Path (Join-Path $dir 'claude.cmd') -Encoding ASCII -Value "@echo off`r`nif ""%1""==""--version"" goto version`r`necho claude %*>>""%CALLS%""`r`nexit /b 0`r`n:version`r`necho 2.1.337 (Claude Code)"
    }
}

function Invoke-Installer([string]$stubs, [string[]]$arguments, [hashtable]$extraEnv = @{}) {
    $calls = Join-Path $work ("calls-" + [guid]::NewGuid() + '.txt')
    Set-Content -Path $calls -Value $null
    $saved = @{ PATH = $env:PATH; CALLS = $env:CALLS }
    foreach ($k in $extraEnv.Keys) { $saved[$k] = [Environment]::GetEnvironmentVariable($k) }
    try {
        $env:PATH = "$stubs;$env:SystemRoot\System32;$env:SystemRoot"
        $env:CALLS = $calls
        foreach ($k in $extraEnv.Keys) { [Environment]::SetEnvironmentVariable($k, $extraEnv[$k]) }
        $out = & $shell -NoProfile -ExecutionPolicy Bypass -File $installer @arguments 2>&1 | Out-String
        $code = $LASTEXITCODE
    }
    finally {
        foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
    }
    $logged = @(Get-Content $calls | Where-Object { $_ } | ForEach-Object { $_.Trim() })
    return @{ Out = $out; Code = $code; Calls = $logged }
}

function Check([string]$name, [bool]$ok, $result) {
    if ($ok) { $script:pass++; Write-Host "ok   $name" }
    else {
        $script:fail++
        Write-Host "FAIL $name" -ForegroundColor Red
        if ($result) {
            Write-Host "     exit: $($result.Code)"
            Write-Host "     calls: $($result.Calls -join ' | ')"
            Write-Host "     output:`n$($result.Out)"
        }
    }
}

try {
    $good = Join-Path $work 'good'; New-Stubs $good 'v22.11.0'
    $old = Join-Path $work 'old'; New-Stubs $old 'v18.16.1'
    $noClaude = Join-Path $work 'noclaude'; New-Stubs $noClaude 'v22.11.0' $false

    $r = Invoke-Installer $good @()
    Check 'default mode exits 0' ($r.Code -eq 0) $r
    Check 'default mode runs clipy setup claude' ($r.Calls -contains 'npx -y @clipy/cli@latest setup claude') $r
    Check 'default mode does not touch claude plugins itself' (-not ($r.Calls | Where-Object { $_ -like 'claude plugin*' })) $r
    Check 'default mode points to the app download' ($r.Out -match 'clipy\.online/download') $r

    $r = Invoke-Installer $good @('-NoPlugins')
    Check '-NoPlugins is passed to setup' ($r.Calls -contains 'npx -y @clipy/cli@latest setup claude --no-plugins') $r

    $r = Invoke-Installer $good @('-Local')
    Check '-Local exits 0' ($r.Code -eq 0) $r
    Check '-Local adds the marketplace' ($r.Calls -contains 'claude plugin marketplace add clipy-recorder/clipy') $r
    Check '-Local refreshes the marketplace' ($r.Calls -contains 'claude plugin marketplace update clipy') $r
    foreach ($p in 'clipy-record', 'record', 'watch') {
        Check "-Local installs $p" ($r.Calls -contains "claude plugin install $p@clipy") $r
    }
    Check '-Local never runs clipy setup (no sign-in)' (-not ($r.Calls | Where-Object { $_ -like '*setup claude*' })) $r
    Check '-Local points to Clipy Local docs' ($r.Out -match 'docs/clipy-local') $r

    $r = Invoke-Installer $good @() @{ CLIPY_LOCAL = '1' }
    Check 'CLIPY_LOCAL=1 acts like -Local' ($r.Calls -contains 'claude plugin install watch@clipy') $r

    $r = Invoke-Installer $good @('-Local', '-DryRun')
    Check '-DryRun prints commands' ($r.Out -match 'claude plugin install watch@clipy') $r
    Check '-DryRun runs nothing' ($r.Calls.Count -eq 0) $r

    $r = Invoke-Installer $good @() @{ CLIPY_CLI_VERSION = '0.21.0' }
    Check 'CLIPY_CLI_VERSION pins the CLI' ($r.Calls -contains 'npx -y @clipy/cli@0.21.0 setup claude') $r

    $r = Invoke-Installer $old @()
    Check 'old Node.js is refused' ($r.Code -ne 0 -and $r.Out -match '18\.17\.0 or later') $r
    Check 'old Node.js installs nothing' ($r.Calls.Count -eq 0) $r

    $r = Invoke-Installer $noClaude @()
    Check 'missing Claude Code is refused' ($r.Code -ne 0 -and $r.Out -match 'Claude Code was not found') $r

    $r = Invoke-Installer $good @('-Help')
    Check '-Help exits 0 and shows usage' ($r.Code -eq 0 -and $r.Out -match 'Usage: install.ps1') $r

    # `irm ... | iex` must run the installer and leave the caller's shell alive.
    $iexScript = Join-Path $work 'iex.ps1'
    Set-Content -Path $iexScript -Value "Get-Content -Raw '$installer' | Invoke-Expression`r`nWrite-Output 'SHELL-STILL-ALIVE'"
    $calls = Join-Path $work 'calls-iex.txt'; Set-Content -Path $calls -Value $null
    $savedPath = $env:PATH
    try {
        $env:PATH = "$good;$env:SystemRoot\System32;$env:SystemRoot"; $env:CALLS = $calls
        $out = & $shell -NoProfile -ExecutionPolicy Bypass -File $iexScript 2>&1 | Out-String
    }
    finally { $env:PATH = $savedPath }
    $logged = @(Get-Content $calls | Where-Object { $_ } | ForEach-Object { $_.Trim() })
    Check 'irm | iex runs setup' ($logged -contains 'npx -y @clipy/cli@latest setup claude') @{ Out = $out; Calls = $logged }
    Check 'irm | iex does not close the shell' ($out -match 'SHELL-STILL-ALIVE') @{ Out = $out; Calls = $logged }
}
finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host "$script:pass passed, $script:fail failed"
if ($script:fail -ne 0) { exit 1 }
