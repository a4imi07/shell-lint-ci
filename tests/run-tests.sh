#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
LINT="$ROOT_DIR/bin/lint-shell"
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/lint-shell-tests.XXXXXX")
FAILED=0

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

check_pass() {
  local name=$1
  shift
  if "$@"; then
    printf 'ok - %s\n' "$name"
  else
    printf 'not ok - %s\n' "$name"
    FAILED=1
  fi
}

check_fail() {
  local name=$1
  shift
  if "$@"; then
    printf 'not ok - %s\n' "$name"
    FAILED=1
  else
    printf 'ok - %s\n' "$name"
  fi
}

GOOD_DIR="$TMP_DIR/good"
BAD_DIR="$TMP_DIR/bad"
CONFIG_DIR="$TMP_DIR/config"
mkdir -p "$GOOD_DIR/bin" "$BAD_DIR/bin" "$CONFIG_DIR/scripts"

cat > "$GOOD_DIR/bin/good.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
name="world"
printf 'hello %s\n' "$name"
SH

cat > "$BAD_DIR/bin/bad.sh" <<'SH'
#!/usr/bin/env bash
if [ 1 -eq 1 ]; then
  printf 'oops\n'
SH

cat > "$CONFIG_DIR/scripts/one.sh" <<'SH'
#!/usr/bin/env bash
printf 'configured\n'
SH

cat > "$CONFIG_DIR/lint-shell.json" <<'JSON'
{
  "version": 1,
  "include": ["scripts"]
}
JSON

check_pass "help exits zero" "$LINT" --help
check_pass "good tree passes" "$LINT" --root "$GOOD_DIR" --no-shellcheck
check_pass "config include passes" "$LINT" --root "$CONFIG_DIR" --config "$CONFIG_DIR/lint-shell.json" --no-shellcheck
check_fail "bad tree fails" "$LINT" --root "$BAD_DIR" --no-shellcheck
check_fail "unknown option fails" "$LINT" --bogus

if [ "$FAILED" -eq 0 ]; then
  printf 'all tests passed\n'
else
  printf 'some tests failed\n' >&2
fi
exit "$FAILED"
