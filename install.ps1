# Claude Code Screen Recorder: one-command setup for Windows (PowerShell 5.1 or 7+).
#
#   irm https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.ps1 | iex
#
# With options (no account, plugins only):
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.ps1))) -Local
#
# What it does (nothing else):
#   default   runs `npx @clipy/cli setup claude`: signs you in to Clipy, installs
#             the Clipy skill, registers the Clipy MCP server and installs the
#             Record button, /record and /watch plugins in Claude Code.
#   -Local    no account: adds the Clipy plugin marketplace to Claude Code and
#             installs the same three plugins, for use with Clipy Local.
#
# Re-running is safe. Read this file before you run it; it is short.

param(
    [switch]$Local,
    [switch]$NoPlugins,
    [switch]$DryRun,
    [switch]$Help
)

function Install-ClaudeCodeScreenRecorder {
    param([bool]$Local, [bool]$NoPlugins, [bool]$DryRun, [bool]$Help)

    $ErrorActionPreference = 'Stop'

    $cliVersion = if ($env:CLIPY_CLI_VERSION) { $env:CLIPY_CLI_VERSION } else { 'latest' }
    $cliPackage = "@clipy/cli@$cliVersion"
    $marketplaceRepo = 'clipy-recorder/clipy'
    $marketplaceName = 'clipy'
    $plugins = @('clipy-record', 'record', 'watch')
    $minNode = [version]'18.17.0'

    if ($env:CLIPY_LOCAL -eq '1') { $Local = $true }

    if ($Help) {
        Write-Host @'
Claude Code Screen Recorder installer

Usage: install.ps1 [-Local] [-NoPlugins] [-DryRun] [-Help]

  (no options)  Set up with the Clipy app: sign in, skill, MCP server, plugins.
  -Local        No account. Install the plugins only, for Clipy Local.
  -NoPlugins    Skip the Record button, /record and /watch plugins.
  -DryRun       Print the commands without running them.
  -Help         Show this help.

Environment:
  CLIPY_CLI_VERSION  Version of @clipy/cli to run (default: latest).
  CLIPY_LOCAL=1      Same as -Local (handy with `irm ... | iex`).
'@
        return 0
    }

    function Step([string]$text) { Write-Host ''; Write-Host "==> $text" -ForegroundColor Green }
    function Warn([string]$text) { Write-Host "Warning: $text" -ForegroundColor Yellow }
    function Fail([string]$text) { Write-Host "Error: $text" -ForegroundColor Red }

    # Run a native command, or print it with -DryRun. Returns its exit code.
    # Start-Process -NoNewWindow gives the command this console as-is, so the
    # interactive Clipy sign-in can prompt and open the browser.
    function Run([string]$exe, [string[]]$arguments) {
        Write-Host "> $exe $($arguments -join ' ')" -ForegroundColor DarkGray
        if ($DryRun) { return 0 }
        $path = (Get-Command $exe -CommandType Application | Select-Object -First 1).Source
        $process = Start-Process -FilePath $path -ArgumentList $arguments -NoNewWindow -Wait -PassThru
        return $process.ExitCode
    }

    Write-Host 'Claude Code Screen Recorder ' -NoNewline
    Write-Host '(powered by Clipy, https://github.com/clipy-recorder/clipy)' -ForegroundColor DarkGray

    Step 'Checking your system'

    if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
        Fail "Node.js $minNode or later is needed. Install it from https://nodejs.org (or: winget install OpenJS.NodeJS.LTS), then run this again."
        return 1
    }
    $nodeRaw = (& node --version | Select-Object -First 1).Trim()
    $nodeClean = ($nodeRaw -replace '^v', '') -replace '[^0-9.].*$', ''
    $nodeVersion = $null
    if (-not [version]::TryParse($nodeClean, [ref]$nodeVersion) -or $nodeVersion -lt $minNode) {
        Fail "Node.js $minNode or later is needed; you have $nodeRaw. Update it from https://nodejs.org, then run this again."
        return 1
    }
    Write-Host "Node.js: $nodeRaw"

    if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
        Fail 'npx was not found. It ships with Node.js; reinstall Node.js from https://nodejs.org.'
        return 1
    }

    if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
        Fail 'Claude Code was not found on your PATH. Install it first (https://code.claude.com/docs/en/setup), then run this again.'
        return 1
    }
    Write-Host "Claude Code: $((& claude --version | Select-Object -First 1))"

    if (-not $Local) {
        Step 'Setting up Clipy for Claude Code'
        Write-Host 'This signs you in to Clipy (a browser window opens), installs the Clipy skill,'
        Write-Host 'registers the Clipy MCP server and installs the plugins. Re-running is safe.'
        $setupArgs = @('-y', $cliPackage, 'setup', 'claude')
        if ($NoPlugins) { $setupArgs += '--no-plugins' }
        $code = Run 'npx' $setupArgs
        if ($code -ne 0) { Fail "Clipy setup exited with code $code. Run: npx -y $cliPackage doctor"; return $code }
    }
    elseif ($NoPlugins) {
        Warn '-Local with -NoPlugins leaves nothing to install.'
    }
    else {
        Step 'Adding the Clipy plugin marketplace to Claude Code'
        foreach ($cmd in @(@('plugin', 'marketplace', 'add', $marketplaceRepo), @('plugin', 'marketplace', 'update', $marketplaceName))) {
            $code = Run 'claude' $cmd
            if ($code -ne 0) { Fail "claude $($cmd -join ' ') exited with code $code."; return $code }
        }
        Step 'Installing the Record button, /record and /watch'
        foreach ($plugin in $plugins) {
            $code = Run 'claude' @('plugin', 'install', "$plugin@$marketplaceName")
            if ($code -ne 0) { Fail "Installing $plugin exited with code $code."; return $code }
        }
    }

    Step 'Done'
    if ($Local) {
        Write-Host 'You also need Clipy Local, the open-source desktop app, running on your PC.'
        Write-Host 'No account needed. How to build and run it:'
        Write-Host '  https://clipy.online/docs/clipy-local'
    }
    else {
        Write-Host 'You also need the Clipy app open on your PC:'
        Write-Host '  https://clipy.online/download   (free to start: 7-day trial, no card)'
    }
    Write-Host ''
    Write-Host 'Then restart Claude Code and try:'
    Write-Host '  Record with Clipy                      the button above the prompt'
    Write-Host "  /record fix the bug I'm about to show you"
    Write-Host '  /watch https://www.youtube.com/watch?v=<id> what are the setup steps?'
    Write-Host ''
    Write-Host 'The first time, Clipy asks whether AI agents may start recordings. Allow it once.'
    Write-Host "Something not working? Run: npx -y $cliPackage doctor"
    return 0
}

# A function and `return`, never `exit`: under `irm | iex`, exit would close your PowerShell window.
$installExitCode = Install-ClaudeCodeScreenRecorder -Local $Local.IsPresent -NoPlugins $NoPlugins.IsPresent -DryRun $DryRun.IsPresent -Help $Help.IsPresent

# Report the result as the exit code only when this file was run as a script
# (powershell -File install.ps1, or .\install.ps1). Code that came through
# `irm | iex` or [scriptblock]::Create has no file, and a dot-sourced file
# shares your session: neither may call exit.
$ranFromFile = [bool]${function:Install-ClaudeCodeScreenRecorder}.File
if ($ranFromFile -and $MyInvocation.InvocationName -ne '.') {
    exit $installExitCode
}
