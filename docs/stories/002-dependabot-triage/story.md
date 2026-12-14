# Story 002: Dependabot triage

## Problem and why
Eight Dependabot PRs are open. Some are old: #1 is the oldest, from when the repo was created. Until they are merged, Loop is missing security and bug fixes. Three of them are major bumps that could break serializers (alba), image handling (image_processing) or CI (actions/checkout). Maintainers need one decision per PR so they can clear the queue safely.

| PR | Bump | Class |
|----|------|-------|
| #32 | alba 3.11.0 → 4.0.2 | major |
| #31 | bootsnap 1.24.6 → 1.26.1 | minor |
| #29 | thruster 0.1.23 → 0.1.27 | patch |
| #28 | image_processing 1.14.0 → 2.2.0 | major (Gemfile pins `~> 1.2`) |
| #27 | pg 1.6.3 → 1.7.0 | minor |
| #26 | brakeman 8.0.5 → 8.1.0 (dev) | minor |
| #25 | rails 8.1.3.1 → 8.1.4 | patch |
| #1 | actions/checkout v6 → v7 | major |

## Acceptance criteria
- Given the 8 open Dependabot PRs, when triage is done, then each has a class (patch/minor/major) and a decision (merge / merge after changes / close) with a one-line reason.
- Given each major (alba 4, image_processing 2, actions/checkout 7), when its changelog has been read, then every breaking change is listed and marked as affecting or not affecting Loop, with the files involved (`app/serializers/**`, `Gemfile`, `.github/workflows/ci.yml`).
- Given a PR marked "merge after changes", when the required changes are described, then they name the files to edit and the check that must pass (rspec, rubocop or brakeman).
- Given any PR, when it is merged, then CI (RSpec, RuboCop, Brakeman) is green on that branch.

## Approaches
1. **Triage doc first, then act**: write a `triage.md` with the table, decisions and breaking-change notes, and get approval before merging or closing anything. Pros: reviewable and fits the story/plan workflow. Cons: slower.
2. **Merge as you go**: check out each PR, run the suite, and merge green ones right away. Pros: fast. Cons: skips human approval, and if the PRs touch the same Gemfile.lock lines, each merge can cause conflicts in the rest.

**Chosen:** 1. Merging and closing PRs are outward-facing actions that need approval. A single ordered plan also lets us merge the lockfile-touching PRs one after another and rebase each in turn (`@dependabot rebase`).

## Out of scope
- Upgrading dependencies Dependabot has not opened PRs for.
- Changing the Dependabot config (schedule, grouping).
- Refactoring serializers beyond what alba 4 requires.
- Adding new image features.

## Tests that prove it
- Full `bundle exec rspec` (serializer request specs cover alba output), `rubocop` and `brakeman` green on each PR branch before merge.
- Green CI run on #1 to prove checkout v7 works.
- For image_processing 2: check whether the gem is used at all (`grep`). If it is unused, "close and pin" or "remove the gem" is a valid decision.
