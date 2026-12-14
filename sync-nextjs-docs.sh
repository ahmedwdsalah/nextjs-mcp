#!/bin/sh
# Incremental sync of the Next.js docs into this MCP mirror.
# Upstream keeps docs under docs/; this mirror serves them from the repo root,
# so the tree is extracted with --strip-components=1 instead of checked out.
# Blobless shallow fetch keeps .git small. Incremental only: never deletes.
set -e
cd "$(dirname "$0")"

UPSTREAM=https://github.com/vercel/next.js.git
BRANCH=canary
MARKER=.git/docs-sync-tree

echo "fetching $UPSTREAM ($BRANCH, blobless) ..."
git fetch --depth=1 --filter=blob:none "$UPSTREAM" "$BRANCH"
NEW_COMMIT=$(git rev-parse FETCH_HEAD)
NEW_TREE=$(git rev-parse "FETCH_HEAD:docs")
OLD_TREE=$(cat "$MARKER" 2>/dev/null || true)

if [ "$NEW_TREE" = "$OLD_TREE" ]; then
  echo "docs already up to date at $NEW_COMMIT"
  exit 0
fi

echo "syncing docs to $NEW_COMMIT (${OLD_TREE:-none} -> $NEW_TREE) ..."
git archive FETCH_HEAD docs | tar -x -C . --strip-components=1
printf '%s\n' "$NEW_TREE" > "$MARKER"

echo "files: $(git ls-tree -r --name-only FETCH_HEAD -- docs | wc -l | tr -d ' ')"
echo "done. commit when you want: git add -A && git commit -m 'docs: sync next.js docs to upstream canary ($NEW_COMMIT)'"
