#!/bin/bash
# Runs at the start of every session. Only does work in Claude Code cloud sessions.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0

# Postgres: pre-installed but not running. Loop's config expects port 5433, user loop.
for conf in /etc/postgresql/*/main/postgresql.conf; do
  grep -q "^port = 5433" "$conf" || sed -i "s/^#\?port = .*/port = 5433/" "$conf"
done
service postgresql start >/dev/null 2>&1 || true
su postgres -c "psql -p 5433 -tAc \"SELECT 1 FROM pg_roles WHERE rolname='loop'\"" | grep -q 1 || \
  su postgres -c "psql -p 5433 -c \"CREATE ROLE loop LOGIN SUPERUSER PASSWORD 'loop_dev_password'\"" >/dev/null

# Gems (fast when already installed), then the test database.
bundle check >/dev/null 2>&1 || bundle install --quiet
RAILS_ENV=test bin/rails db:prepare >/dev/null 2>&1 || echo "db:prepare failed: ask Claude to run it and show the error"
exit 0
