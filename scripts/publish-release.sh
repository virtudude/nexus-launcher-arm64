#!/usr/bin/env bash
# Publishes dist/ as a release and removes the oldest ones.
set -euo pipefail

url="https://github.com/$GITHUB_REPOSITORY/tree/$GITHUB_SHA/$PATCHES"
notes=$(cat <<EOF
Linux aarch64 build of [$UPSTREAM $TAG](https://github.com/$UPSTREAM/releases/tag/$TAG), commit $SHA, with the patches below.

Source: the upstream tag above plus [$PATCHES]($url). The "Source code" archives below are this build recipe.

Unsupported build. Do not report issues to Nexus.

Patches applied:
$(cd "$PATCHES" && printf -- '- %s\n' *.patch)

Patch set: $PATCHSET
EOF
)

gh release delete -R "$GITHUB_REPOSITORY" "$TAG" --cleanup-tag -y 2> /dev/null || true
gh release create -R "$GITHUB_REPOSITORY" "$TAG" dist/* --target "$GITHUB_SHA" --latest="$LATEST" \
  --title "$TITLE ${TAG##*-v} (aarch64)" --notes "$notes"

gh release list -R "$GITHUB_REPOSITORY" --limit 200 --json tagName,publishedAt \
  -q "[.[] | select(.tagName | test(\"$TAG_PATTERN\"))] | sort_by(.publishedAt) | reverse | .[$KEEP_RELEASES:][].tagName" \
  | while read -r old; do gh release delete -R "$GITHUB_REPOSITORY" "$old" --cleanup-tag -y; done
