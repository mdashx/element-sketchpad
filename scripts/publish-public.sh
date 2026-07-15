#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./scripts/publish-public.sh [options]

Options:
  --out DIR         Export directory. Defaults to a temporary directory.
  --remote URL      Target git remote.
                    Default: https://github.com/mdashx/element-sketchpad.git
  --branch NAME     Target branch name. Default: master
  --create-repo     Create the GitHub repo with `gh` if it does not exist.
  --push            Push the exported repo to the target remote.
  --keep-export     Keep the export directory instead of deleting it on exit.
  -h, --help        Show this help.

Examples:
  ./scripts/publish-public.sh --create-repo --push
  ./scripts/publish-public.sh --out /tmp/element-sketchpad-public
EOF
}

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REMOTE_URL="https://github.com/mdashx/element-sketchpad.git"
BRANCH="master"
CREATE_REPO=0
PUSH=0
KEEP_EXPORT=0
OUT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --out)
      OUT_DIR="$2"
      shift 2
      ;;
    --remote)
      REMOTE_URL="$2"
      shift 2
      ;;
    --branch)
      BRANCH="$2"
      shift 2
      ;;
    --create-repo)
      CREATE_REPO=1
      shift
      ;;
    --push)
      PUSH=1
      shift
      ;;
    --keep-export)
      KEEP_EXPORT=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$OUT_DIR" ]]; then
  OUT_DIR="$(mktemp -d "${TMPDIR:-/tmp}/element-sketchpad-public.XXXXXX")"
else
  rm -rf "$OUT_DIR"
  mkdir -p "$OUT_DIR"
fi

cleanup() {
  if [[ $KEEP_EXPORT -eq 0 ]]; then
    rm -rf "$OUT_DIR"
  fi
}

trap cleanup EXIT

remove_matching_line_and_continuation() {
  local file="$1"
  local pattern="$2"
  awk -v pat="$pattern" '
    skip {
      skip = 0
      next
    }
    index($0, pat) {
      skip = 1
      next
    }
    { print }
  ' "$file" > "$file.tmp"
  mv "$file.tmp" "$file"
}

sanitize_export() {
  rm -rf "$OUT_DIR/private"

  awk '
    $0 == "## Notes" { exit }
    { print }
  ' "$OUT_DIR/README.md" > "$OUT_DIR/README.md.tmp"
  mv "$OUT_DIR/README.md.tmp" "$OUT_DIR/README.md"

  remove_matching_line_and_continuation "$OUT_DIR/demos/README.md" "private/demos/"
  remove_matching_line_and_continuation "$OUT_DIR/src/README.md" "private/src/"
  remove_matching_line_and_continuation "$OUT_DIR/src/library/README.md" "private/src/library/"

  awk '
    index($0, "private/reference/") { next }
    index($0, "src/drafts/") { next }
    { print }
  ' "$OUT_DIR/docs/SEMILITERATE-SOURCE-GUIDE.md" > "$OUT_DIR/docs/SEMILITERATE-SOURCE-GUIDE.md.tmp"
  mv "$OUT_DIR/docs/SEMILITERATE-SOURCE-GUIDE.md.tmp" "$OUT_DIR/docs/SEMILITERATE-SOURCE-GUIDE.md"

  awk '
    index($0, "private/reference/") { next }
    index($0, "src/drafts/") { next }
    { print }
  ' "$OUT_DIR/docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md" > "$OUT_DIR/docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md.tmp"
  mv "$OUT_DIR/docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md.tmp" "$OUT_DIR/docs/HOW-TO-AUTHOR-ELEMENT-SCHEME-PROGRAMS.md"
}

repo_slug_from_remote() {
  local remote="$1"
  printf '%s\n' "$remote" | sed -E 's#^https://github.com/##; s#\.git$##'
}

ensure_remote_repo() {
  local slug
  slug="$(repo_slug_from_remote "$REMOTE_URL")"

  if gh repo view "$slug" >/dev/null 2>&1; then
    return 0
  fi

  if [[ $CREATE_REPO -eq 0 ]]; then
    echo "Target repo $slug does not exist. Re-run with --create-repo to create it." >&2
    exit 1
  fi

  gh repo create "$slug" --public --disable-issues --disable-wiki
}

publish_export() {
  local head_sha
  head_sha="$(git -C "$ROOT" rev-parse --short HEAD)"

  git -C "$OUT_DIR" init -b "$BRANCH" >/dev/null
  git -C "$OUT_DIR" add -A
  git -C "$OUT_DIR" commit -m "Publish public export from $head_sha" >/dev/null
  git -C "$OUT_DIR" remote add origin "$REMOTE_URL"
  git -C "$OUT_DIR" push --force origin "$BRANCH"
}

git -C "$ROOT" checkout-index --all --prefix="$OUT_DIR/"
sanitize_export

if rg -n "private/" "$OUT_DIR" -g '*.md' >/dev/null; then
  echo "Public export still contains private references." >&2
  rg -n "private/" "$OUT_DIR" -g '*.md' >&2
  exit 1
fi

if [[ $PUSH -eq 1 ]]; then
  ensure_remote_repo
  publish_export
fi

echo "Public export prepared at: $OUT_DIR"
