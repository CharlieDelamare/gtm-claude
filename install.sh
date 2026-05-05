#!/usr/bin/env bash
# Mews GTM Claude Code installer
# Installs Claude Code commands, MCP server config, and (optional) Databricks
# helpers for Mews GTM teammates. Safe to re-run.

set -eu
set -o pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
ok()   { printf '\033[1;32m[ok]\033[0m %s\n' "$*"; }

log "Mews GTM Claude installer"
log "Repo:       $REPO_DIR"
log "Claude dir: $CLAUDE_DIR"

# 1. Make sure the Claude config tree exists.
mkdir -p "$CLAUDE_DIR" "$COMMANDS_DIR"

# 2. Copy slash commands.
if compgen -G "$REPO_DIR/commands/*.md" > /dev/null; then
  cp "$REPO_DIR"/commands/*.md "$COMMANDS_DIR"/
  ok "Installed slash commands into $COMMANDS_DIR"
else
  warn "No slash commands found under $REPO_DIR/commands — skipping"
fi

# 3. Optional Databricks deps. We never want a missing pip / offline machine /
#    Databricks issue to kill the whole installer — print a warning and move on.
install_databricks() {
  local pip_cmd=""
  for c in "pip3" "pip" "python3 -m pip" "python -m pip"; do
    if $c --version >/dev/null 2>&1; then pip_cmd="$c"; break; fi
  done
  if [ -z "$pip_cmd" ]; then
    warn "pip not found — skipping Databricks dependency install."
    warn "If you need /databricks-* commands, install Python 3 and re-run this script."
    return 0
  fi

  log "Installing Databricks dependencies via: $pip_cmd"
  if ! $pip_cmd install --quiet --upgrade databricks-sql-connector; then
    warn "Databricks dependency install failed — continuing without it."
    warn "You can retry later with: $pip_cmd install databricks-sql-connector"
    return 0
  fi

  local py_cmd="python3"
  command -v "$py_cmd" >/dev/null 2>&1 || py_cmd="python"
  if $py_cmd -c "import databricks.sql" >/dev/null 2>&1; then
    ok "Databricks Python module imports cleanly."
  else
    warn "databricks.sql failed to import after install — Databricks commands may not work."
  fi
}
install_databricks

# 4. Merge our MCP server entries into ~/.claude/settings.json without
#    destroying anything the user already has there (theme, env, other MCP
#    servers, permissions, etc.).
update_settings() {
  local existing="{}"
  if [ -f "$SETTINGS_FILE" ]; then
    if python3 -c "import json,sys; json.load(open('$SETTINGS_FILE'))" >/dev/null 2>&1; then
      existing="$(cat "$SETTINGS_FILE")"
      cp "$SETTINGS_FILE" "$SETTINGS_FILE.bak.$(date +%Y%m%d%H%M%S)"
      ok "Backed up existing settings.json"
    else
      warn "Existing $SETTINGS_FILE is not valid JSON — leaving it alone and skipping settings update."
      warn "Fix or remove that file and re-run this script to pick up MCP servers."
      return 0
    fi
  fi

  python3 - "$SETTINGS_FILE" "$REPO_DIR" <<'PY'
import json, os, sys
settings_path, repo_dir = sys.argv[1], sys.argv[2]

if os.path.exists(settings_path):
    with open(settings_path) as f:
        data = json.load(f)
else:
    data = {}

mcp = data.setdefault("mcpServers", {})
mcp["mews-gtm-databricks"] = {
    "command": "python3",
    "args": [os.path.join(repo_dir, "mcp", "databricks_server.py")],
}
mcp["mews-gtm-salesforce"] = {
    "command": "python3",
    "args": [os.path.join(repo_dir, "mcp", "salesforce_server.py")],
}

env = data.setdefault("env", {})
# Only set repo pointer; leave any other user env values intact.
env["MEWS_GTM_REPO"] = repo_dir

os.makedirs(os.path.dirname(settings_path), exist_ok=True)
with open(settings_path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  ok "Merged Mews GTM MCP servers into $SETTINGS_FILE"
}
update_settings

cat <<'EOF'

==========================================================
  Install complete.

  Next steps
  ----------
  1. Quit and reopen Claude Code so it picks up the new
     commands and MCP servers.
  2. In Claude Code, type / and you should see Mews GTM
     commands such as /gtm-help and /account-brief.
  3. If a command needs Databricks or Salesforce, follow
     the prompts — Claude Code will ask you to authorize
     the MCP server the first time you use it.

  Need help? Ping #gtm-claude in Slack.
==========================================================
EOF
