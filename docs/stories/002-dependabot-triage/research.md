# Research: 002 Dependabot triage

Researched 2026-12-14. PR states come from `gh api` and current CI check runs on each PR head.

## 1. Files involved

- `Gemfile`: declares `image_processing "~> 1.2"` (blocks #28 without a Gemfile edit), `alba` (no pin), `pg "~> 1.1"`, `rails "~> 8.1.3", ">= 8.1.3.1"`, and `brakeman` (dev/test).
- `Gemfile.lock`: today alba 3.11.0, bootsnap 1.24.6, brakeman 8.0.5, image_processing 1.14.0 (with mini_magick 5.3.3 and ruby-vips 2.3.0 pulled in as hard deps), pg 1.6.3, rails 8.1.3.1, thruster 0.1.23. Every bundler PR edits this file.
- `app/serializers/organization_serializer.rb`: `include Alba::Resource` plus `attributes :id, :name, :slug`.
- `app/serializers/user_serializer.rb`: `attributes :id, :name, :email` and a block `attribute :created_at` that returns iso8601.
- `.github/workflows/ci.yml`: three jobs (RSpec, RuboCop, Brakeman). Each one uses `actions/checkout@v6` and `ruby/setup-ruby@v1`. Triggers are `pull_request` and `push` on main and develop; it does not use `pull_request_target`.
- `config/application.rb:8`: `require "active_storage/engine"`. The `active_storage.service` setting appears in all three env files, but there are no `has_one_attached`, `variant` or `ImageProcessing` uses in `app/`, and no Active Storage tables in `db/schema.rb`.
- `.github/dependabot.yml`: weekly bundler and github-actions updates. This story does not change it.

## 2. PR state today

| PR | Files | CI on head |
|----|-------|-----------|
| #32 alba 4.0.2 | Gemfile.lock | all green |
| #31 bootsnap | Gemfile.lock | all green |
| #29 thruster | Gemfile.lock | all green |
| #28 image_processing 2.2.0 | Gemfile, Gemfile.lock | **RSpec fails**: `LoadError: ImageProcessing::Vips requires the ruby-vips gem`, raised from `activestorage/transformers/vips.rb` at boot |
| #27 pg 1.7.0 | Gemfile, Gemfile.lock | all green |
| #26 brakeman 8.1.0 | Gemfile.lock | all green |
| #25 rails 8.1.4 | Gemfile, Gemfile.lock | all green |
| #1 actions/checkout v7 | ci.yml | all green |

## 3. Breaking changes in the major bumps

**alba 4.0.0 – 4.0.2** (source: CHANGELOG)
- Removed `Alba.enable_inference!`, `disable_inference!` and `inferring`. **Not affecting**: none of them is used.
- Removed `Alba.resource_with`. **Not affecting**.
- Removed support for overriding `Resource#attributes`. **Not affecting**: the serializers call the `attributes` class macro and override nothing.
- Removed the `converter` and `collection_converter` hooks. **Not affecting**.
- Removed the `select:` kwarg on `Resource#initialize`. **Not affecting**.
- `#nil?` is now called only when a nil handler is set. **Not affecting**: no nil handler is set.
- 4.0.1 renamed `Alba::Association.new(condition:)` to `modifier:`. **Not affecting**: there are no associations.
- Conclusion: no changes needed in `app/serializers/**`. 4.0.3 (2026-11-07) fixes a multithread bug in inline layouts and is newer than the PR's 4.0.2.

**image_processing 2.0.0 – 2.2.0** (source: CHANGELOG)
- `mini_magick` and `ruby-vips` are now soft dependencies that must be added to the Gemfile. **Affecting**: this is the CI failure. Active Storage's vips transformer loads at boot.
- Unfuzzed vips loaders are now blocked by default. Sharpening after resize is now off by default. **Not affecting**: there is no image processing in the app.
- MiniMagick `#composite` `:compose`/`:geometry` kwargs were removed. **Not affecting**.
- Ruby 3.0+ is required (3.2+ from 2.3.0). **Not affecting**: the app runs Ruby 3.4.
- 2.0.1, 2.0.3, 2.2.1, 2.3.0 and 2.3.1 fix RCE and file-read issues. The 1.x line we are on does not get these fixes. The fixes matter only when operation names come from user input, which Loop never does.
- The gem is **unused** by app code. It is only the Rails default for Active Storage variants.

**actions/checkout v7.0.0 / v7.0.1** (source: CHANGELOG)
- v7 blocks checking out fork PRs under `pull_request_target` and `workflow_run`. **Not affecting**: `ci.yml` uses neither trigger.
- v7.0.1 contains small fixes only. CI on #1 is already green.

## 4. Risks and edge cases the story did not name

- **Stale CI results.** Every PR's CI run used Ruby 3.4.1 (the #28 log shows `ruby-3.4.1` in its cache key), but main moved to 3.4.13 in #34. Each PR needs a `@dependabot rebase` and a fresh green run before merge, not only after a conflict.
- **Lockfile conflicts.** Seven PRs edit `Gemfile.lock`. #25 (rails) also changes the activestorage, actionpack and other gem versions, so it should go first and the PRs after it rebase in order.
- **Possible fixes for #28.** (a) Add `gem "ruby-vips"` to the Gemfile. That is a gem addition, so the plan must say why. (b) Remove `image_processing` and stop loading Active Storage, because nothing uses it. That needs a change to `config/application.rb`, and the story says "no new image features" but is silent on removing them. (c) Close #28 and keep 1.x, which leaves us without the 2.x security fixes. Under (a), the CI runner also needs the libvips system library at runtime, and the ruby-vips gem only loads lazily.
- **Brakeman 8.1 may add new checks**, which could turn the Brakeman job red on later PRs after #26 merges. It is green on #26 itself.
- **Superseded versions.** alba 4.0.3 and image_processing 2.3.1 are already out. Dependabot may replace #32 and #28 with new PRs, so PR numbers in the triage could change.
- **#1 is old** (it was opened when the repo was created). A rebase may conflict with later edits to `ci.yml`.
- **No local DB check yet.** Running rspec locally per branch needs PostgreSQL. I have not run anything in this phase.

## 5. Documentation consulted

- https://raw.githubusercontent.com/okuramasafumi/alba/main/CHANGELOG.md
- https://raw.githubusercontent.com/janko/image_processing/master/CHANGELOG.md
- https://raw.githubusercontent.com/actions/checkout/main/CHANGELOG.md
- PR #28's Dependabot body and its RSpec job log (GitHub Actions run 37789647587)

I read no Rails Guides or API pages. The Active Storage behaviour above comes from the CI stack trace, not the guides.

## 6. Open questions for the human

1. For #28, which option: add `ruby-vips`, remove `image_processing` and Active Storage (it is unused), or close and stay on 1.x?
2. Should I ask Dependabot to bump to alba 4.0.3 or image_processing 2.3.1, or take the PRs as opened?
3. Is the merge order rails → pg → bootsnap → thruster → brakeman → alba → checkout OK, with an `@dependabot rebase` before each?
4. Do you want local rspec runs on each branch in addition to CI, or is a green CI on the rebased branch enough?
