언어: [English](connect.md) · **한국어**

# 클라이언트별 연결 방법

MCP 서버 주소는 모두 같습니다 (**끝의 `/` 필수**):

```
https://api.wbsgantt.com/mcp/
```

인증에는 wbsgantt에서 발급한 API 토큰(`bwic_pat_...`)을 씁니다. 토큰 발급은 [README](../README.ko.md#-3단계-연결-설치-불필요)를 참고하세요.

> wbsgantt MCP는 아직 OAuth를 지원하지 않습니다. 그래서 커넥터 디렉터리에서 찾아 연결하는 대신, 아래처럼 토큰을 직접 등록합니다.

---

## 어떤 방법으로 연결할까

| 쓰는 곳 | 방법 |
|---|---|
| Claude 앱 (웹·데스크톱·모바일), 개인 요금제(Free·Pro·Max) | [방법 A: 사용자 지정 커넥터](#방법-a-사용자-지정-커넥터-권장) |
| Claude 앱, 조직 요금제(Team·Enterprise) 멤버 | [방법 B: 데스크톱 설정 파일](#방법-b-데스크톱-설정-파일-macos) |
| 방법 A가 막혀 있거나 실패할 때 | [방법 B: 데스크톱 설정 파일](#방법-b-데스크톱-설정-파일-macos) |
| Claude Code (터미널) | [Claude Code](#claude-code) |
| ChatGPT | [ChatGPT](#chatgpt-커스텀-커넥터) |

용도마다 토큰을 따로 발급하세요. Claude 앱용과 Claude Code용을 나눠 두면 하나만 폐기할 수 있습니다.

---

## Claude 앱 (웹·데스크톱·모바일)

### 방법 A: 사용자 지정 커넥터 (권장)

커넥터는 Claude 계정에 저장됩니다. 웹에서 한 번 추가하면 데스크톱 앱과 모바일 앱에서도 그대로 쓸 수 있습니다.

1. 웹에서 [claude.ai/customize/connectors](https://claude.ai/customize/connectors)를 엽니다. 앱에서는 같은 **커넥터(Connectors)** 화면으로 갑니다.
2. **+ Add** → **Add custom connector**를 누릅니다.
3. 서버 주소에 `https://api.wbsgantt.com/mcp/`를 넣고 **Continue**를 누릅니다.
4. Claude가 채워 준 이름을 `wbsgantt`로 바꿉니다. 이 이름이 커넥터 목록에 보입니다.
5. 인증을 설정합니다.

   | 항목 | 고를 값 |
   |---|---|
   | **Sign-in method** | **API key** |
   | 키 입력란 | 발급받은 토큰 `bwic_pat_...` **만** 붙여 넣기 |
   | **Send as** | **Authorization: Bearer** |

   **Send as**를 **Authorization: Bearer**로 두면 Claude가 토큰 앞에 `Bearer `를 붙여 보냅니다. 키 입력란에 `Bearer bwic_pat_...`처럼 쓰면 `Bearer`가 두 번 붙어 인증이 실패합니다.

6. **Add**를 누릅니다.
7. 새 채팅을 엽니다. 입력창 왼쪽 아래 **+** → **Connectors**에서 wbsgantt 스위치가 켜져 있는지 확인합니다.

화면은 영문 기준으로 적었습니다. 한국어 화면에서는 메뉴 이름이 번역되어 보일 수 있습니다.

**주의할 점**

- 주소 끝의 `/`까지 넣습니다. `https://api.wbsgantt.com/mcp`로 넣으면 리디렉션 때문에 실패할 수 있습니다.
- Free 요금제는 사용자 지정 커넥터를 하나만 추가할 수 있습니다.
- 토큰은 Anthropic 쪽에 암호화되어 저장되고, Claude가 wbsgantt를 호출할 때 쓰입니다. 여러 사람이 같이 쓰는 Claude 계정에는 개인 토큰을 넣지 마세요.
- 토큰이 만료(90일)되거나 폐기되면 커넥터를 지우고 새 토큰으로 다시 추가합니다.

**Team·Enterprise 요금제라면**

조직 요금제에서는 Owner(Enterprise는 권한을 받은 관리자 포함)만 사용자 지정 커넥터를 추가할 수 있습니다. 이때 넣은 API key는 **조직 멤버 모두가 함께 씁니다.** wbsgantt는 토큰을 발급한 사람의 권한으로 동작하므로, 관리자의 토큰을 넣으면 모든 멤버가 관리자 계정으로 wbsgantt를 읽고 고치게 됩니다.

그래서 조직 요금제 멤버는 각자 [방법 B](#방법-b-데스크톱-설정-파일-macos)나 [Claude Code](#claude-code)로 자기 토큰을 등록하세요. 조직 커넥터에 개인 토큰을 넣지 마세요.

### 방법 B: 데스크톱 설정 파일 (macOS)

방법 A를 쓸 수 없을 때 씁니다. 내 Mac에서 `mcp-remote`라는 중계 프로그램이 실행되고, 토큰을 붙여서 wbsgantt 서버에 대신 접속합니다. 설정한 Mac의 Claude 데스크톱 앱에서만 쓸 수 있습니다.

필요한 것: 발급받은 토큰, [Node.js](https://nodejs.org)(`npx`)

설정하는 방법은 두 가지입니다. 결과는 같습니다.

- [스크립트로 설정](#스크립트로-설정): 명령 두 줄로 끝납니다. 처음이라면 이쪽을 권합니다.
- [설정 파일 직접 편집](#설정-파일-직접-편집): JSON을 직접 고칩니다. 무엇이 바뀌는지 보면서 하고 싶을 때 씁니다.

설정한 뒤에는 두 방법 모두 [앱 다시 시작과 확인](#앱-다시-시작과-확인)으로 넘어갑니다.

#### 스크립트로 설정

터미널에서 스크립트를 내려받아 토큰과 함께 실행합니다. `bwic_pat_...` 자리에 내 토큰을 넣습니다.

```bash
curl -fsSL https://raw.githubusercontent.com/humhon-labs/wbsgantt-mcp/main/scripts/setup-claude-desktop.sh -o setup-claude-desktop.sh
bash setup-claude-desktop.sh bwic_pat_...
```

스크립트가 하는 일은 다음과 같습니다. 내용은 [scripts/setup-claude-desktop.sh](../scripts/setup-claude-desktop.sh)에서 먼저 읽어 볼 수 있습니다.

- `npx`와 `node` 위치를 찾아 `command`와 `env.PATH`에 넣습니다.
- 설정 파일을 `claude_desktop_config.json.bak-날짜-시각`으로 백업합니다.
- `mcpServers.wbsgantt` 항목만 추가합니다. 이미 있으면 새 토큰으로 바꿉니다. 다른 서버와 설정은 그대로 둡니다.
- 설정 파일이 올바른 JSON이 아니거나 토큰이 `bwic_pat_`로 시작하지 않으면 파일을 바꾸지 않고 멈춥니다.

**알아 둘 점**

- `which npx`로 경로가 나오는 터미널에서 실행합니다. nvm을 쓴다면 평소 쓰는 Node 버전이 켜진 상태에서 실행합니다.
- 명령에 넣은 토큰은 셸 기록(`~/.zsh_history`)에 남습니다. 남기기 싫으면 토큰 없이 `bash setup-claude-desktop.sh`만 실행합니다. 그러면 토큰을 화면에 보이지 않게 입력받습니다.
- 토큰이 만료되어 새로 발급했다면 같은 명령을 새 토큰으로 다시 실행합니다.

다 됐으면 [앱 다시 시작과 확인](#앱-다시-시작과-확인)으로 갑니다.

#### 설정 파일 직접 편집

**1) `npx` 위치 확인**

터미널에서 실행합니다.

```bash
which npx
```

Homebrew로 설치했다면 `/opt/homebrew/bin/npx`, nvm으로 설치했다면 `/Users/<사용자>/.nvm/versions/node/v22.3.0/bin/npx`처럼 나옵니다. 아무것도 나오지 않으면 Node.js를 먼저 설치합니다.

**2) 설정 파일 백업 후 열기**

설정 파일 위치는 다음과 같습니다.

```
~/Library/Application Support/Claude/claude_desktop_config.json
```

고치기 전에 백업해 둡니다.

```bash
cp ~/Library/Application\ Support/Claude/claude_desktop_config.json \
   ~/Library/Application\ Support/Claude/claude_desktop_config.json.bak
```

최신 데스크톱 앱에는 이 파일을 여는 메뉴가 없으니 직접 엽니다. VS Code가 있다면 터미널에서 이렇게 엽니다.

```bash
code ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

파일은 코드 편집기로 여는 것이 안전합니다. 텍스트 편집기(TextEdit)는 따옴표를 `“ ”`로 자동으로 바꿔 JSON을 깨뜨릴 수 있습니다.

**3) `mcpServers`에 wbsgantt 추가**

이미 다른 서버가 있으면 그 옆에 `wbsgantt` 항목만 넣습니다. 파일이 비어 있으면 아래 내용을 그대로 씁니다. `<사용자>`가 들어간 경로 두 곳은 1단계에서 확인한 값으로, `bwic_pat_...`은 내 토큰으로 바꿉니다.

```json
{
  "mcpServers": {
    "wbsgantt": {
      "command": "/Users/<사용자>/.nvm/versions/node/v22.3.0/bin/npx",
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
        "PATH": "/Users/<사용자>/.nvm/versions/node/v22.3.0/bin:/usr/bin:/bin"
      }
    }
  }
}
```

각 값이 하는 일:

- `command`: `npx`의 전체 경로입니다. 데스크톱 앱은 터미널의 `PATH`를 읽지 않아서 `npx`라고만 쓰면 찾지 못합니다.
- `env.PATH`: `npx`가 있는 폴더를 맨 앞에 둡니다. `npx`가 `node`를 찾을 때 씁니다.
- `Authorization:${WBS_AUTH}`: 콜론 앞뒤에 공백을 넣지 않습니다. 공백이 있으면 인자가 둘로 갈라져 인증이 실패할 수 있습니다. `Bearer`와 토큰 사이의 공백은 `env.WBS_AUTH` 값 안에 둡니다.
- `--no-oauth`: wbsgantt는 OAuth를 쓰지 않으므로 넣습니다. 빠지면 토큰이 틀렸을 때 브라우저 로그인 창이 뜹니다. 이 옵션이 있으면 오류 메시지만 남기고 끝납니다.

#### 앱 다시 시작과 확인

**1) 앱 다시 시작**

**Cmd+Q**로 앱을 완전히 종료한 뒤 다시 엽니다. 창만 닫으면 설정이 반영되지 않습니다.

**2) 확인**

데스크톱 앱의 **설정 → 플러그인**에서 `wbsgantt`를 검색합니다. **활성** 목록에 "로컬 개발 · 로컬 MCP 서버"로 보이면 앱이 설정을 읽은 것입니다.

이 목록에 보인다고 토큰 인증까지 끝난 것은 아닙니다. 새 채팅에서 [연결 확인](#연결-확인) 질문을 해서 프로젝트 목록이 나오는지 봅니다. 오류가 나면 `~/Library/Logs/Claude/mcp-server-wbsgantt.log`를 확인합니다.

> 설정 파일에는 토큰이 평문으로 저장됩니다. 이 파일을 공유하거나 클라우드 백업 폴더에 올릴 때 조심하세요.

---

## Claude Code

터미널에서:

```bash
claude mcp add --transport http wbsgantt https://api.wbsgantt.com/mcp/ \
  --header "Authorization: Bearer <발급받은_토큰>"
```

등록 확인:

```bash
claude mcp list
```

## ChatGPT (커스텀 커넥터)

1. 설정에서 **커스텀 커넥터/도구**를 추가합니다.
2. **MCP Server URL**: `https://api.wbsgantt.com/mcp/`
3. 인증: `Authorization: Bearer <발급받은_토큰>`

---

## 연결 확인

새 대화에서 이렇게 물어보세요.

> "wbsgantt에서 지금 쓸 수 있는 도구 알려줘. 그리고 내 프로젝트 목록 보여줘."

`list_projects`·`get_wbs_tree`·`add_wbs_dependency`·`set_wbs_dictionary` 같은 도구가 보이고 프로젝트 목록이 나오면 정상입니다. 읽기 전용 토큰이라면 쓰기 도구를 부를 때 권한 오류가 나는 것이 정상입니다.

도구가 안 보이거나 오류가 나면 [문제 해결](troubleshooting.ko.md)을 보세요.

> 토큰이 만료(90일)되거나 폐기됐을 때만 새 토큰으로 다시 등록하면 됩니다. 평소에는 다시 설정할 필요가 없습니다.

## 보안 수칙

- 토큰은 비밀번호처럼 다룹니다. 메신저, 이슈, 커밋에 붙여 넣지 마세요.
- 조회만 할 거라면 **읽기 전용**으로 발급합니다.
- 쓰지 않는 토큰은 wbsgantt **계정 설정 → API 토큰**에서 폐기합니다. 폐기하면 그 토큰을 쓰던 클라이언트는 바로 접근할 수 없습니다.
