#!/usr/bin/env bash
# Picks the upstream release to build and decides whether it needs building.
set -euo pipefail

tag=$(gh api "repos/$UPSTREAM/releases?per_page=100" \
  -q "[.[] | select((.draft or .prerelease | not) and (.tag_name | test(\"$TAG_PATTERN\")))]
      | sort_by(.tag_name | [scan(\"[0-9]+\") | tonumber]) | last | .tag_name // empty")
if ! [[ "$tag" =~ $TAG_PATTERN ]]; then
  echo "::error::Unexpected tag '$tag'"
  exit 1
fi
sha=$(gh api "repos/$UPSTREAM/commits/$tag" -q .sha)
patchset=$(cat "$PATCHES"/*.patch | sha256sum | cut -c1-12)

# Rebuilt when either upstream or the patches change.
build=true
if [ "$FORCE" != true ]; then
  # An interrupted upload leaves a draft behind, which doesn't count.
  body=$(gh api "repos/$GITHUB_REPOSITORY/releases?per_page=100" \
    -q ".[] | select(.tag_name == \"$tag\" and (.draft | not)) | .body")
  if [[ "$body" == *"commit $sha"*"Patch set: $patchset"* ]]; then build=false; fi
fi

echo "$tag ($sha), patch set $patchset: build=$build"
{
  echo "tag=$tag"
  echo "sha=$sha"
  echo "patchset=$patchset"
  echo "build=$build"
} >> "$GITHUB_OUTPUT"
