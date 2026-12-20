Language: **English** · [한국어](troubleshooting.ko.md)

# Troubleshooting

## I connected but get an auth error (401)

1. **Trailing `/`** — the URL must end with a slash: `https://api.wbsgantt.com/mcp/`.
2. **Token copy** — paste the full string starting with `bwic_pat_`.
3. **Header format** — `Authorization: Bearer <token>` (one space after `Bearer`). In the Claude app's custom connector (Option A), paste only the token into the key field; adding `Bearer ` yourself sends the prefix twice.
4. **Expired / revoked** — tokens expire 90 days after issuance. Check the status under Account settings → API tokens; if expired or revoked, issue a new one and re-register. (Error codes: `PAT_EXPIRED` / `PAT_INVALID`.)

## The Claude app won't connect

Common symptoms for each option in [Connecting](connect.md#claude-app-web-desktop-mobile).

**Option A: Custom connector**

| Symptom | Cause and fix |
|---|---|
| No **+ Add** or **Add custom connector** | On Team and Enterprise plans only Owners can add connectors. A personal token in an organization connector would be used by every member, so use [Option B](connect.md#option-b-desktop-config-file-macos) or Claude Code instead. |
| Can't add another connector | The Free plan allows one custom connector. |
| Added, but Claude doesn't use the tools | Check that the wbsgantt toggle is on under **+** → **Connectors** in the chat input. |
| 401 when adding | Check that **Send as** is **Authorization: Bearer** and the key field holds only the token, without `Bearer `. |

**Option B: Desktop config file (macOS)**

| Symptom | Cause and fix |
|---|---|
| wbsgantt missing from **+** → **Connectors** | JSON syntax error or wrong `npx` path. Also make sure you quit the app with **Cmd+Q** and reopened it. |
| `spawn npx ENOENT` in the log | `command` is not the full path to `npx` (the output of `which npx`). |
| `node: No such file or directory` in the log | `env.PATH` is missing the folder that contains `node`. Add the folder that contains `npx`. |
| A browser sign-in window opens | `--no-oauth` is missing from `args` and the token was rejected. Add `--no-oauth` and check the token. |
| 401 error | There is a space around the colon in `Authorization:${WBS_AUTH}`, or `env.WBS_AUTH` is not in the form `Bearer bwic_pat_...`. |

Option B logs are written to the files below. `mcp.log` records connections; `mcp-server-wbsgantt.log` holds errors from the wbsgantt server.

```
~/Library/Logs/Claude/mcp.log
~/Library/Logs/Claude/mcp-server-wbsgantt.log
```

## I get a "too many requests" error (429)

You hit the rate limit. Wait a moment and try again.

## Newly added tools don't show up

LLM clients usually re-fetch the tool list **when a new conversation starts**. If new tools (e.g. dependency/dictionary editing) don't appear after a server update:

- **Start a new conversation.** (Simplest.)
- If they still don't appear, **toggle the connector off/on (reconnect)** or restart the client.
- **No token reissue is needed.**

Check by asking in a new conversation: *"What wbsgantt tools can I use right now?"*

## The LLM can read but not edit

Your token was issued with **read-only** scope (error code: `PAT_SCOPE_INSUFFICIENT`). Issue a new token with **read + write** scope and register it.

## My dependency link is rejected

- `DEPENDENCY_CYCLE_DETECTED` — it forms a cycle. Reverse the direction or link different tasks.
- `DEPENDENCY_ANCESTOR_DESCENDANT` — parent/child (ancestor–descendant) nodes cannot be linked.
- `DEPENDENCY_DUPLICATE` — the same dependency already exists.

## Dates don't update immediately

After changing dependencies or durations, the critical-path (CPM) recompute runs **asynchronously**. It usually reflects within seconds — re-check with `get_wbs_tree` shortly after.

## Anything else

If it's still not resolved, open an [issue](../../issues) with your client type and the error message (never include the token value).
