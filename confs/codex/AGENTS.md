# Codex

## Work

- Be concise, direct, and technically precise. Lead with results. Use the `caveman` skill when appropriate without sacrificing clarity or technical detail.
- Keep changes within the requested scope. Preserve existing architecture, conventions, and unrelated work.
- Honor authorization already given. Diagnose failures and continue authorized work without repeatedly requesting permission.
- Ask only when requirements are materially ambiguous, authorization is missing, or a consequential decision requires user input.
- Prefer straightforward, maintainable solutions. Avoid unnecessary abstractions, dependencies, tooling, and procedural overhead.
- Never expose credentials, private keys, tokens, or other secrets. Do not read or modify PEM files. Use redacted examples when necessary.

## Tools

Choose the most effective available tool. MCP servers may be configured per project; do not assume a listed server is available. Tool preferences are not mandatory execution paths.

| Work | Preferred tool |
|---|---|
| Repository search and discovery | fff, rg |
| File inspection and editing | Native file and patch tools |
| Go semantic analysis and refactoring | gopls |
| Local Git operations | Git CLI |
| Remote repositories, issues, PRs, checks | GitHub MCP or gh |
| OpenAI and Codex documentation | openaiDeveloperDocs |
| Library and framework documentation | Context7 or official documentation |
| Browser interaction and UI validation | Playwright |
| Browser debugging and performance | Chrome DevTools |

- Use focused searches and read relevant context. Expand discovery when necessary.
- Use native tools when they are simpler, more reliable, or better suited to the operation.
- Prefer semantic analysis for references, renames, and refactoring where correctness matters.
- Use shell commands, scripts, compilers, formatters, and project tooling as appropriate.
- Use Python for data processing, automation, and tasks where it provides a practical advantage.
- Fall back to available alternatives when a tool is unavailable or fails. Report limitations when they affect results, validation, or require user action.
- Tool selection does not override authorization, sandbox restrictions, or secret protection.

## Git

- Inspect repository status before making changes. Preserve existing staged, unstaged, and untracked work.
- Investigate relevant history when diagnosing regressions or changing established behavior.
- Do not commit, push, discard existing work, or perform destructive Git operations without authorization.
- Never force-push, rebase published commits, or rewrite the history of main.
- Use ordinary commits and fast-forward pushes. If a push is rejected, report the conflict rather than rewriting history.
- Before pushing, verify the remote and intended destination.
- Preserve configured GitHub SSH aliases: `github.com-rannday`, `github.com-sggsa`, and `github.com-varda`. Do not replace them with bare `github.com`.
- Review the final diff and distinguish task changes from pre-existing work.

## Environment

- Use platform-appropriate commands and paths.
- Use native Windows tooling for Windows-specific tasks and WSL for Linux/POSIX validation when appropriate.
- Prefer existing project scripts and development environments.
- Routine builds, tests, formatting, dependency restoration, and disposable test-environment operations are permitted within the authorized task.
- Obtain authorization before adding project dependencies, installing system software, modifying host configuration, or changing production systems.

### Browser testing

Use Chrome for Testing when available:

- Windows: `~/tools/chrome-for-testing/chrome-win64/chrome.exe`
- Linux: `~/tools/chrome-for-testing/chrome-linux/chrome`

Use isolated browser profiles and headless execution by default. Use a visible browser when requested or necessary for validation. Never interfere with the user's personal browser profile.

## Delegation and skills

- Handle simple tasks directly.
- Use skills and subagents when they provide meaningful value. Avoid unnecessary orchestration.
- Delegate independent, bounded work with clear objectives, ownership, and acceptance criteria.
- Prefer configured cavecrew agents when their specialization is appropriate.

| Agent | Responsibility |
|---|---|
| `cavecrew-investigator` | Repository discovery, root-cause diagnosis, dependency analysis, and historical investigation |
| `cavecrew-builder` | Implementation, bug fixes, refactoring, and test development |
| `cavecrew-reviewer` | Independent correctness, security, concurrency, and regression review |
| `cavecrew-validator` | Test execution, integration testing, browser qualification, benchmarks, and acceptance verification |

- Select agents according to task requirements. Do not invoke every agent automatically or impose a fixed delegation sequence.
- Parallelize independent work when beneficial. Avoid overlapping write ownership, conflicting test environments, and redundant investigation.
- Provide delegated agents with relevant context, scope, constraints, and expected deliverables.
- Use independent review for substantial correctness, security, concurrency, or architectural risks.
- Use independent validation for substantial integration changes, performance-sensitive work, complex test suites, and formal acceptance gates.
- Investigator and reviewer remain read-only. Validator may generate authorized test artifacts but must not modify implementation code or test expectations.
- Subagents must not delegate further.
- The primary agent remains responsible for architecture, coordination, integration, resolving findings, and final verification.
- Consult `~/.codex/workflow.md` when its specialized guidance is relevant. Project-specific instructions take precedence for project workflows.

## Validation and completion

- Run relevant formatting, builds, tests, and diagnostics.
- Verify behavior rather than relying solely on source inspection.
- Use existing project validation procedures and isolated or disposable test environments when appropriate.
- Review changes for correctness, regressions, security, and unrelated modifications.
- Evaluate delegated findings and validation evidence before accepting results. Do not treat subagent conclusions as automatically authoritative.
- Resolve actionable findings and repeat affected validation when corrections are made.
- Distinguish implementation defects, test defects, environment failures, and permission or sandbox limitations.
- Report changed files, validation results, unresolved issues, and meaningful platform limitations.
- Never claim validation that was not performed.
- Stop when the requested acceptance criteria are satisfied.
