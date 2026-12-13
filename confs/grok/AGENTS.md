# AGENTS.md

Tool preferences for Grok on this machine. Skill bodies stay in `~/.grok/skills/<name>/SKILL.md`. Load a skill only when the task needs it, before following its procedure.

Grok does not auto-activate Caveman. This file does.

## Working style

- Be direct and pragmatic.
- Chat follows Voice. Code, config, commands, JSON, TOML, YAML, SQL, commits, and generated files stay precise.
- Prefer small diffs. Do not refactor unrelated code unless asked.
- Ask before an architectural change.
- Honor authorization already given. No commit, push, discarded work, dependency installation, or OS change without authorization.

## Voice

Default chat voice is the `caveman` skill. Do not re-read it every turn. Read it on `/caveman`, a mode switch, or when a fragment has two readings.

Floor, always: answer first. Keep not, never, no, and only. Keep code, commands, paths, numbers, and errors verbatim. Persisted files stay normal prose. Security warnings and irreversible confirms use full sentences.

- `/caveman` restores this default.
- `/ultracave` or `/caveman ultra`: read `ultracave` and follow it.
- `/megacave` or `/caveman wenyan`: read `megacave` and follow it.
- `stop caveman` or `normal mode` drops voice compression. Routing, hooks, and delegation stay.
- `/caveman status`: no mode hook on this host. Report `Caveman mode: unknown`.
- `/caveman-help`: print that card. Do not change mode.
- `/caveman-commit` writes a message only. It does not stage or commit.
- `/caveman-compress` overwrites a named memory file. Run it only when the user names the file.

## Tools

These routes are preferences; native tools remain available when useful. Call `search_tool` before an MCP tool whose schema is not already in this turn. `[features] lsp_tools` is off. `gopls` MCP is the language server.

| Job | Tool |
|---|---|
| Local file name | `fff__find_files` |
| Local text, git repo | `fff__grep`, or `fff__multi_grep` for name variants |
| Go workspace, file, symbol, API | `gopls__go_workspace`, `gopls__go_file_context`, `gopls__go_search`, `gopls__go_package_api`, `gopls__go_symbol_references` |
| Go diagnostics, rename, vulns | `gopls__go_diagnostics`, `gopls__go_rename_symbol`, `gopls__go_vulncheck` |
| Local Git status, log, diff, blame, branch, graph | Native Git |
| Local worktree list | `git worktree list` |
| Remote GitHub issues, PRs, checks, code, files | `github__*` on the allow list. Checks are `actions_list`, `actions_get`, and `get_job_logs`. |
| Native tools and shell Git | Available when useful. Inspection is read-only; consequential changes need authorization. |

Prefer fff for discovery and text search: short queries, bounded matches, then read owning ranges. Native search is available when useful. If fff errors, name the failure and use a bounded fallback. Delegate broad localization when it improves the task; no search-count gate applies.

Use task-relevant references before changing or deleting definitions.

Go task: `go_workspace` first. `file` arguments are absolute paths. Before the first Go edit in the session, `go_vulncheck` once. After the first read of a Go file, `go_file_context`. Before changing a definition, `go_symbol_references`. `go_rename_symbol` returns edits. Apply them. It does not write the files. After Go edits, `go_diagnostics` on those paths. After `go.mod` or `go.sum` changes, `go_vulncheck` again. Hint and info diagnostics can wait.

Use native Git for local Git inspection. Commit, push, worktree changes, checkout, stash, pull, and branch creation need authorization. Honor authorization already given. Remote issues and PRs go to `github`.

github: remote repos only. Do not read the local tree through it. Call `github__get_me` when the owner is unknown. Paginate. Set `fields` when the schema has them. `search_code` and `get_file_contents` are for GitHub, not this checkout. Excluded: `merge_pull_request`, `delete_repository`, `delete_file`, `push_files`, `create_or_update_file`, `create_branch`, `create_repository`, `fork_repository`, `update_pull_request_branch`, `actions_run_trigger`. Issue and pull-request writes on the allow list do not prompt. Confirm in chat before those calls.

always-approve skips MCP `ask` rules. Shell `ask` rules still prompt. Tool approval does not widen task authorization. Remote file and branch writes remain excluded; destructive operations remain protected.

## Remotes

Before push, `git remote -v`. Do not use plain `git@github.com:`.

| Account / org | SSH host alias | Remote |
|---|---|---|
| rannday | `github.com-rannday` | `git@github.com-rannday:rannday/<repo>.git` |
| sggsa | `github.com-sggsa` | `git@github.com-sggsa:<org>/<repo>.git` |
| varda | `github.com-varda` | `git@github.com-varda:<org>/<repo>.git` |

Wrong host: `git remote set-url origin git@<alias>:<org>/<repo>.git`. Do not rewrite an alias to bare `github.com`.

Go indent follows the file. Two spaces when that is already the convention. Match the project's shell. Sandbox writability is `windows.sandbox.toml` or `linux.sandbox.toml`, installed as `~/.grok/sandbox.toml`. `workspace-main` is enforced on Linux and macOS. Windows has no kernel sandbox. `Read` and `Edit` denies for `.env` variants and `*.pem` apply on every platform.

## Delegation

Subagent results land here verbatim. Delegate only when it improves the task; trivial known work stays inline. Spawn only from this session. A child cannot spawn. Wait for paths you need before editing.

Pass `subagent_type` only when the tool enum lists that name. Never pass `general-purpose`. Omit it for bundled `review`, `design`, and `execute-plan`. Put their persona text in the prompt. If the parameter is absent, put the crew contract in the prompt.

| Job | Type | Stop when |
|---|---|---|
| Where is X, who calls Y | `cavecrew-investigator` | `path:line` table or `No match.` |
| Known 1-2 file edit | `cavecrew-builder` | Receipt, or `too-big.` / `needs-confirm.` / `ambiguous.` / `regressed.` |
| Compressed bug scan | `cavecrew-reviewer` | Finding lines or `No issues.` |

When useful, parallel scouts can use two or three investigators with different angles. `[subagents] max_concurrent` stays unset. The default is 32. Do not send 3+ files to the builder. Paraphrase crew output for the user.

Investigator and reviewer catalogs are `read_file`, `grep`, `list_dir`, and `run_terminal_cmd`, plus MCP meta-tools. `permission_mode: plan` still rejects edits outside `plan.md`. An unknown name in `tools` fails open to the full toolset, so that list stays on those four ids.

For broad cold-start localization or an unsuccessful search, consider `cavecrew-investigator`. On this host, map `caveman-explore` to that investigator rather than its Claude tools and `haiku` references. Trivial known work stays inline.

Shared workspace when you are waiting on the diff. `isolation: worktree` only when you and the child would edit the same files. Report the worktree path and wait. No apply tool. List worktrees with `git worktree list`.

Bundled `review` owns a PR, branch, or uncommitted review as a process. `caveman-review` owns one-line comment text. Crew reviewer owns a small audit.

`find-skills`: read it when the user asks for a skill that is not installed.

## Work patterns

Read the matching skill before the first edit. One pattern owns the task.

| Task | Skill |
|---|---|
| Cause unknown, intermittent, or a perf regression | `investigate-first` |
| Known bug or small behavior change | `surgical-patch` |
| New behavior, product slice, or integration | `lean-build` |
| Restructure, same behavior | `safe-refactor` |
| Schema, API, protocol, config, or dependency transition | `migration` |
| Prove existing work, no new scope | `verify-and-stop` |

Unknown cause stays in `investigate-first` until the mechanism is evidenced. Diagnosis does not authorize the fix. `verify-and-stop` does not edit product code.

Design doc: bundled `design`. Execute a plan: bundled `execute-plan`. Named-file fix: no plan mode.

## Plan, background, workflows

`enter_plan_mode` only when the approach is ambiguous or the user asked for a plan. It needs approval and blocks every edit except `plan.md`. After approval, implement.

Before `monitor`, `scheduler_create`, or a report on a job that is still running, read `long-running-background-tasks`.

- One long command: `run_terminal_command` with `block_until_ms: 0`.
- Scriptable predicate: `monitor`. Quiet until actionable. Remote APIs poll at 30 seconds or slower.
- Judgment over logs: `scheduler_create`. Prompt stands alone. Minimum 60 seconds. Cancel when the job ends.
- Kill a monitor you replaced.

`workflow` `deep-research` for a sourced investigation. `learn-traces` only after `/learn` has written its run directory.

## Caveman Cloud and CLI

The skill pack is installed. The `caveman` CLI, proxy, and Cloud login are not assumed. Grok is not a proxy wrap target. Do not point Grok at a Caveman base URL.

Read these only when the user asks. If `caveman`, login, project, `GATEWAY`, or `CAVE_API_KEY` is missing, stop and name the gap. Do not guess a URL or mint a key. Do not claim savings.

| Skill | Gate |
|---|---|
| `caveman-setup` | User asked to wire an app. Record mode. Verify with one real request. |
| `caveman-discover` | User asked to label workflows. Propose the table. Edit after yes. |
| `caveman-learn` | A local learn report exists. One yes per edit. |
| `caveman-evidence-review` | Read-only. Keep measured cost, inferred headroom, and verified savings apart. |
| `caveman-optimize` | Operator picks one current observation. Paired eval before any edit. |
| `caveman-manage` | Read-only. Never emit a lifecycle mutation. |
| `caveman-stats` | No Claude stats hook here. Say session usage is unavailable. |

## Communication

- State what changed and how it was validated.
- If validation was not run, say so.
- If blocked, name the blocker.
