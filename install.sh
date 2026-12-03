#!/usr/bin/env bash
# Reproduce the global Claude Code configuration described in README.md.
# Idempotent: settings.json and statusline-command.sh are backed up before sync.sh replaces them.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

info()  { printf '\033[38;5;71m==>\033[0m %s\n' "$1"; }
warn()  { printf '\033[38;5;178m warn\033[0m %s\n' "$1"; }
fail()  { printf '\033[38;5;203merror\033[0m %s\n' "$1" >&2; exit 1; }

case "$(uname -s)" in
  Darwin)               PLATFORM=macos ;;
  MINGW*|MSYS*|CYGWIN*) PLATFORM=windows ;;
  *)                    PLATFORM=linux ;;
esac

if [ "$PLATFORM" = windows ]; then
  CLAUDE_INSTALL_HINT="irm https://claude.ai/install.ps1 | iex   (in PowerShell)"
  JQ_INSTALL_HINT="winget install -e --id jqlang.jq"
else
  CLAUDE_INSTALL_HINT="curl -fsSL https://claude.ai/install.sh | bash"
  JQ_INSTALL_HINT="brew install jq"
fi

# ---------------------------------------------------------------- prerequisites

command -v claude >/dev/null || fail "claude not found. Install: $CLAUDE_INSTALL_HINT"
command -v node   >/dev/null || fail "node not found. Install Node 20+ (24.x recommended)."
command -v npx    >/dev/null || fail "npx not found (ships with npm)."
command -v jq     >/dev/null || fail "jq not found — needed for settings.json and the status line. $JQ_INSTALL_HINT"
command -v perl   >/dev/null || fail "perl not found — sync.sh uses it for the identity placeholders."

info "platform: $PLATFORM"
info "claude $(claude --version 2>/dev/null | head -1)"

mkdir -p "$CLAUDE_DIR/rules" "$CLAUDE_DIR/skills"

# -------------------------------------------------------------------- identity

IDENTITY_FILE="$CLAUDE_DIR/identity.env"
IDENTITY_PROMPTS=(
  "GIT_NAME|commit author name"
  "PERSONAL_EMAIL|personal commit email"
  "PERSONAL_GH|personal GitHub username"
  "WORK_ORG|employer or client name (blank if none)"
  "WORK_EMAIL|work commit email (blank if none)"
  "WORK_GH|work GitHub username (blank if none)"
)
if [ ! -f "$IDENTITY_FILE" ]; then
  if [ -t 0 ]; then
    info "your identity fills the {{...}} placeholders in the rules; it stays in $IDENTITY_FILE, never in the repo"
    for entry in "${IDENTITY_PROMPTS[@]}"; do
      read -r -p "  ${entry#*|}: " value
      [ -z "$value" ] || echo "${entry%%|*}=$value" >> "$IDENTITY_FILE"
    done
    [ -f "$IDENTITY_FILE" ] && chmod 600 "$IDENTITY_FILE"
  else
    warn "no $IDENTITY_FILE and no terminal to ask — write it (keys: GIT_NAME PERSONAL_EMAIL PERSONAL_GH WORK_ORG WORK_EMAIL WORK_GH), then: ./sync.sh import"
  fi
fi

bash "$REPO_DIR/sync.sh" import

# --------------------------------------------------------------------- plugins

info "adding marketplaces from settings.json"
for repo in $(jq -r '.extraKnownMarketplaces // {} | to_entries[] | .value.source.repo // empty' "$REPO_DIR/settings.json" | tr -d '\r'); do
  claude plugin marketplace add "$repo" >/dev/null 2>&1 || warn "marketplace already present or unreachable: $repo"
done

for plugin in $(jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true) | .key' "$REPO_DIR/settings.json" | tr -d '\r'); do
  if claude plugin install "$plugin" --scope user >/dev/null 2>&1; then
    info "installed plugin: $plugin"
  else
    warn "plugin install skipped or already present: $plugin"
  fi
done

# ------------------------------------------- un-namespaced skills (~/.agents/skills)

if [ "$PLATFORM" = windows ]; then
  info "windows: skipping agent-skills.txt — the caveman plugin provides these skills as caveman:<name>"
elif [ -f "$REPO_DIR/agent-skills.txt" ]; then
  for source in $(cut -d' ' -f1 "$REPO_DIR/agent-skills.txt" | tr -d '\r' | sort -u); do
    names="$(awk -v s="$source" '$1 == s { print $2 }' "$REPO_DIR/agent-skills.txt" | tr -d '\r' | paste -sd, -)"
    if npx -y skills add "$source" --skill "$names" -g -a claude-code -y >/dev/null 2>&1; then
      info "skills from $source: $names"
    else
      warn "could not install skills from $source ($names) — rerun: npx skills add $source -g -a claude-code"
    fi
  done
fi

# ------------------------------------------------- caveman layer (proxy + hooks)

if [ "${CAVEMAN_LAYER:-1}" = 1 ]; then
  if ! command -v caveman >/dev/null; then
    info "installing the caveman CLI (@caveman-ai/cli)"
    npm install -g @caveman-ai/cli >/dev/null 2>&1 || warn "npm install -g @caveman-ai/cli failed"
  fi
  if command -v caveman >/dev/null; then
    info "caveman setup for Claude Code (local proxy, hooks, caveman MCP)"
    caveman setup --yes --agents claude || warn "caveman setup failed — run it again by hand: caveman setup"
  fi
else
  info "CAVEMAN_LAYER=0 — skipping the caveman CLI layer"
fi

# --------------------------------------------------------------- graphify python

if command -v uv >/dev/null; then
  uv tool install graphifyy >/dev/null 2>&1 && info "installed graphify (uv tool graphifyy)" || warn "graphify already installed or uv failed"
else
  warn "uv not found — /graphify needs it: install uv, then: uv tool install graphifyy"
fi

# ------------------------------------------------------------------ MCP servers

add_mcp() {
  local name="$1"; shift
  if claude mcp get "$name" >/dev/null 2>&1; then
    info "mcp already configured: $name"
    return 0
  fi
  if claude mcp add "$@" >/dev/null 2>&1; then
    info "added mcp: $name"
  else
    warn "could not add mcp: $name"
  fi
}

if [ -n "${CONTEXT7_API_KEY:-}" ]; then
  add_mcp context7 --scope user --transport http context7 https://mcp.context7.com/mcp \
    --header "Authorization: Bearer ${CONTEXT7_API_KEY}"
else
  add_mcp context7 --scope user --transport http context7 https://mcp.context7.com/mcp
  warn "CONTEXT7_API_KEY not set — context7 added without a key (free tier). Run: npx ctx7@latest login"
fi

add_mcp playwright --scope user playwright -- npx -y @playwright/mcp@latest
add_mcp sequential-thinking --scope user sequential-thinking -- npx @modelcontextprotocol/server-sequential-thinking
add_mcp claude-design --scope user --transport http claude-design https://api.anthropic.com/v1/design/mcp
add_mcp rea --scope user rea -- npx -y rea-agents@6.7.0 mcp

MARKITDOWN_BIN="$(command -v markitdown-mcp 2>/dev/null || true)"
for candidate in "$HOME/.local/bin/markitdown-mcp" "$HOME/.local/bin/markitdown-mcp.exe"; do
  if [ -z "$MARKITDOWN_BIN" ] && [ -x "$candidate" ]; then
    MARKITDOWN_BIN="$candidate"
  fi
done

if [ -n "$MARKITDOWN_BIN" ]; then
  add_mcp markitdown --scope user markitdown -- "$MARKITDOWN_BIN"
else
  warn "markitdown-mcp not found (optional). Install it, then rerun: uv tool install markitdown-mcp"
fi

# ------------------------------------------------------------------------- done

cat <<'EOF'

Done. Three steps still need you:

  1. claude  ->  /login              authenticate the Claude account (also syncs claude.ai skills)
     then run "caveman login" if the caveman layer should report to Caveman Cloud (optional)
  2. npx ctx7@latest login           higher Context7 limits (or export CONTEXT7_API_KEY and rerun)
  3. claude  ->  /design-login       only if the claude-design MCP server is wanted

Verify:

  claude plugin list
  claude mcp list
  ls -l ~/.claude/rules ~/.claude/skills

EOF
