#!/usr/bin/env bash
# Claude Code Screen Recorder: one-command setup for macOS, Linux and WSL.
#
#   curl -fsSL https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.sh | bash
#
# What it does (nothing else):
#   default   runs `npx @clipy/cli setup claude`: signs you in to Clipy, installs
#             the Clipy skill, registers the Clipy MCP server and installs the
#             Record button, /record and /watch plugins in Claude Code.
#   --local   no account: adds the Clipy plugin marketplace to Claude Code and
#             installs the same three plugins, for use with Clipy Local.
#
# Re-running is safe. Read this file before you pipe it to bash; it is short.

set -euo pipefail

CLI_PACKAGE="@clipy/cli@${CLIPY_CLI_VERSION:-latest}"
MARKETPLACE_REPO="clipy-recorder/clipy"
MARKETPLACE_NAME="clipy"
PLUGINS=(clipy-record record watch)
MIN_NODE="18.17.0"

MODE="app"
WITH_PLUGINS=1
DRY_RUN=0

usage() {
  cat <<'EOF'
Claude Code Screen Recorder installer

Usage: install.sh [--local] [--no-plugins] [--dry-run] [--help]

  (no flags)    Set up with the Clipy app: sign in, skill, MCP server, plugins.
  --local       No account. Install the plugins only, for Clipy Local.
  --no-plugins  Skip the Record button, /record and /watch plugins.
  --dry-run     Print the commands without running them.
  --help        Show this help.

Environment:
  CLIPY_CLI_VERSION  Version of @clipy/cli to run (default: latest).

Piping to bash? Pass flags after `bash -s --`, for example:
  curl -fsSL <url>/install.sh | bash -s -- --local
EOF
}

for arg in "$@"; do
  case "$arg" in
    --local) MODE="local" ;;
    --no-plugins) WITH_PLUGINS=0 ;;
    --dry-run) DRY_RUN=1 ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -t 1 ]; then
  BOLD=$'\033[1m'; DIM=$'\033[2m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'; RESET=$'\033[0m'
else
  BOLD=""; DIM=""; GREEN=""; YELLOW=""; RED=""; RESET=""
fi

say()  { printf '%s\n' "$*"; }
step() { printf '\n%s==>%s %s%s%s\n' "$GREEN" "$RESET" "$BOLD" "$*" "$RESET"; }
warn() { printf '%sWarning:%s %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die()  { printf '%sError:%s %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

# Run a command, or print it with --dry-run.
run() {
  printf '%s$ %s%s\n' "$DIM" "$*" "$RESET"
  [ "$DRY_RUN" -eq 1 ] && return 0
  "$@"
}

# Like run, but give the command the terminal as stdin. When this script is
# piped into bash, stdin is the script itself, and an interactive step (the
# Clipy sign-in) would read it instead of your keyboard.
run_interactive() {
  printf '%s$ %s%s\n' "$DIM" "$*" "$RESET"
  [ "$DRY_RUN" -eq 1 ] && return 0
  if [ ! -t 0 ] && { : </dev/tty; } 2>/dev/null; then
    "$@" </dev/tty
  else
    "$@"
  fi
}

# version_ge A B: true when version A >= version B (dotted numbers).
version_ge() {
  local IFS=.
  local -a a b
  read -r -a a <<<"${1#v}"
  read -r -a b <<<"${2#v}"
  local i
  for i in 0 1 2; do
    local x=${a[i]:-0} y=${b[i]:-0}
    x=${x%%[^0-9]*}; y=${y%%[^0-9]*}
    if ((10#${x:-0} > 10#${y:-0})); then return 0; fi
    if ((10#${x:-0} < 10#${y:-0})); then return 1; fi
  done
  return 0
}

detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)
      if grep -qi microsoft /proc/version 2>/dev/null; then echo "wsl"; else echo "linux"; fi ;;
    MINGW* | MSYS* | CYGWIN*) echo "windows" ;;
    *) echo "other" ;;
  esac
}

say "${BOLD}Claude Code Screen Recorder${RESET} ${DIM}(powered by Clipy, https://github.com/clipy-recorder/clipy)${RESET}"

OS="$(detect_os)"

step "Checking your system"
say "System: $OS"
case "$OS" in
  windows)
    warn "On Windows, the PowerShell installer is the better fit:"
    say  "  irm https://raw.githubusercontent.com/clipy-recorder/claude-code-screen-recorder/main/install.ps1 | iex"
    ;;
  linux | wsl)
    warn "Screen recording runs through the Clipy app for macOS and Windows."
    say  "  On $OS, /watch (YouTube, Loom, video files) works fully. The Record button and"
    say  "  /record need Claude Code on a Mac or Windows PC. See docs/troubleshooting.md."
    ;;
esac

if ! command -v node >/dev/null 2>&1; then
  die "Node.js $MIN_NODE or later is needed. Install it from https://nodejs.org (or: brew install node), then run this again."
fi
NODE_VERSION="$(node --version)"
if ! version_ge "$NODE_VERSION" "$MIN_NODE"; then
  die "Node.js $MIN_NODE or later is needed; you have $NODE_VERSION. Update it from https://nodejs.org, then run this again."
fi
say "Node.js: $NODE_VERSION"
command -v npx >/dev/null 2>&1 || die "npx was not found. It ships with Node.js; reinstall Node.js from https://nodejs.org."

if command -v claude >/dev/null 2>&1; then
  say "Claude Code: $(claude --version 2>/dev/null | head -n 1)"
else
  die "Claude Code was not found on your PATH. Install it first (https://code.claude.com/docs/en/setup), then run this again."
fi

install_plugins() {
  step "Adding the Clipy plugin marketplace to Claude Code"
  run claude plugin marketplace add "$MARKETPLACE_REPO"
  run claude plugin marketplace update "$MARKETPLACE_NAME"

  step "Installing the Record button, /record and /watch"
  local plugin
  for plugin in "${PLUGINS[@]}"; do
    run claude plugin install "$plugin@$MARKETPLACE_NAME"
  done
}

if [ "$MODE" = "app" ]; then
  step "Setting up Clipy for Claude Code"
  say "This signs you in to Clipy (a browser window opens), installs the Clipy skill,"
  say "registers the Clipy MCP server and installs the plugins. Re-running is safe."
  setup_args=(setup claude)
  [ "$WITH_PLUGINS" -eq 0 ] && setup_args+=(--no-plugins)
  run_interactive npx -y "$CLI_PACKAGE" "${setup_args[@]}"
else
  if [ "$WITH_PLUGINS" -eq 1 ]; then
    install_plugins
  else
    warn "--local with --no-plugins leaves nothing to install."
  fi
fi

step "Done"
if [ "$MODE" = "app" ]; then
  cat <<EOF
You also need the Clipy app open on your Mac or Windows PC:
  https://clipy.online/download   (free to start: 7-day trial, no card)
EOF
else
  cat <<EOF
You also need Clipy Local, the open-source desktop app, running on your Mac or PC.
No account needed. How to build and run it:
  https://clipy.online/docs/clipy-local
EOF
fi
cat <<EOF

Then restart Claude Code and try:
  ${BOLD}● Record with Clipy${RESET}                    the button above the prompt
  ${BOLD}/record fix the bug I'm about to show you${RESET}
  ${BOLD}/watch https://www.youtube.com/watch?v=<id> what are the setup steps?${RESET}

The first time, Clipy asks whether AI agents may start recordings. Allow it once.
Something not working? Run: npx -y $CLI_PACKAGE doctor
EOF
