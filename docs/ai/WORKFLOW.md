# Development workflow

Changes are developed with AI coding agents (Claude Code) in a research → plan → implement loop. The author is responsible for every merged line, whoever or whatever wrote it.

| Phase | Command | Output | Author's role |
|---|---|---|---|
| Story | `/story NNN-name <idea>` | `docs/stories/NNN-name/story.md` | Owns the problem statement, acceptance criteria and scope |
| Research | `/research NNN-name` | `research.md` | Checks risks and answers open questions |
| Plan | `/plan NNN-name` | `plan.md` | Approves or corrects the plan; no code before approval |
| Implement | `/implement NNN-name` | Branch and PR, tests first | Reviews the full diff, adds missing edge cases, records what is not verified |
| Decision | `/adr <title>` | `docs/decisions/NNNN-title.md` | Records significant decisions and their trade-offs |

## Principles
- Acceptance criteria are written before any code, and tests map to them.
- Passing tests are not the bar; behaviour that matches the story is.
- Every PR states what was verified and what was not.
- CI (RSpec, RuboCop, Brakeman) must pass before merge.

## Keeping agent sessions focused
- One phase per session; each phase reads the previous phase's file instead of re-exploring the codebase.
- Plan mode for research and planning, so nothing is edited before approval.
- Small, specific stories: smaller diffs and easier reviews.
