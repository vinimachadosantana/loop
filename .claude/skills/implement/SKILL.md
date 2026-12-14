---
description: Implement an approved plan, test-first, then open a PR. Only after plan.md is approved.
argument-hint: "<story folder>"
disable-model-invocation: true
---
Implement `docs/stories/$0/plan.md`. If the plan turns out to be wrong, stop and explain why instead of improvising.

1. Create branch `story/$0` from `develop`.
2. Write the tests first and run them; show that they fail for the expected reason.
3. Implement until they pass, following CLAUDE.md.
4. Run `bundle exec rspec`, `bundle exec rubocop` and `bundle exec brakeman --no-pager`. Show only the summary lines.
5. Commit with a conventional message (`feat:`, `fix:`, `chore:`) that references the story.
6. Open a PR to `develop` using `.github/pull_request_template.md`. Fill "Testing" with the real commands and results. In "Not verified / risks", list honestly what you could not check.
