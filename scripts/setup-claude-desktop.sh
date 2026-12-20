#!/usr/bin/env bash
# wbsgantt MCP를 Claude 데스크톱 앱(macOS) 설정 파일에 추가합니다.
# Adds the wbsgantt MCP server to the Claude desktop app config (macOS).
#
# 사용법 / Usage:
#   bash scripts/setup-claude-desktop.sh bwic_pat_...   # 토큰을 함께 넣으면 한 번에 끝납니다 / one step
#   bash scripts/setup-claude-desktop.sh                # 토큰을 따로 입력받습니다 / asks for the token
#
# 하는 일 / What it does:
#   1. npx·node 위치를 찾습니다.            Finds npx and node.
#   2. 토큰을 인자로 받거나, 없으면 화면에 보이지 않게 입력받습니다.
#      Takes the token as an argument, or asks for it (hidden input).
#   3. 설정 파일을 백업합니다.               Backs up the config file.
#   4. mcpServers.wbsgantt 항목만 추가하거나 바꿉니다. 다른 설정은 그대로 둡니다.
#      Adds or replaces only mcpServers.wbsgantt; everything else is kept as is.
#
# 환경 변수 / Environment (optional):
#   NPX_PATH           npx 경로를 직접 지정 / use this npx instead of the one on PATH
#   WBS_CLAUDE_CONFIG  다른 설정 파일에 쓰기(테스트용) / write to another file (testing)

set -euo pipefail

SERVER_URL="https://api.wbsgantt.com/mcp/"
CONFIG="${WBS_CLAUDE_CONFIG:-$HOME/Library/Application Support/Claude/claude_desktop_config.json}"

say()  { printf '%s\n' "$*"; }
fail() { printf '오류 / Error: %s\n' "$*" >&2; exit 1; }

TOKEN=""
case "${1:-}" in
  -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
  -*) fail "알 수 없는 옵션 / unknown option: $1" ;;
  *) TOKEN="${1:-}" ;;
esac
[[ $# -le 1 ]] || fail "인자는 토큰 하나만 받습니다 / Pass only the token."

[[ "$(uname -s)" == "Darwin" ]] || fail "macOS 전용입니다 / macOS only."

# 1) npx, node 찾기 / Find npx and node
NPX="${NPX_PATH:-$(command -v npx || true)}"
[[ -n "$NPX" && -x "$NPX" ]] || fail "npx를 찾지 못했습니다. Node.js를 설치한 터미널에서 다시 실행하세요. / npx not found. Install Node.js and run this again from a terminal where 'which npx' works."
NPX_DIR="$(cd "$(dirname "$NPX")" && pwd)"
NPX="$NPX_DIR/$(basename "$NPX")"

if [[ -x "$NPX_DIR/node" ]]; then
  NODE="$NPX_DIR/node"
else
  NODE="$(command -v node || true)"
  [[ -n "$NODE" ]] || fail "node를 찾지 못했습니다 / node not found."
fi
NODE_DIR="$(cd "$(dirname "$NODE")" && pwd)"

APP_PATH="$NPX_DIR"
[[ "$NODE_DIR" != "$NPX_DIR" ]] && APP_PATH="$APP_PATH:$NODE_DIR"
APP_PATH="$APP_PATH:/usr/bin:/bin"

say "npx : $NPX"
say "node: $NODE ($("$NODE" --version))"
say "설정 파일 / Config: $CONFIG"
say ""

# 2) 토큰 / Token
if [[ -z "$TOKEN" ]]; then
  printf '토큰을 붙여 넣고 Enter를 누르세요(화면에 보이지 않습니다) / Paste your token and press Enter (hidden): '
  read -r -s TOKEN || TOKEN=""
  printf '\n'
fi
TOKEN="${TOKEN#Bearer }"
TOKEN="$(printf '%s' "$TOKEN" | tr -d '[:space:]')"
[[ -n "$TOKEN" ]] || fail "토큰이 비어 있습니다 / The token is empty."
[[ "$TOKEN" == bwic_pat_* ]] || fail "토큰은 bwic_pat_로 시작해야 합니다. 파일은 바꾸지 않았습니다. / The token must start with bwic_pat_. Nothing was changed."

# 3) 기존 설정 확인 / Check the existing config
STATE="$(WBS_CONFIG="$CONFIG" "$NODE" -e '
  const fs = require("fs");
  const p = process.env.WBS_CONFIG;
  if (!fs.existsSync(p) || fs.readFileSync(p, "utf8").trim() === "") { console.log("absent"); process.exit(0); }
  let c;
  try { c = JSON.parse(fs.readFileSync(p, "utf8")); } catch (e) { console.log("invalid"); process.exit(0); }
  if (c === null || typeof c !== "object" || Array.isArray(c)) { console.log("invalid"); process.exit(0); }
  console.log(c.mcpServers && c.mcpServers.wbsgantt ? "exists" : "absent");
')"

case "$STATE" in
  invalid)
    fail "설정 파일이 올바른 JSON이 아닙니다. 파일을 고친 뒤 다시 실행하세요. 파일은 바꾸지 않았습니다. / The config file is not valid JSON. Fix it and run again; nothing was changed." ;;
  exists)
    say "기존 wbsgantt 항목을 새 값으로 바꿉니다(백업을 남깁니다). / Replacing the existing wbsgantt entry (a backup is kept)." ;;
esac


# 4) 백업 / Back up
mkdir -p "$(dirname "$CONFIG")"
if [[ -s "$CONFIG" ]]; then
  BACKUP="$CONFIG.bak-$(date +%Y%m%d-%H%M%S)"
  cp -p "$CONFIG" "$BACKUP"
  say "백업 / Backup: $BACKUP"
fi

# 5) wbsgantt 항목 쓰기 / Write the wbsgantt entry
# 토큰은 명령 인자가 아니라 환경 변수로 넘깁니다(ps에 보이지 않게).
# The token is passed in an environment variable, not as an argument, so it does not show up in ps.
WBS_CONFIG="$CONFIG" WBS_NPX="$NPX" WBS_PATH="$APP_PATH" WBS_URL="$SERVER_URL" WBS_TOKEN="$TOKEN" "$NODE" -e '
  const fs = require("fs");
  const path = require("path");
  const p = process.env.WBS_CONFIG;
  const text = fs.existsSync(p) ? fs.readFileSync(p, "utf8") : "";
  const c = text.trim() === "" ? {} : JSON.parse(text);
  if (!c.mcpServers || typeof c.mcpServers !== "object" || Array.isArray(c.mcpServers)) c.mcpServers = {};
  c.mcpServers.wbsgantt = {
    command: process.env.WBS_NPX,
    args: ["-y", "mcp-remote", process.env.WBS_URL, "--header", "Authorization:${WBS_AUTH}", "--no-oauth"],
    env: { WBS_AUTH: "Bearer " + process.env.WBS_TOKEN, PATH: process.env.WBS_PATH },
  };
  const tmp = path.join(path.dirname(p), ".claude_desktop_config.json.tmp-" + process.pid);
  fs.writeFileSync(tmp, JSON.stringify(c, null, 2) + "\n", { mode: 0o600 });
  fs.renameSync(tmp, p);
  fs.chmodSync(p, 0o600);
'
unset TOKEN

say ""
say "완료했습니다. / Done."
say "1. Claude 앱을 Cmd+Q로 완전히 종료한 뒤 다시 엽니다. / Quit the Claude app with Cmd+Q and reopen it."
say "2. 설정 → 플러그인에서 wbsgantt를 찾습니다. / Find wbsgantt under Settings → Plugins."
say "3. 새 채팅에서 \"wbsgantt에서 내 프로젝트 목록 보여줘\"라고 물어봅니다. / In a new chat, ask \"Show my projects in wbsgantt\"."
say "오류가 나면 / If it fails: ~/Library/Logs/Claude/mcp-server-wbsgantt.log"
