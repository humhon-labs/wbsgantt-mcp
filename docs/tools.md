Language: **English** · [한국어](tools.ko.md)

# Tool catalog

On connect, the LLM automatically receives this tool list along with each tool's description and input schema. The table below is a human-readable summary. The **scope** is chosen when you issue a token — `read` (read-only) or `write` (read + write).

> ⚠️ This table is maintained by hand. The tool descriptions the client receives are the source of truth for exact behavior and fields.

**Tool** is the name the LLM calls. **Display name (title)** is the name a client uses when it shows the tool to people. Whether and where it appears depends on the client.

## Read (`read`)

| Tool | Display name (title) | Description | Key parameters |
|---|---|---|---|
| `ping` | Check Connection | Connection check. Returns `pong` | — |
| `list_projects` | List Projects | Projects you are a member of, newest first. Each entry has id, code, name, status, and your role (owner/pm/member/viewer). Projects where you are a viewer are read-only | — |
| `get_wbs_tree` | Get WBS Tree | Full WBS tree (per node: id, code, name, type, schedule, progress, etag). Parent duration comes from the derived `rollup_duration_days` (working days, `null` on leaves) — `duration_days` is a leaf input and stays 0 on parents | `project_id`, `max_depth` (optional) |
| `list_wbs_dependencies` | List Dependencies | All predecessors (dependencies) in a project | `project_id` |
| `get_wbs_dictionary` | Get WBS Dictionary | A node's WBS dictionary (returns an empty one if none) | `node_id` |
| `get_schedule_health` | Check Schedule Health | Schedule quality scorecard (DCMA-lite: FS ratio, lags, leads, fixed-date leaves, unlinked leaves) + rule violations (100% Rule, missing dictionary) + advisories | `project_id` |

## Write (`write`)

| Tool | Display name (title) | Description | Key parameters |
|---|---|---|---|
| `import_wbs_project` | Import Project from WBS Document | Create a new project + WBS from one document | `document` (→ [input spec](../examples/wbs-input.schema.json)) |
| `create_wbs_node` | Add WBS Node | Create one child node under an existing node | `parent_id`, `name`, `is_milestone`, `duration_days` (leaf-only — never set it on nodes that will have children) |
| `update_wbs_node` | Update WBS Node | Field-level node update | `node_id`<br>`fields` (name, weight, progress, is_milestone, duration_days — leaf-only, start_planned, schedule_mode)<br>`expected_etag` (optional) |
| `move_wbs_node` | Move WBS Node | Move a node (with its subtree) to another parent/position | `node_id`, `new_parent_id`<br>`before_id`/`after_id` (optional)<br>`expected_etag` (optional) |
| `delete_wbs_node` | Delete WBS Node | Delete a node + its subtree (soft delete) | `node_id`, `expected_etag` (optional) |
| `add_wbs_dependency` | Add Dependency | Create a predecessor link between two nodes | `predecessor_id`, `successor_id`, `dep_type` (fs/ss/ff/sf), `lag_days` |
| `remove_wbs_dependency` | Remove Dependency | Delete one dependency | `dependency_id` |
| `set_wbs_dictionary` | Update WBS Dictionary | Field-level dictionary update | `node_id`<br>`fields` (definition, deliverables, acceptance_criteria, assumptions, constraints, effort_estimate_hours, cost_estimate_amount, cost_currency, references)<br>`expected_etag` (optional) |

## Domain rules (enforced server-side)

Calls that violate these rules are rejected with an error code; the LLM reads the error and self-corrects.

| Rule | Error code (example) |
|---|---|
| Milestones have zero duration | `WBS_MILESTONE_INVARIANT` |
| No dependency cycles | `DEPENDENCY_CYCLE_DETECTED` |
| No ancestor↔descendant dependency | `DEPENDENCY_ANCESTOR_DESCENDANT` |
| No self-dependency | `DEPENDENCY_SELF_LOOP` |
| No duplicate dependency | `DEPENDENCY_DUPLICATE` |
| A node cannot be moved under itself or its descendants | `WBS_CYCLE_DETECTED` |
| `import_wbs_project` accepts only `mode: "project"` documents | `WBS_IMPORT_MODE_UNSUPPORTED` |
| Root node cannot be deleted | `WBS_ROOT_NOT_DELETABLE` |
| No access to non-member projects | `PROJECT_FORBIDDEN` |
| Insufficient token scope (write tool with a read token) | `PAT_SCOPE_INSUFFICIENT` |

> Adding or removing a dependency triggers an automatic schedule (CPM critical path) recompute server-side (reflected within seconds).

## What the tools cannot do

The tools work on WBS nodes, dependencies, and work dictionaries only. Project-level settings like these must be changed in the wbsgantt web app:

- Project start date
- Project name
- Archiving or deleting a project
- Holiday calendar

For a new project, you can set the start date with `meta.start_date` when creating it with `import_wbs_project`.

## ETag (optional conflict guard)

`get_*` responses include an `etag`. If you pass `expected_etag` to a write tool and the item changed in the meantime, the server returns `WBS_ETAG_MISMATCH` with the latest state (omit it to apply against the current state immediately). For most conversational use you can omit it.
