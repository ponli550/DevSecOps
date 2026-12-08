#!/bin/bash
# Repo checks: PHP syntax, no secrets in tracked files, secret files ignored.
# Exit 0 only when every check passes. Used with: devself-team step done <n> --run "bash scripts/check.sh"
set -u
cd "$(dirname "$0")/.."
fail=0

if command -v php >/dev/null 2>&1; then
  for f in app/*.php scripts/*.php; do
    php -l "$f" >/dev/null || { echo "FAIL php syntax: $f"; fail=1; }
  done
  echo "ok   php syntax"
else
  echo "skip php syntax (php not installed here)"
fi

if git grep -n -I -E 'AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|[0-9]{12}:(user|role)/' -- . ':!scripts/check.sh' >/dev/null; then
  echo "FAIL possible secret or account ID in a tracked file:"
  git grep -n -I -E 'AKIA[0-9A-Z]{16}|BEGIN [A-Z ]*PRIVATE KEY|[0-9]{12}:(user|role)/' -- . ':!scripts/check.sh' | cut -d: -f1,2
  fail=1
else
  echo "ok   no keys or account ARNs in tracked files"
fi

for f in .env x.pem x.key; do
  git check-ignore -q "$f" || { echo "FAIL $f is not gitignored"; fail=1; }
done
[ -z "$(git ls-files | grep -E '(^|/)\.env$|\.pem$|\.key$')" ] || { echo "FAIL secret file is tracked"; fail=1; }
echo "ok   secret files ignored and untracked"

[ "$fail" -eq 0 ] && echo "ALL CHECKS PASSED" || echo "CHECKS FAILED"
exit "$fail"
