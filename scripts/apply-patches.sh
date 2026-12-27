#!/usr/bin/env bash
# Usage: apply-patches.sh SOURCE PATCHES
# Commits the patches, since both builds refuse a dirty tree. Fixed committer
# details give the same commit on every run.
set -euo pipefail
patches=$(realpath "$2")
export GIT_COMMITTER_NAME=virtudude GIT_COMMITTER_EMAIL=virtudude@protonmail.com
git -C "$1" am --3way --committer-date-is-author-date "$patches"/*.patch
