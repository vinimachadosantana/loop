# Loop

Multi-tenant Rails 8.1 JSON API (Ruby 3.4, PostgreSQL). Users belong to organizations through memberships (role: member | admin).

## Commands
- Tests: `bundle exec rspec` (single file: `bundle exec rspec spec/requests/api/v1/organizations_spec.rb`)
- Lint: `bundle exec rubocop` (rubocop-rails-omakase)
- Security: `bundle exec brakeman --no-pager` and `bundle exec bundle-audit check --update`
- DB: `bin/rails db:prepare`
CI runs all three (RSpec, RuboCop, Brakeman) on PRs to main and develop. All must pass.

## Conventions (follow the existing code)
- Routes live under `namespace :api { namespace :v1 }`. Controllers inherit `Api::V1::BaseController`.
- Auth: bearer token in the `Authorization` header (`app/controllers/concerns/authentication.rb`). Current user via `Current.user`. Public actions use `allow_unauthenticated_access only: [...]`.
- Authorization: Pundit. Every action calls `authorize`; index actions use `policy_scope` (enforced by `verify_authorized` / `verify_policy_scoped`). Never skip these to make a test pass.
- Errors: raise and let `BaseController` render `{ error: { code, message, details } }`. Use bang methods (`create!`, `save!`).
- JSON: Alba serializers in `app/serializers`.
- Strong params: `params.expect(...)`.
- Multi-step writes go in `ActiveRecord::Base.transaction`.
- Data rules that matter get a DB constraint (unique index, NOT NULL, FK), not only a validation.
- Tests: request specs for endpoints (`spec/requests/api/v1`), policy specs for Pundit, FactoryBot factories, `auth_headers_for(user)` helper.

## Never
- Skip or weaken authorization, or scope data outside the user's organizations.
- Add a gem without saying why in the plan.
- Edit `db/schema.rb` by hand; write a migration.
- Mark work done without running rspec, rubocop and brakeman and showing the result.

## Workflow
Work is tracked as stories in `docs/stories/NNN-name/`. Phases: `/story` → `/research` → `/plan` (human approval) → `/implement` → review. Significant decisions get an ADR (`/adr`). Each phase writes a file; read the earlier files instead of re-exploring the code.

# Compact instructions
When compacting, keep: the story's acceptance criteria, the approved plan, test results, and open questions.
