#!/bin/bash
# Setup script for the Claude Code cloud environment (runs once, as root, on Ubuntu).
# Installs the Ruby version pinned in .ruby-version, which the base image does not include.
set -u
V="$(cat .ruby-version 2>/dev/null || echo 3.4.13)"
if ! rbenv versions --bare 2>/dev/null | grep -qx "$V"; then
  RB="$(rbenv root)/plugins/ruby-build"
  [ -d "$RB/.git" ] && git -C "$RB" pull -q || true
  rbenv install -s "$V" || true
fi
apt-get install -y -q libpq-dev libyaml-dev >/dev/null 2>&1 || true
exit 0
