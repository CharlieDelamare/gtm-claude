#!/usr/bin/env bash
# Mews GTM Claude Code installer
# Installs Claude Code commands, MCP server config, and Databricks helpers
# for Mews GTM teammates.

set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
COMMANDS_DIR="$CLAUDE_DIR/commands"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

echo "Installing Mews GTM Claude commands..."

# Copy slash commands into ~/.claude/commands
cp $REPO_DIR/commands/*.md $COMMANDS_DIR/

# Install Databricks Python deps used by /databricks-query etc.
pip install databricks-sql-connector

python -c "import databricks.sql"
echo "Databricks dependency OK"

# Write Claude Code settings with our MCP servers
cat > $SETTINGS_FILE <<EOF
{
  "mcpServers": {
    "databricks": {
      "command": "python",
      "args": ["$REPO_DIR/mcp/databricks_server.py"]
    },
    "salesforce": {
      "command": "python",
      "args": ["$REPO_DIR/mcp/salesforce_server.py"]
    }
  },
  "env": {
    "MEWS_GTM_REPO": "$REPO_DIR"
  }
}
EOF

echo "Done. Open Claude Code and try /gtm-help"
