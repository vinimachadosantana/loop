# Triage: 002 Dependabot PRs

Status: **awaiting approval**. Nothing has been merged or closed yet.
Before each merge: `@dependabot rebase`, then RSpec, RuboCop and Brakeman green on Ruby 3.4.13. Every PR's existing CI run predates #34 and used Ruby 3.4.1.

## Decisions (merge in this order)

| # | PR | Bump | Class | Decision | Reason |
|---|----|------|-------|----------|--------|
| 1 | #25 | rails 8.1.3.1 → 8.1.4 | patch | merge | Patch release with fixes. CI green. It goes first because it moves the most lockfile lines. |
| 2 | #27 | pg 1.6.3 → 1.7.0 | minor | merge | Minor driver update. CI green. |
| 3 | #31 | bootsnap 1.24.6 → 1.26.1 | minor | merge | Boot cache only. CI green. |
| 4 | #29 | thruster 0.1.23 → 0.1.27 | patch | merge | Production proxy only. CI green. |
| 5 | #26 | brakeman 8.0.5 → 8.1.0 (dev) | minor | merge | Dev tool. CI green. If the rebase brings new warnings, this becomes "merge after changes": fix the code or add a `config/brakeman.ignore` entry with a reason (check: brakeman). |
| 6 | #32 | alba 3.11.0 → 4.0.2 | major | merge after #35 | None of the breaking changes touch our serializers (see below). PR #35 must merge first so the exact-output specs guard this upgrade (check: rspec). |
| 7 | #1 | actions/checkout v6 → v7 | major | merge | The only breaking change hits triggers we don't use. CI green on v7. |
| 8 | #28 | image_processing 1.14.0 → 2.2.0 | major | close; replace with a PR that removes the gem | Nothing in the app uses it, and 2.x fails at boot without `ruby-vips` (see below). |

## Breaking changes in the majors

### alba 4.0.0–4.0.2: files `app/serializers/**`
| Breaking change | Affects Loop? |
|---|---|
| Removed `Alba.enable_inference!`, `disable_inference!` and `inferring` | No: not used |
| Removed `Alba.resource_with` | No: not used |
| Removed support for overriding `Resource#attributes` | No: we use the `attributes` macro and override nothing |
| Removed the `converter` and `collection_converter` hooks | No: not used |
| Removed the `select:` keyword from `Resource#initialize` | No: not used |
| `#nil?` is called only when a nil handler is set | No: no nil handler |
| `Alba::Association.new(condition:)` renamed to `modifier:` (4.0.1) | No: we have no associations |

### image_processing 2.0.0–2.2.0: files `Gemfile`, `Gemfile.lock`
| Breaking change | Affects Loop? |
|---|---|
| `mini_magick` and `ruby-vips` are now soft dependencies and must be added to the Gemfile | **Yes**: RSpec fails on #28 with `LoadError: ImageProcessing::Vips requires the ruby-vips gem`, raised from Active Storage's vips transformer at boot |
| Unfuzzed vips loaders are blocked by default | No: no image processing in the app |
| Sharpening after resize is off by default | No: same reason |
| MiniMagick `#composite` `:compose`/`:geometry` removed | No: not used |
| Ruby 3.0+ required | No: we run Ruby 3.4 |

**Change required:** a new PR to `develop` that removes `gem "image_processing"` from `Gemfile` and updates `Gemfile.lock` (checks: rspec, rubocop, brakeman). If the app still fails to boot without the gem, fall back to keeping it and adding `gem "ruby-vips"` (reason: the security fixes in image_processing 2.x). In that case CI also needs libvips installed. After the replacement PR is open, close #28 with a comment that links to it.

### actions/checkout v7.0.0–v7.0.1: file `.github/workflows/ci.yml`
| Breaking change | Affects Loop? |
|---|---|
| Blocks checking out fork PRs under `pull_request_target` and `workflow_run` | No: `ci.yml` triggers only on `pull_request` and `push` |

## Results (fill in as merged)

| PR | Merged | CI run |
|----|--------|--------|
| #35 (serializer specs) | | |
| #25 | | |
| #27 | | |
| #31 | | |
| #29 | | |
| #26 | | |
| #32 | | |
| #1 | | |
| #28 → replacement | | |
