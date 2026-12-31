#!/usr/bin/env bash
# Run the PL/SQL syntax regression suite.
# Works in Git Bash on Windows, Linux, and GitHub Actions.
#
#   test/run_tests.sh
#   test/run_tests.sh --update
#   test/run_tests.sh --vim /path/to/vim
#   VIM=/path/to/vim test/run_tests.sh

set -euo pipefail

UPDATE=0
VIM_BIN="${VIM:-}"
ASSERT_ONLY=0

usage() {
  cat <<'EOF'
Usage: test/run_tests.sh [--update] [--vim PATH] [--assertions-only]

  --update            Rewrite committed dumps under test/dumps/ from current output.
  --vim PATH          Vim or Neovim executable to use (default: $VIM, then vim, then nvim).
  --assertions-only   Run focused assertions and skip golden-file comparison.
  -h, --help          Show this help.

The suite does not use a colorscheme. Golden files record syntax group names
from synID(), plus foldlevel() in fold mode.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --update) UPDATE=1 ;;
    --assertions-only) ASSERT_ONLY=1 ;;
    --vim)
      if [[ $# -lt 2 ]]; then
        echo "run_tests.sh: --vim requires a path" >&2
        exit 2
      fi
      VIM_BIN="$2"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "run_tests.sh: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DUMP_DIR="$ROOT/test/dumps"
FAILED_DIR="$ROOT/test/failed"

if [[ -z "$VIM_BIN" ]]; then
  if command -v vim >/dev/null 2>&1; then
    VIM_BIN="$(command -v vim)"
  elif command -v nvim >/dev/null 2>&1; then
    VIM_BIN="$(command -v nvim)"
  else
    echo "run_tests.sh: vim or nvim not found on PATH" >&2
    exit 1
  fi
fi

if [[ ! -x "$VIM_BIN" ]] && ! command -v "$VIM_BIN" >/dev/null 2>&1; then
  echo "run_tests.sh: editor not found: $VIM_BIN" >&2
  exit 1
fi

# Git Bash + native Windows Vim need mixed paths such as C:/repo/test/foo.sql.
vim_path() {
  local p="$1"
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$p"
  else
    printf '%s\n' "$p"
  fi
}

is_nvim=0
version_line="$("$VIM_BIN" --version 2>/dev/null | head -n 1 || true)"
if printf '%s\n' "$version_line" | grep -qi nvim; then
  is_nvim=1
fi

run_editor() {
  local script="$1"
  local root_vim input_vim output_vim
  root_vim="$(vim_path "$ROOT")"
  input_vim="$(vim_path "${PLSQL_TEST_INPUT:-}")"
  output_vim="$(vim_path "$PLSQL_TEST_OUTPUT")"
  if [[ "$is_nvim" -eq 1 ]]; then
    PLSQL_TEST_ROOT="$root_vim" \
    PLSQL_TEST_INPUT="$input_vim" \
    PLSQL_TEST_OUTPUT="$output_vim" \
    PLSQL_TEST_MODE="${PLSQL_TEST_MODE:-}" \
      "$VIM_BIN" -u NONE -n -es -S "$(vim_path "$script")"
  else
    PLSQL_TEST_ROOT="$root_vim" \
    PLSQL_TEST_INPUT="$input_vim" \
    PLSQL_TEST_OUTPUT="$output_vim" \
    PLSQL_TEST_MODE="${PLSQL_TEST_MODE:-}" \
      "$VIM_BIN" -N -u NONE -n -es -S "$(vim_path "$script")"
  fi
}

strip_cr() {
  tr -d '\r'
}

INPUTS=(
  plsql.pls
  select_fold.sql
  update.sql
  update_non_dml.sql
  with.sql
  set.sql
)
MODES=(default fold legacy)

mkdir -p "$FAILED_DIR"
rm -f "$FAILED_DIR"/*.dump "$FAILED_DIR"/*.diff "$FAILED_DIR"/assert.log "$FAILED_DIR"/*.err 2>/dev/null || true

echo "PL/SQL syntax tests"
echo "  editor: $VIM_BIN"
echo "  version: $version_line"
echo "  root: $ROOT"

fail_count=0
ok_count=0

if [[ "$ASSERT_ONLY" -eq 0 ]]; then
  for mode in "${MODES[@]}"; do
    mkdir -p "$DUMP_DIR/$mode"
    for input in "${INPUTS[@]}"; do
      src="$ROOT/test/$input"
      expected="$DUMP_DIR/$mode/$input.dump"
      actual="$FAILED_DIR/${mode}_${input}.dump"
      if [[ ! -f "$src" ]]; then
        echo "MISSING input: test/$input" >&2
        fail_count=$((fail_count + 1))
        continue
      fi

      PLSQL_TEST_INPUT="$src" \
      PLSQL_TEST_OUTPUT="$actual" \
      PLSQL_TEST_MODE="$mode" \
        run_editor "$ROOT/test/dump_syntax.vim"

      if [[ ! -f "$actual" ]]; then
        echo "FAIL dump $mode/$input: editor produced no dump" >&2
        fail_count=$((fail_count + 1))
        continue
      fi

      # Keep dumps LF-only even if a Windows editor wrote CRLF.
      strip_cr < "$actual" > "$actual.tmp"
      mv "$actual.tmp" "$actual"

      if [[ "$UPDATE" -eq 1 ]]; then
        cp "$actual" "$expected"
        echo "UPDATED $mode/$input.dump"
        ok_count=$((ok_count + 1))
        continue
      fi

      if [[ ! -f "$expected" ]]; then
        echo "FAIL dump $mode/$input: missing expected file test/dumps/$mode/$input.dump"
        echo "  Run test/run_tests.sh --update after reviewing the new dump in test/failed/"
        fail_count=$((fail_count + 1))
        continue
      fi

      strip_cr < "$expected" > "$FAILED_DIR/${mode}_${input}.expected"
      if diff -u "$FAILED_DIR/${mode}_${input}.expected" "$actual" > "$FAILED_DIR/${mode}_${input}.diff"; then
        rm -f "$FAILED_DIR/${mode}_${input}.expected"
        rm -f "$FAILED_DIR/${mode}_${input}.diff"
        echo "OK   dump $mode/$input"
        ok_count=$((ok_count + 1))
      else
        echo "FAIL dump $mode/$input"
        echo "----- diff expected test/dumps/$mode/$input.dump vs current -----"
        cat "$FAILED_DIR/${mode}_${input}.diff"
        echo "----- end diff -----"
        fail_count=$((fail_count + 1))
      fi
    done
  done
fi

assert_log="$FAILED_DIR/assert.log"
PLSQL_TEST_INPUT="" \
PLSQL_TEST_OUTPUT="$assert_log" \
PLSQL_TEST_MODE="" \
  run_editor "$ROOT/test/assert_syntax.vim" || true

if [[ -f "$assert_log" ]]; then
  strip_cr < "$assert_log" > "$assert_log.tmp"
  mv "$assert_log.tmp" "$assert_log"
  cat "$assert_log"
  if grep -q '^assertions failed: 0$' "$assert_log"; then
    echo "OK   assertions"
    ok_count=$((ok_count + 1))
  else
    echo "FAIL assertions"
    fail_count=$((fail_count + 1))
  fi
else
  echo "FAIL assertions: no log written"
  fail_count=$((fail_count + 1))
fi

echo
echo "OK: $ok_count"
echo "FAILED: $fail_count"

if [[ "$fail_count" -ne 0 ]]; then
  echo "Failed dumps and diffs are in test/failed/"
  exit 1
fi

if [[ "$UPDATE" -eq 1 ]]; then
  echo "Review with: git diff test/dumps"
fi

exit 0
