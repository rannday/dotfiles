# Workflow details

Consult only the sections relevant to the current task. Follow global and repository-specific AGENTS.md instructions. Project-specific workflows take precedence.

MCP availability varies by platform and project. Use the configured tools available in the current session and suitable CLI, native, or official documentation alternatives when a server is unavailable.

## Git

- Use native Git for local repository operations and GitHub MCP or `gh` for remote repository operations.
- Establish the repository root, branch, HEAD, and working-tree status when relevant.
- Preserve pre-existing staged, unstaged, and untracked work.
- Keep baseline observations in task context rather than generating unnecessary files or snapshots.
- Use focused history searches when investigating regressions, established behavior, or architectural decisions.
- Verify historical findings against current implementation and requirements. Historical behavior alone does not establish a current defect.
- Inspect relevant untracked files separately because ordinary Git diffs omit them.
- Use bisect only with a reliable reproducer, known good and bad revisions, and authorization for repository state changes.
- Follow AGENTS.md restrictions on commits, pushes, history rewriting, and destructive operations.

### Worktrees

Use worktrees when independent checkout, branch, index, or build state provides meaningful isolation.

- Prefer supported Codex worktree functionality when available; otherwise use native Git.
- Inspect existing worktrees before creating additional ones.
- Obtain authorization before creating or removing worktrees or branches.
- Provide delegated agents with their assigned root, baseline, scope, and file ownership.
- Avoid overlapping write ownership and conflicting external resources.
- Remember that worktrees share repository objects and refs and do not isolate external side effects.
- Never remove dirty worktrees merely to clean up.
- The primary agent remains responsible for integration and final verification.

## Go

Use gopls when available and semantic analysis provides meaningful value, particularly for:

- Workspace and package discovery.
- Symbol references and dependency analysis.
- Cross-package changes and semantic renames.
- Diagnostics and vulnerability analysis.

Use native tools, focused searches, and standard Go commands when they are simpler or more effective.

- Follow existing package structure, conventions, and test patterns.
- Format changed Go files.
- Run relevant tests, vet, and diagnostics for affected packages.
- Expand validation for shared contracts, concurrency-sensitive changes, module changes, or broad refactoring.
- Use race detection, benchmarks, and vulnerability checks when relevant to the change.
- Prefer existing repository validation commands over introducing additional tooling.
- Do not require a fixed sequence of gopls calls for routine changes.

## Browser testing

Use available browser tools for interaction and functional validation. Prefer Playwright when available, and Chrome DevTools for diagnostics, accessibility, performance, network inspection, and runtime debugging when available. Use existing project tests or other suitable browser tools as alternatives.

- Use the configured Chrome for Testing executable when available.
- Prefer isolated browser profiles and headless execution.
- Use visible browser sessions when requested or necessary for validation.
- Never interfere with personal browser profiles.
- Prefer existing repository browser tests and test environments.
- Validate relevant interactions, navigation, responsive layouts, and application behavior.
- Capture screenshots, traces, or performance measurements when they provide useful evidence.
- Distinguish application defects from browser, environment, tooling, and sandbox failures.
- Use available browser-related skills when they provide meaningful value.

## WSL testing on Windows

Use native Windows tooling for Windows-specific tasks and WSL for Linux/POSIX validation when appropriate.

WSL may fail inside the Windows sandbox with `Wsl/EnumerateDistros/Service/E_ACCESSDENIED`. When necessary, use reviewed elevated execution for authorized tests without changing sandbox configuration.

Prefer explicit distribution, working directory, and executable selection:

```sh
wsl.exe --distribution Debian --cd <absolute-linux-workdir> --exec <executable> <arguments>
```

When a shell is required:

```sh
wsl.exe --distribution Debian --cd <absolute-linux-workdir> --exec /bin/bash --noprofile --norc -c <script>
```

- Do not rely on the default distribution or working directory when correctness depends on them.
- Review commands and their side effects before elevated execution.
- Avoid broad reusable approvals for unrestricted WSL or shell execution.
- Remember that WSL execution may operate outside the Windows sandbox.
- Do not install system packages or modify WSL or host configuration without authorization.

### Installer and configuration testing

Use disposable fixtures when testing installers, configuration deployment, or operations that could affect persistent user configuration.

- Create an isolated temporary directory and source copy when necessary.
- Set HOME, USERPROFILE, and relevant XDG paths to fixture locations.
- Use a clean environment with only required variables when isolation matters.
- Do not inherit credentials or source personal shell profiles.
- Inspect installers and subprocesses for hard-coded paths and external side effects.
- Verify resolved destinations before writes or cleanup.
- Confine cleanup to authorized disposable resources.
- Do not execute tests against persistent user configuration when isolation cannot be established.

## Execution policy

Execution rules supplement sandbox restrictions and authorization requirements. They are not a complete command parser or security boundary.

- Follow the installed execution rules and AGENTS.md restrictions.
- Do not interpret an allowed command as authorization for unrelated or destructive operations.
- Do not bypass approval requirements through wrappers, alternate executables, reordered arguments, or equivalent operations.
- Inspect actual installed rules when investigating execution-policy behavior rather than assuming specific commands are allowed, prompted, or forbidden.

When modifying execution rules, use the installed Codex execution-policy checker:

```sh
codex execpolicy check --rules <file> -- <command> <arguments>
```

Validate representative commands and relevant argument variations. Policy checks do not establish interactive approval behavior or sandbox enforcement.

Use fresh sessions and disposable fixtures when interactive qualification is necessary.

## Skills and delegation

Follow AGENTS.md for skill selection, delegation, agent responsibilities, and completion requirements.

- Use specialized skills and subagents when they provide meaningful value.
- Avoid fixed orchestration sequences and redundant investigation.
- Resolve conflicting skill guidance according to applicable global and repository-specific instructions.
- Do not introduce additional frameworks, dependencies, or workflow mechanisms solely to satisfy a generic skill recommendation.
- Evaluate delegated findings against actual implementation and validation evidence.

When evaluating workflow or skill efficiency, compare equivalent tasks using consistent models, permissions, repository state, and acceptance criteria. Consider token usage, tool calls, retries, elapsed time, and result quality rather than instruction length alone.
