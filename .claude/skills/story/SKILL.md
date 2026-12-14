---
description: Turn a rough idea into a story file with acceptance criteria. Use when starting new work.
argument-hint: "<number-short-name> <rough idea>"
disable-model-invocation: true
---
Create `docs/stories/$0/story.md` from `docs/stories/TEMPLATE.md`, based on this idea: $ARGUMENTS

Rules:
- Keep it short. Fill every section of the template.
- Acceptance criteria must be testable (Given / When / Then).
- Give two viable approaches and recommend one with a reason.
- List what is out of scope.
- Do not read more code than you need to name the affected files.
- Stop and show the story. Do not research deeply or write code.
