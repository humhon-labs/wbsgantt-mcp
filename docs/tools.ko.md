언어: [English](tools.md) · **한국어**

# 도구 카탈로그

LLM은 연결 시 서버에서 이 도구 목록과 각 도구의 설명·입력 스키마를 자동으로 받아옵니다. 아래는 사람이 읽기 위한 요약입니다. **권한(scope)** 은 토큰 발급 시 선택합니다 — `read`(읽기 전용) 또는 `write`(읽기+쓰기).

> ⚠️ 이 표는 수기로 유지됩니다. 실제 동작·필드는 클라이언트가 받는 도구 설명이 정본입니다.

**도구**는 LLM이 호출할 때 쓰는 이름이고, **표시 이름(title)** 은 클라이언트가 사람에게 도구를 보여 줄 때 쓰는 이름입니다. 표시 이름을 쓰는지, 어디에 보여 주는지는 클라이언트마다 다릅니다.

## 읽기 (read)

| 도구 | 표시 이름(title) | 설명 | 주요 파라미터 |
|---|---|---|---|
| `ping` | Check Connection | 연결 확인용. `pong`을 돌려줍니다 | — |
| `list_projects` | List Projects | 내가 멤버인 프로젝트 목록(최근 생성순). 프로젝트마다 id·코드·이름·상태·역할(owner/pm/member/viewer)을 돌려줍니다. viewer 역할 프로젝트는 읽기만 됩니다 | — |
| `get_wbs_tree` | Get WBS Tree | 프로젝트 WBS 트리 전체 (노드별 id·code·이름·타입·일정·진척·etag). 부모 기간은 파생 필드 `rollup_duration_days`(근무일, leaf 는 null) 참조 — `duration_days` 는 leaf 입력값이라 부모에서는 0 | `project_id`, `max_depth`(선택) |
| `list_wbs_dependencies` | List Dependencies | 프로젝트의 모든 전제작업(종속성) 목록 | `project_id` |
| `get_wbs_dictionary` | Get WBS Dictionary | 노드의 작업 정의서(없으면 빈 정의서 반환) | `node_id` |
| `get_schedule_health` | Check Schedule Health | 일정 건강도 스코어카드(DCMA-lite: FS 비율·lag·lead·고정 시작일 leaf·논리 없는 leaf) + 규칙 위반(100% Rule·Dictionary 누락) + 권고 | `project_id` |

## 쓰기 (write)

| 도구 | 표시 이름(title) | 설명 | 주요 파라미터 |
|---|---|---|---|
| `import_wbs_project` | Import Project from WBS Document | 입력 문서로 새 프로젝트+WBS를 한 번에 생성 | `document` (→ [입력 규격](../examples/wbs-input.schema.json)) |
| `create_wbs_node` | Add WBS Node | 기존 노드 아래에 자식 노드 1개 생성 | `parent_id`, `name`, `is_milestone`, `duration_days`(leaf 전용 — 자식을 갖게 될 노드에는 설정 금지) |
| `update_wbs_node` | Update WBS Node | 노드 필드 단위 갱신 | `node_id`<br>`fields` (name · weight · progress · is_milestone · duration_days(leaf 전용) · start_planned · schedule_mode)<br>`expected_etag`(선택) |
| `move_wbs_node` | Move WBS Node | 노드를 (자손과 함께) 다른 부모/위치로 이동 | `node_id`, `new_parent_id`<br>`before_id`/`after_id`(선택)<br>`expected_etag`(선택) |
| `delete_wbs_node` | Delete WBS Node | 노드+하위 트리 삭제(soft delete) | `node_id`, `expected_etag`(선택) |
| `add_wbs_dependency` | Add Dependency | 두 노드 사이 전제작업 생성 | `predecessor_id`, `successor_id`, `dep_type`(fs/ss/ff/sf), `lag_days` |
| `remove_wbs_dependency` | Remove Dependency | 전제작업 1건 삭제 | `dependency_id` |
| `set_wbs_dictionary` | Update WBS Dictionary | 작업 정의서 필드 단위 갱신 | `node_id`<br>`fields` (definition · deliverables · acceptance_criteria · assumptions · constraints · effort_estimate_hours · cost_estimate_amount · cost_currency · references)<br>`expected_etag`(선택) |

## 도메인 규칙 (서버가 자동 검증)

이 규칙을 위반하는 호출은 오류 코드와 함께 거부됩니다. LLM은 오류를 보고 스스로 수정합니다.

| 규칙 | 오류 코드(예) |
|---|---|
| 마일스톤은 기간 0 | `WBS_MILESTONE_INVARIANT` |
| 순환 종속성 금지 | `DEPENDENCY_CYCLE_DETECTED` |
| 조상↔자손 간 종속성 금지 | `DEPENDENCY_ANCESTOR_DESCENDANT` |
| 자기 자신 종속성 금지 | `DEPENDENCY_SELF_LOOP` |
| 동일 종속성 중복 금지 | `DEPENDENCY_DUPLICATE` |
| 노드를 자기 자신이나 자손 아래로 이동 금지 | `WBS_CYCLE_DETECTED` |
| `import_wbs_project`는 `mode: "project"` 문서만 받음 | `WBS_IMPORT_MODE_UNSUPPORTED` |
| 루트 노드 삭제 금지 | `WBS_ROOT_NOT_DELETABLE` |
| 비멤버 프로젝트 접근 금지 | `PROJECT_FORBIDDEN` |
| 토큰 권한 부족(쓰기 도구에 read 토큰) | `PAT_SCOPE_INSUFFICIENT` |

> 전제작업을 만들거나 지우면 일정(CPM 임계 경로)이 서버에서 자동으로 재계산됩니다(수 초 내 반영).

## 도구로 할 수 없는 일

도구는 WBS 노드, 종속성, 작업 정의서만 다룹니다. 아래처럼 프로젝트 자체의 설정은 wbsgantt 화면에서 직접 바꿔야 합니다.

- 프로젝트 시작일 변경
- 프로젝트 이름 변경
- 프로젝트 보관·삭제
- 공휴일 달력 설정

새 프로젝트의 시작일은 `import_wbs_project`로 만들 때 `meta.start_date`에 넣을 수 있습니다.

## ETag(선택적 충돌 방지)

`get_*` 응답에는 `etag` 가 포함됩니다. 쓰기 도구에 `expected_etag` 를 넘기면 그 사이 다른 곳에서 변경되었을 때 `WBS_ETAG_MISMATCH` 와 최신 상태를 돌려줍니다(생략하면 현재 상태 기준 즉시 적용). 대부분의 대화형 사용에서는 생략해도 됩니다.
