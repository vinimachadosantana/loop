# Plan: 002 Dependabot triage

Inputs: `story.md` and `research.md` in this folder. Approach 1 from the story: write the triage doc first and get approval, then act on each PR.

The four open questions from research have not been answered yet. Each one has a **default** below. Approving this plan approves those defaults unless you change them.

| Question | Default in this plan |
|---|---|
| Q1: what to do with #28 | **Close #28 and remove `image_processing`**, because nothing in the app uses it. See step 5, which also covers the alternatives. |
| Q2: take the newer versions? | Take the PRs as opened. Let Dependabot raise alba 4.0.3 on its next weekly run. |
| Q3: merge order | rails → pg → bootsnap → thruster → brakeman → alba → checkout, with a `@dependabot rebase` before each. |
| Q4: local runs or CI only? | A green CI run on the rebased branch is enough. Run things locally only where this plan changes code (steps 1 and 5). |

## 1. Steps (in order)

1. **Pin the serializer output** (files: `spec/requests/api/v1/users_spec.rb`, `spec/requests/api/v1/organizations_spec.rb`). Add tests that check the exact JSON keys for a user (`id name email created_at`, where `created_at` is iso8601) and an organization (`id name slug`). The specs today only spot-check fields such as `slug`. These new tests make alba 4 safe to merge. Ship them in their own small PR to `develop`.
2. **Write `triage.md`** (file: `docs/stories/002-dependabot-triage/triage.md`). It holds one row per PR (class, decision, one-line reason) and lists the breaking changes for the three majors, each marked as affecting or not affecting Loop with the files involved. The content comes from `research.md`. **Stop here for human approval** before any merge or close.
3. **Merge the green PRs in order.** For each of #25 rails, #27 pg, #31 bootsnap, #29 thruster, #26 brakeman, #32 alba and #1 checkout:
   - Comment `@dependabot rebase`.
   - Wait for CI to run on Ruby 3.4.13.
   - Confirm RSpec, RuboCop and Brakeman are all green.
   - Merge, then go to the next PR.

   This step changes no files of our own; each PR edits only `Gemfile`, `Gemfile.lock` or `.github/workflows/ci.yml`. **Every merge needs your go-ahead**, because it is an outward-facing action.
4. **If brakeman 8.1 (#26) flags new warnings,** mark it "merge after changes". Fix the flagged code, or add an entry to `config/brakeman.ignore` with a reason, on that branch. The check that must pass is brakeman.
5. **#28 image_processing** (decision: merge after changes, done as a replacement PR). On our branch:
   - Remove `gem "image_processing"` from `Gemfile` and update `Gemfile.lock`.
   - Close #28 with a comment that links to the replacement PR.

   The checks that must pass are rspec, rubocop and brakeman. Active Storage stays loaded: the Rails 8.1 vips transformer loads `image_processing` only when that gem is bundled, and the local rspec run will confirm this. If boot still fails without the gem, fall back to **adding `gem "ruby-vips"`**. The reason for that gem would be the security fixes in image_processing 2.x, and the triage doc would then name the CI requirement for libvips.
6. **Close out.** Fill in `triage.md` with the merged PR numbers and the CI run links.

## 2. Tests first, mapped to acceptance criteria

| Acceptance criterion | Test | How it fails first |
|---|---|---|
| Each PR has a class, decision and reason | A review checklist in `triage.md`: 8 rows, none with an empty cell | The file does not exist yet |
| The breaking changes of each major are listed | Each major has a section in `triage.md` that lists every breaking change from its changelog | The file does not exist yet |
| alba 4 does not change the API output (part of "CI green") | The exact-key specs from step 1 | **These do not fail first.** They describe behaviour that already exists and pass on 3.11. They prove alba 4 keeps the output the same. To check that they really test something, temporarily remove an attribute and watch them go red. |
| "Merge after changes" for #28 | The current `bundle exec rspec` on #28 | It is already red today (`LoadError` from ruby-vips). It turns green after step 5. |
| Green CI on each merged branch | CI on each rebased PR | Each must be green before merging |

## 3. Migrations

None. No schema change.

## 4. What is verified automatically, and what needs a human

- **Automatic:** RSpec, RuboCop and Brakeman in CI on every rebased PR. Local rspec, rubocop and brakeman for steps 1 and 5, with the output shown.
- **Human:**
  - Approve `triage.md`.
  - Approve each merge and each close.
  - Confirm that removing `image_processing` is acceptable, which means no image variants are planned.
  - Look at the Actions tab once after #1 merges to confirm checkout v7 ran on a push to `develop`.

## 5. Out of scope, noticed

- Active Storage is loaded and configured, but nothing uses it and its tables don't exist. Removing it fully is a separate story.
- alba 4.0.3 and image_processing 2.3.x are already out, newer than the PR versions.
- `ruby/setup-ruby@v1` is unpinned.
- Dependabot grouping would reduce lockfile conflicts. The story excludes config changes.
