Language: **English** · [한국어](connect.ko.md)

# Connecting from each client

The MCP server URL is the same everywhere (**trailing `/` required**):

```
https://api.wbsgantt.com/mcp/
```

You authenticate with an API token (`bwic_pat_...`) issued by wbsgantt. See the [README](../README.md#-connect-in-3-steps-no-install) for how to issue one.

> The wbsgantt MCP server does not support OAuth yet. Instead of connecting from a connector directory, you register your token directly as shown below.

---

## Which method should I use?

| Where you use it | Method |
|---|---|
| Claude app (web, desktop, mobile) on an individual plan (Free, Pro, Max) | [Option A: Custom connector](#option-a-custom-connector-recommended) |
| Claude app as a member of an organization plan (Team, Enterprise) | [Option B: Desktop config file](#option-b-desktop-config-file-macos) |
| Option A is blocked or fails | [Option B: Desktop config file](#option-b-desktop-config-file-macos) |
| Claude Code (terminal) | [Claude Code](#claude-code) |
| ChatGPT | [ChatGPT](#chatgpt-custom-connector) |

Issue a separate token for each use. If the Claude app and Claude Code each have their own token, you can revoke one without breaking the other.

---

## Claude app (web, desktop, mobile)

### Option A: Custom connector (recommended)

The connector is saved to your Claude account. Add it once on the web and it is also available in the desktop and mobile apps.

1. On the web, open [claude.ai/customize/connectors](https://claude.ai/customize/connectors). In the apps, go to the same **Connectors** screen.
2. Click **+ Add** → **Add custom connector**.
3. Enter `https://api.wbsgantt.com/mcp/` as the server URL and click **Continue**.
4. Change the name Claude fills in to `wbsgantt`. This is the name shown in your connectors list.
5. Set up authentication:

   | Field | Value |
   |---|---|
   | **Sign-in method** | **API key** |
   | Key field | Paste **only** your token, `bwic_pat_...` |
   | **Send as** | **Authorization: Bearer** |

   With **Send as** set to **Authorization: Bearer**, Claude adds the `Bearer ` prefix for you. If you type `Bearer bwic_pat_...` into the key field, the prefix is sent twice and authentication fails.

6. Click **Add**.
7. Open a new chat. In the chat input, click **+** (lower left) → **Connectors** and check that the wbsgantt toggle is on.

**Things to watch**

- Include the trailing `/`. `https://api.wbsgantt.com/mcp` may fail because of a redirect.
- The Free plan allows one custom connector.
- Anthropic stores the token encrypted and uses it when Claude calls wbsgantt. Do not put a personal token into a Claude account that several people share.
- When the token expires (90 days) or is revoked, remove the connector and add it again with a new token.

**On a Team or Enterprise plan**

On organization plans, only Owners (and, on Enterprise, admins with the right role) can add custom connectors, and the API key they enter is **shared by every member of the organization**. wbsgantt acts with the permissions of whoever issued the token, so an admin's token would let every member read and edit wbsgantt as that admin.

Members of an organization plan should therefore register their own token with [Option B](#option-b-desktop-config-file-macos) or [Claude Code](#claude-code). Do not put a personal token into an organization connector.

### Option B: Desktop config file (macOS)

Use this when Option A is not available. A small relay program, `mcp-remote`, runs on your Mac and connects to the wbsgantt server with your token attached. It works only in the Claude desktop app on the Mac where you set it up.

You need: your token and [Node.js](https://nodejs.org) (`npx`).

There are two ways to set it up. Both produce the same config.

- [Set up with the script](#set-up-with-the-script): two commands. Recommended if this is your first time.
- [Edit the config file yourself](#edit-the-config-file-yourself): edit the JSON by hand when you want to see exactly what changes.

Either way, continue with [Restart the app and check](#restart-the-app-and-check) afterwards.

#### Set up with the script

In a terminal, download the script and run it with your token in place of `bwic_pat_...`:

```bash
curl -fsSL https://raw.githubusercontent.com/humhon-labs/wbsgantt-mcp/main/scripts/setup-claude-desktop.sh -o setup-claude-desktop.sh
bash setup-claude-desktop.sh bwic_pat_...
```

What the script does (you can read it first at [scripts/setup-claude-desktop.sh](../scripts/setup-claude-desktop.sh)):

- Finds `npx` and `node` and puts their paths into `command` and `env.PATH`.
- Backs up the config file as `claude_desktop_config.json.bak-<date>-<time>`.
- Adds only the `mcpServers.wbsgantt` entry, or replaces it with the new token if it already exists. Other servers and settings are kept as they are.
- Stops without changing the file if the config is not valid JSON or the token does not start with `bwic_pat_`.

**Things to know**

- Run it in a terminal where `which npx` prints a path. With nvm, make sure the Node version you normally use is active.
- A token typed into the command stays in your shell history (`~/.zsh_history`). To avoid that, run `bash setup-claude-desktop.sh` without the token; the script then asks for it without showing it on screen.
- When your token expires and you issue a new one, run the same command again with the new token.

When it finishes, go to [Restart the app and check](#restart-the-app-and-check).

#### Edit the config file yourself

**1) Find `npx`**

In a terminal:

```bash
which npx
```

With Homebrew you get `/opt/homebrew/bin/npx`; with nvm, something like `/Users/<you>/.nvm/versions/node/v22.3.0/bin/npx`. If nothing is printed, install Node.js first.

**2) Back up and open the config file**

The config file is at:

```
~/Library/Application Support/Claude/claude_desktop_config.json
```

Back it up before editing:

```bash
cp ~/Library/Application\ Support/Claude/claude_desktop_config.json \
   ~/Library/Application\ Support/Claude/claude_desktop_config.json.bak
```

Recent versions of the desktop app have no menu that opens this file, so open it directly. With VS Code:

```bash
code ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

Use a code editor. TextEdit may turn quotes into `“ ”` and break the JSON.

**3) Add wbsgantt to `mcpServers`**

If other servers are already listed, add only the `wbsgantt` entry next to them. If the file is empty, use the content below as is. Replace the two paths containing `<you>` with what you found in step 1, and `bwic_pat_...` with your token.

```json
{
  "mcpServers": {
    "wbsgantt": {
      "command": "/Users/<you>/.nvm/versions/node/v22.3.0/bin/npx",
      "args": [
        "-y",
        "mcp-remote",
        "https://api.wbsgantt.com/mcp/",
        "--header",
        "Authorization:${WBS_AUTH}",
        "--no-oauth"
      ],
      "env": {
        "WBS_AUTH": "Bearer bwic_pat_...",
        "PATH": "/Users/<you>/.nvm/versions/node/v22.3.0/bin:/usr/bin:/bin"
      }
    }
  }
}
```

What each value does:

- `command`: the full path to `npx`. The desktop app does not read your terminal's `PATH`, so a bare `npx` is not found.
- `env.PATH`: put the folder containing `npx` first. `npx` needs it to find `node`.
- `Authorization:${WBS_AUTH}`: no spaces around the colon. A space can split the argument in two and break authentication. Keep the space between `Bearer` and the token inside `env.WBS_AUTH`.
- `--no-oauth`: wbsgantt does not use OAuth. Without this flag, a wrong token opens a browser sign-in window; with it, `mcp-remote` stops with an error message.

#### Restart the app and check

**1) Restart the app**

Quit completely with **Cmd+Q** and reopen. Closing the window does not reload the config.

**2) Check**

In the desktop app, open **Settings → Plugins** and search for `wbsgantt`. If it appears under **Active** as a local MCP server, the app has read your config.

Being listed does not mean the token was accepted. Ask the [verification](#verify-the-connection) question in a new chat and check that your projects come back. If you get an error, check `~/Library/Logs/Claude/mcp-server-wbsgantt.log`.

> The config file stores your token in plain text. Be careful when sharing the file or syncing it to a cloud backup folder.

---

## Claude Code

In a terminal:

```bash
claude mcp add --transport http wbsgantt https://api.wbsgantt.com/mcp/ \
  --header "Authorization: Bearer <your-token>"
```

Verify:

```bash
claude mcp list
```

## ChatGPT (custom connector)

1. Add a **custom connector / tool** in settings.
2. **MCP Server URL**: `https://api.wbsgantt.com/mcp/`
3. Auth: `Authorization: Bearer <your-token>`

---

## Verify the connection

In a new conversation, ask:

> "What wbsgantt tools can I use right now? Then show me my projects."

If you see tools such as `list_projects`, `get_wbs_tree`, `add_wbs_dependency`, and `set_wbs_dictionary`, and your project list comes back, you are connected. With a read-only token, write tools return a scope error; that is expected.

If tools are missing or you get errors, see [troubleshooting](troubleshooting.md).

> You only need to re-register when the token expires (90 days) or is revoked. No routine reconfiguration is required.

## Security

- Treat the token like a password. Do not paste it into chat apps, issues, or commits.
- If you only need to read, issue a **read-only** token.
- Revoke tokens you no longer use under wbsgantt **Account settings → API tokens**. Clients using a revoked token lose access immediately.
