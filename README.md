# gtm-claude

Mews GTM Claude Code commands, MCP servers, and helpers for the Sales/CS/RevOps teams.

This repo bundles:

- Slash commands that drop into `~/.claude/commands/` (e.g. `/gtm-help`, `/account-brief`).
- MCP servers for Databricks and Salesforce that Claude Code can call.
- An `install.sh` script that wires everything up.

## Installation (for Mews teammates)

You don't need to be a developer to install this. Follow the steps below in order.

**1. Sign in to GitHub from your terminal.** This is the one step that trips most people up — do it first.

```
gh auth login
```

Choose `GitHub.com`, then `HTTPS`, then `Login with a web browser`, and paste the one-time code into the page it opens.

**2. Clone and install.** Copy and paste the whole block below into your terminal:

```
cd ~
gh repo clone MewsSystems/gtm-claude
cd gtm-claude
./install.sh
```

When it finishes you'll see a green "Install complete" banner and a short "Next steps" block. Quit and reopen Claude Code and you should see `/gtm-help` in the slash-command menu.

### Troubleshooting

**"Repository not found" or a 404 when you run `gh repo clone`.**
You're either not signed in or your GitHub account isn't a member of the `MewsSystems` org yet. Run `gh auth status` to check who you're signed in as. If it shows the wrong account, run `gh auth logout` and then `gh auth login` again. If the account is right, ping #gtm-claude in Slack and ask to be added to the `MewsSystems` org.

**"Support for password authentication was removed" or git asks for a username/password.**
GitHub no longer accepts your account password from the terminal. Don't type your password. Run `gh auth login` (step 1 above) — that sets up the right token for you automatically.

## Usage

After running `install.sh`, open Claude Code and try `/gtm-help`.
