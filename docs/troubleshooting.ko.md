언어: [English](troubleshooting.md) · **한국어**

# 문제 해결

## 연결했는데 인증 오류가 나요 (401)

1. **주소 끝의 `/`** — `https://api.wbsgantt.com/mcp/` 처럼 끝에 슬래시가 있어야 합니다.
2. **토큰 복사** — `bwic_pat_` 로 시작하는 전체 문자열을 그대로 붙여넣었는지 확인.
3. **헤더 형식** — `Authorization: Bearer <토큰>` (Bearer 뒤 공백 1칸). Claude 앱의 사용자 지정 커넥터(방법 A)에서는 키 입력란에 토큰만 넣습니다. `Bearer `까지 넣으면 두 번 붙어 실패합니다.
4. **만료·폐기** — 토큰은 발급 90일 후 만료됩니다. 계정 설정 → API 토큰에서 상태를 확인하고, 만료·폐기됐으면 새로 발급해 다시 등록하세요. (오류 코드: `PAT_EXPIRED` / `PAT_INVALID`)

## Claude 앱에서 연결이 안 돼요

[연결 방법](connect.ko.md#claude-앱-웹데스크톱모바일)의 방법 A·B별로 자주 나오는 증상입니다.

**방법 A: 사용자 지정 커넥터**

| 증상 | 원인과 조치 |
|---|---|
| **+ Add** 또는 **Add custom connector**가 안 보여요 | Team·Enterprise 요금제에서는 Owner만 추가할 수 있습니다. 조직 커넥터에 개인 토큰을 넣으면 모든 멤버가 그 토큰으로 접근하게 되니, [방법 B](connect.ko.md#방법-b-데스크톱-설정-파일-macos)나 Claude Code를 쓰세요. |
| 커넥터를 더 추가할 수 없어요 | Free 요금제는 사용자 지정 커넥터를 하나만 추가할 수 있습니다. |
| 추가했는데 채팅에서 도구를 안 써요 | 입력창 **+** → **Connectors**에서 wbsgantt 스위치가 꺼져 있는지 확인하세요. |
| 추가할 때 401이 나요 | **Send as**가 **Authorization: Bearer**인지, 키 입력란에 `Bearer ` 없이 토큰만 넣었는지 확인하세요. |

**방법 B: 데스크톱 설정 파일 (macOS)**

| 증상 | 원인과 조치 |
|---|---|
| **+** → **Connectors**에 wbsgantt가 없어요 | JSON 문법 오류이거나 `npx` 경로가 틀렸습니다. 앱을 **Cmd+Q**로 완전히 종료하고 다시 열었는지도 확인하세요. |
| 로그에 `spawn npx ENOENT` | `command`에 `npx`의 전체 경로(`which npx` 결과)를 넣지 않았습니다. |
| 로그에 `node: No such file or directory` | `env.PATH`에 `node`가 있는 폴더가 빠졌습니다. `npx`가 있는 폴더를 넣으세요. |
| 브라우저 로그인 창이 떠요 | `args`에 `--no-oauth`가 빠졌고 토큰이 거부된 상태입니다. `--no-oauth`를 넣고 토큰을 확인하세요. |
| 401 오류 | `Authorization:${WBS_AUTH}`의 콜론 앞뒤에 공백이 있거나, `env.WBS_AUTH` 값이 `Bearer bwic_pat_...` 형식이 아닙니다. |

방법 B의 로그는 아래 파일에 남습니다. `mcp.log`에는 연결 기록이, `mcp-server-wbsgantt.log`에는 wbsgantt 서버 오류가 있습니다.

```
~/Library/Logs/Claude/mcp.log
~/Library/Logs/Claude/mcp-server-wbsgantt.log
```

## 요청이 너무 많다는 오류(429)가 나요

짧은 시간에 요청이 몰려 제한에 걸렸습니다. 잠시 뒤 다시 시도하세요.

## 새로 추가된 도구가 안 보여요

LLM 클라이언트는 보통 **새 대화를 시작할 때** 도구 목록을 다시 불러옵니다. 서버 업데이트 후 새 도구(예: 전제작업·정의서 편집)가 안 보이면:

- **새 대화를 시작**하세요. (가장 간단)
- 그래도 안 보이면 커넥터를 **껐다 켜기(재연결)** 하거나 클라이언트를 재시작하세요.
- **토큰 재발급은 필요 없습니다.**

확인: 새 대화에서 *"wbsgantt에서 지금 쓸 수 있는 도구 알려줘"* 라고 물어보면 됩니다.

## 편집은 안 되고 조회만 돼요

토큰이 **읽기 전용(read)** 으로 발급된 경우입니다(오류 코드: `PAT_SCOPE_INSUFFICIENT`). 계정 설정에서 **읽기+쓰기** 권한으로 새 토큰을 발급해 등록하세요.

## 종속성을 연결했는데 오류가 나요

- `DEPENDENCY_CYCLE_DETECTED` — 서로 물고 도는 순환입니다. 방향을 바꾸거나 다른 작업과 연결하세요.
- `DEPENDENCY_ANCESTOR_DESCENDANT` — 부모-자식(조상-자손) 간에는 연결할 수 없습니다.
- `DEPENDENCY_DUPLICATE` — 이미 같은 종속성이 있습니다.

## 일정(날짜)이 바로 안 바뀌어요

전제작업·기간 변경 후 임계 경로(CPM) 재계산은 **비동기**로 처리됩니다. 보통 수 초 내 반영되니 잠시 후 `get_wbs_tree` 로 다시 확인하세요.

## 그 외

해결되지 않으면 [Issues](../../issues) 에 클라이언트 종류·오류 메시지(토큰 값은 제외)를 남겨주세요.
