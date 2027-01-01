#!/usr/bin/env bash
# Install syntax/plsql.vim, ftplugin/plsql.vim, and doc/plsql.txt into a Vim
# runtime directory. Works on Linux, macOS, and Git Bash on Windows.
#
#   bash install.sh
#   bash install.sh --dest DIR
#   bash install.sh DIR
#   bash install.sh --nvim
#   bash install.sh --no-doc
#   bash install.sh --dry-run
#   bash install.sh --help

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash install.sh [DIR] [--dest DIR] [--nvim] [--backup-dir DIR] [--no-doc] [--dry-run]

Copy this repository's syntax/plsql.vim, ftplugin/plsql.vim, and doc/plsql.txt
into a Vim runtime directory. Existing copies are backed up first. Backups are
never deleted. After installing the help file, :helptags is run on the
destination doc folder.

Default destination:
  Git Bash or MSYS     $HOME/vimfiles
  Linux and macOS      $HOME/.vim
  --nvim               $HOME/.config/nvim

Options:
  DIR, --dest DIR      Install under DIR instead of the default.
  --nvim               Install under $HOME/.config/nvim.
  --backup-dir DIR     Backup root (default: $HOME/.vim_plsql_backup).
                       Files go in DIR/<YYYYMMDD-HHMMSS>/.
  --no-doc             Do not install doc/plsql.txt or run :helptags.
  --dry-run            Print actions without copying files or creating folders.
  -h, --help           Show this help.

Examples:
  bash install.sh
  bash install.sh --dest "$HOME/vimfiles"
  bash install.sh --backup-dir /c/temp/grok-bot/vim_plsql_syntax
  bash install.sh --nvim --dry-run
  bash install.sh --no-doc
EOF
}

die() {
  echo "install.sh: $*" >&2
  exit 1
}

need_arg() {
  local opt="$1"
  local val="${2-}"
  if [[ -z "$val" ]]; then
    echo "install.sh: $opt requires a directory" >&2
    usage >&2
    exit 2
  fi
}

# Convert a Windows path such as C:\temp\foo when Git Bash provides cygpath.
normalize_path() {
  local p="$1"
  if command -v cygpath >/dev/null 2>&1; then
    case "$p" in
      [A-Za-z]:\\*|[A-Za-z]:/*)
        cygpath -u "$p"
        return
        ;;
    esac
  fi
  printf '%s\n' "$p"
}

is_git_bash_or_msys() {
  case "${MSYSTEM:-}" in
    MINGW*|MSYS*|UCRT*|CLANG*) return 0 ;;
  esac
  case "$(uname -s 2>/dev/null || true)" in
    MINGW*|MSYS*) return 0 ;;
  esac
  return 1
}

DEST=""
POSITIONAL_DEST=""
BACKUP_ROOT=""
DRY_RUN=0
USE_NVIM=0
INSTALL_DOC=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dest)
      need_arg "$1" "${2-}"
      DEST="$2"
      shift
      ;;
    --backup-dir)
      need_arg "$1" "${2-}"
      BACKUP_ROOT="$2"
      shift
      ;;
    --nvim)
      USE_NVIM=1
      ;;
    --no-doc)
      INSTALL_DOC=0
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      break
      ;;
    -*)
      echo "install.sh: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
    *)
      if [[ -n "$POSITIONAL_DEST" ]]; then
        echo "install.sh: extra argument: $1" >&2
        usage >&2
        exit 2
      fi
      POSITIONAL_DEST="$1"
      ;;
  esac
  shift
done

if [[ $# -gt 0 ]]; then
  if [[ -n "$POSITIONAL_DEST" ]]; then
    echo "install.sh: extra argument: $1" >&2
    usage >&2
    exit 2
  fi
  POSITIONAL_DEST="$1"
  shift
  if [[ $# -gt 0 ]]; then
    echo "install.sh: extra argument: $1" >&2
    usage >&2
    exit 2
  fi
fi

if [[ -n "$DEST" && -n "$POSITIONAL_DEST" ]]; then
  die "give the destination once, as DIR or --dest DIR"
fi
if [[ -z "$DEST" && -n "$POSITIONAL_DEST" ]]; then
  DEST="$POSITIONAL_DEST"
fi

if [[ -z "${HOME:-}" ]]; then
  die "HOME is not set"
fi

if [[ -z "$DEST" ]]; then
  if [[ "$USE_NVIM" -eq 1 ]]; then
    DEST="$HOME/.config/nvim"
  elif is_git_bash_or_msys; then
    DEST="$HOME/vimfiles"
  else
    DEST="$HOME/.vim"
  fi
elif [[ "$USE_NVIM" -eq 1 ]]; then
  echo "install.sh: --dest overrides --nvim; installing to $DEST" >&2
fi

if [[ -z "$BACKUP_ROOT" ]]; then
  BACKUP_ROOT="$HOME/.vim_plsql_backup"
fi

DEST="$(normalize_path "$DEST")"
BACKUP_ROOT="$(normalize_path "$BACKUP_ROOT")"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_SYNTAX="$SCRIPT_DIR/syntax/plsql.vim"
SRC_FTPLUGIN="$SCRIPT_DIR/ftplugin/plsql.vim"
SRC_DOC="$SCRIPT_DIR/doc/plsql.txt"

[[ -f "$SRC_SYNTAX" ]] || die "missing source file: $SRC_SYNTAX"
[[ -f "$SRC_FTPLUGIN" ]] || die "missing source file: $SRC_FTPLUGIN"
if [[ "$INSTALL_DOC" -eq 1 ]]; then
  [[ -f "$SRC_DOC" ]] || die "missing source file: $SRC_DOC"
fi

find_helptags_editor() {
  if command -v vim >/dev/null 2>&1; then
    printf '%s\n' vim
  elif command -v nvim >/dev/null 2>&1; then
    printf '%s\n' nvim
  else
    return 1
  fi
}

run_helptags() {
  local docdir="$1"
  local editor
  editor="$(find_helptags_editor)" || die "vim or nvim is required to run :helptags"
  DOC_DIR="$docdir" "$editor" -N -u NONE -n -es \
    -c 'execute "helptags" fnameescape($DOC_DIR)' \
    -c qa! || die "helptags failed for $docdir"
}

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"
n=2
while [[ -e "$BACKUP_DIR" ]]; do
  BACKUP_DIR="$BACKUP_ROOT/${STAMP}-$n"
  n=$((n + 1))
done

FILES=(
  "syntax/plsql.vim|$SRC_SYNTAX|$DEST/syntax/plsql.vim"
  "ftplugin/plsql.vim|$SRC_FTPLUGIN|$DEST/ftplugin/plsql.vim"
)
if [[ "$INSTALL_DOC" -eq 1 ]]; then
  FILES+=("doc/plsql.txt|$SRC_DOC|$DEST/doc/plsql.txt")
fi

echo "PL/SQL Vim install"
echo "  source: $SCRIPT_DIR"
echo "  destination: $DEST"
echo "  backup root: $BACKUP_ROOT"
if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "  mode: dry-run"
fi
if [[ "$INSTALL_DOC" -eq 0 ]]; then
  echo "  help file: skipped (--no-doc)"
fi

backed_up=0
for entry in "${FILES[@]}"; do
  rel="${entry%%|*}"
  rest="${entry#*|}"
  src="${rest%%|*}"
  dst="${rest#*|}"
  if [[ -e "$dst" ]]; then
    backup_path="$BACKUP_DIR/$rel"
    if [[ "$DRY_RUN" -eq 1 ]]; then
      echo "Would back up: $dst -> $backup_path"
    else
      mkdir -p "$(dirname "$backup_path")" || die "could not create backup folder: $(dirname "$backup_path")"
      cp "$dst" "$backup_path" || die "could not back up: $dst"
      echo "Backed up: $dst -> $backup_path"
    fi
    backed_up=$((backed_up + 1))
  fi
done

if [[ "$backed_up" -eq 0 ]]; then
  echo "No existing files to back up."
elif [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Would use backup folder: $BACKUP_DIR"
else
  echo "Backup folder: $BACKUP_DIR"
fi

for entry in "${FILES[@]}"; do
  rel="${entry%%|*}"
  rest="${entry#*|}"
  src="${rest%%|*}"
  dst="${rest#*|}"
  dest_dir="$(dirname "$dst")"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    if [[ ! -d "$dest_dir" ]]; then
      echo "Would create: $dest_dir"
    fi
    echo "Would install: $src -> $dst"
  else
    mkdir -p "$dest_dir" || die "could not create destination folder: $dest_dir"
    cp "$src" "$dst" || die "could not install: $dst"
    echo "Installed: $src -> $dst"
  fi
done

if [[ "$INSTALL_DOC" -eq 1 ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "Would run :helptags $DEST/doc"
  else
    run_helptags "$DEST/doc"
    echo "Generated help tags: $DEST/doc/tags"
  fi
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
  echo "Dry run complete. No files were changed."
else
  echo "Install complete."
fi
