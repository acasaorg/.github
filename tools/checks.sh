#!/usr/bin/env bash
# Every check of the repository in the current folder, on this computer.
# From a repository next to this one: ../.github/tools/checks.sh
set -euo pipefail

[ -f mise.toml ] && [ -f Makefile ] || { echo "Run this in the top folder of an acasa repository."; exit 2; }
mise install --quiet
PATH="$(mise bin-paths | paste -sd:):$PATH"
export PATH
failed=0
problem() { echo "✗ $1"; failed=1; }

while IFS= read -r doc; do
  grep -qF "](${doc#docs/}" docs/README.md || problem "$doc is not listed in docs/README.md"
done < <(git ls-files 'docs/*.md' | grep -vx docs/README.md)
while IFS= read -r doc; do
  grep -qE '^Status: (Planned|Partial|Shipped) ' <<< "$(sed -n 2,3p "$doc")" \
    || problem "$doc needs 'Status: Planned, Partial or Shipped' under the title"
done < <(git ls-files 'docs/architecture/*.md')

osv-scanner scan source --recursive --allow-no-lockfiles . || problem 'known vulnerabilities, or osv-scanner could not look them up'

# "make verify" is "make check" and the slow checks. Not every repository has slow ones.
goal=check
if grep -q '^verify:' Makefile; then goal=verify; else echo '! No "make verify" here, so only "make check" runs'; fi
make "$goal" || problem "make $goal"

[ "$failed" = 0 ] && echo "✓ All checks passed"
exit "$failed"
