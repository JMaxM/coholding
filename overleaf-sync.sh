#!/usr/bin/env bash
# Push/pull between local paper/ and Overleaf.
#
# Usage:
#   bash overleaf-sync.sh push "commit message"
#   bash overleaf-sync.sh pull
#   bash overleaf-sync.sh status
#
# Overleaf stores files at project root level, so local paper/main.tex becomes
# main.tex on Overleaf. The push action intentionally excludes paper/drafts/
# and paper/reviews/ so local Word drafts and referee files are not uploaded.

set -euo pipefail

require_overleaf_remote() {
  if ! git remote | grep -q "^overleaf$"; then
    echo "ERROR: No 'overleaf' remote found."
    echo "Add one with:"
    echo "  git remote add overleaf https://git:<TOKEN>@git.overleaf.com/<PROJECT_ID>"
    exit 1
  fi
}

collect_payload_files() {
  local files=()

  while IFS= read -r -d '' file; do
    files+=("$file")
  done < <(
    {
      find paper -maxdepth 1 -type f \( -name "*.tex" -o -name "*.bib" -o -name "*.bst" \) -print0 2>/dev/null
      find paper/figures -type f \( -name "*.pdf" -o -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" \) -print0 2>/dev/null
      find paper/tables -type f \( -name "*.tex" -o -name "*.csv" \) -print0 2>/dev/null
    } | sort -z
  )

  if [ "${#files[@]}" -eq 0 ]; then
    echo "ERROR: No Overleaf payload files found under paper/."
    exit 1
  fi

  printf "%s\0" "${files[@]}"
}

build_payload_tree() {
  local tmp_index
  tmp_index="$(mktemp)"
  export GIT_INDEX_FILE="$tmp_index"

  git read-tree --empty

  local files=()
  while IFS= read -r -d '' file; do
    files+=("$file")
  done < <(collect_payload_files)

  git add -f -- "${files[@]}"

  local root_tree paper_tree
  root_tree="$(git write-tree)"
  paper_tree="$(git ls-tree "$root_tree" paper | awk '{print $3}')"

  rm -f "$tmp_index"
  unset GIT_INDEX_FILE

  if [ -z "$paper_tree" ]; then
    echo "ERROR: Could not build paper/ payload tree."
    exit 1
  fi

  echo "$paper_tree"
}

ACTION="${1:-help}"

case "$ACTION" in
  push)
    require_overleaf_remote
    MSG="${2:-Sync from local repo}"

    echo "--- Pushing LaTeX payload to Overleaf ---"
    git fetch overleaf master

    PAPER_TREE="$(build_payload_tree)"
    OVERLEAF_HEAD="$(git rev-parse overleaf/master)"
    NEW_COMMIT="$(git commit-tree "$PAPER_TREE" -p "$OVERLEAF_HEAD" -m "$MSG")"

    git push overleaf "$NEW_COMMIT:master"
    echo "Pushed to Overleaf: $MSG"
    ;;

  pull)
    require_overleaf_remote

    echo "--- Pulling from Overleaf into paper/ ---"
    git fetch overleaf master
    mkdir -p paper

    CHANGED=0
    while IFS= read -r FILE; do
      if git show "overleaf/master:$FILE" >/dev/null 2>&1; then
        mkdir -p "paper/$(dirname "$FILE")"
        git show "overleaf/master:$FILE" > "paper/$FILE"
        CHANGED=1
      fi
    done < <(git ls-tree -r --name-only overleaf/master)

    if [ "$CHANGED" -eq 1 ]; then
      echo "Files pulled into paper/."
      echo "Review changes with: git diff paper/"
    else
      echo "No files found on Overleaf."
    fi
    ;;

  status)
    require_overleaf_remote

    echo "--- Overleaf sync status ---"
    git fetch overleaf master 2>/dev/null

    echo ""
    echo "Local Overleaf payload:"
    collect_payload_files | tr '\0' '\n'

    echo ""
    echo "Overleaf files:"
    git ls-tree --name-only overleaf/master 2>/dev/null || echo "  (could not fetch)"
    ;;

  *)
    echo "Usage:"
    echo "  bash overleaf-sync.sh push \"commit message\""
    echo "  bash overleaf-sync.sh pull"
    echo "  bash overleaf-sync.sh status"
    ;;
esac
