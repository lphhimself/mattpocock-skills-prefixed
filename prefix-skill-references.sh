#!/usr/bin/env bash
set -euo pipefail

PREFIX="mattpocock-"

replace_in_file() {
  local file="$1"
  shift

  if [[ -f "$file" ]]; then
    perl -pi -e "$*" "$file"
  fi
}

echo "Updating plugin manifest..."
replace_in_file ".claude-plugin/plugin.json" '
  s#\./skills/engineering/diagnose#./skills/engineering/mattpocock-diagnose#g;
  s#\./skills/engineering/tdd#./skills/engineering/mattpocock-tdd#g;
  s#\./skills/engineering/grill-with-docs#./skills/engineering/mattpocock-grill-with-docs#g;
  s#\./skills/productivity/grill-me#./skills/productivity/mattpocock-grill-me#g;
'

echo "Updating README and docs command references..."
find . \
  -path "./.git" -prune -o \
  -type f \( -name "*.md" -o -name "*.json" \) \
  -print0 |
while IFS= read -r -d '' file; do
  perl -pi -e '
    s#/grill-with-docs#/mattpocock-grill-with-docs#g;
    s#/grill-me#/mattpocock-grill-me#g;
    s#/diagnose#/mattpocock-diagnose#g;
    s#/tdd#/mattpocock-tdd#g;

    s#skills/engineering/grill-with-docs/#skills/engineering/mattpocock-grill-with-docs/#g;
    s#skills/productivity/grill-me/#skills/productivity/mattpocock-grill-me/#g;
    s#skills/engineering/diagnose/#skills/engineering/mattpocock-diagnose/#g;
    s#skills/engineering/tdd/#skills/engineering/mattpocock-tdd/#g;

    s#\./grill-with-docs/#./mattpocock-grill-with-docs/#g;
    s#\./grill-me/#./mattpocock-grill-me/#g;
    s#\./diagnose/#./mattpocock-diagnose/#g;
    s#\./tdd/#./mattpocock-tdd/#g;
  ' "$file"
done

echo "Checking for remaining old references..."
grep -R --exclude-dir=.git \
  "/tdd\|/grill-me\|/diagnose\|/grill-with-docs\|skills/.*/tdd\|skills/.*/grill-me\|skills/.*/diagnose\|skills/.*/grill-with-docs" \
  . || true

echo
echo "Done. Review changes with:"
echo "  git diff"
echo "  git status"
