# shellcheck shell=bash

die() {
  printf 'lint-shell: %s\n' "$*" >&2
  exit 2
}

log() {
  if [ "${QUIET:-0}" -eq 1 ]; then
    return 0
  fi
  printf '%s\n' "$*"
}

is_shell_file() {
  local file=$1
  case "$file" in
    *.sh|*.bash) return 0 ;;
  esac
  case "$(basename -- "$file")" in
    .bashrc|.bash_profile|.profile) return 0 ;;
  esac
  return 1
}

collect_from_dir() {
  local dir=$1
  [ -d "$dir" ] || return 0
  find "$dir" -type f \( -name '*.sh' -o -name '*.bash' -o -name '.bashrc' -o -name '.bash_profile' -o -name '.profile' \) -print
}

load_config_paths() {
  local config=$1
  [ -f "$config" ] || return 0
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$config" <<'PY' || true
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    config = json.load(handle)
for entry in config.get("include", []):
    if isinstance(entry, str) and entry:
        print(entry)
PY
  fi
  return 0
}

collect_targets() {
  local root=$1
  local config=$2
  local -a entries=()
  local entry
  local path

  if [ -f "$config" ]; then
    mapfile -t entries < <(load_config_paths "$config")
  fi
  if [ "${#entries[@]}" -eq 0 ]; then
    entries=(bin lib tests)
  fi

  for entry in "${entries[@]}"; do
    path="$root/$entry"
    if [ -d "$path" ]; then
      collect_from_dir "$path"
    elif [ -f "$path" ]; then
      printf '%s\n' "$path"
    fi
  done
}

run_bash_syntax() {
  local file=$1
  local err
  err=$(mktemp "${TMPDIR:-/tmp}/lint-shell.XXXXXX") || die "cannot create temp file"
  if bash -n "$file" 2>"$err"; then
    rm -f "$err"
    return 0
  fi
  printf 'bash -n failed: %s\n' "$file" >&2
  cat "$err" >&2
  rm -f "$err"
  return 1
}

run_shellcheck() {
  local file=$1
  if ! command -v shellcheck >/dev/null 2>&1; then
    return 0
  fi
  shellcheck -S error "$file"
}
