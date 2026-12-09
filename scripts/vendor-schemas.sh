#!/usr/bin/env bash
# Re-vendors the JSON Schemas from lid-profiles (private) and prints the commit to name in
# schemas/README.md.
#
#   LID_PROFILES_DIR  a local checkout of heylid/lid-profiles (default ../lid-profiles)
#   LID_PROFILES_REF  the ref to copy (default epic-109-mcp-oauth; switch to main once
#                     lid-profiles has merged epic 109)
set -euo pipefail
cd "$(dirname "$0")/.."
dir=${LID_PROFILES_DIR:-../lid-profiles}
ref=${LID_PROFILES_REF:-epic-109-mcp-oauth}
for f in extension.json integration.json; do
  git -C "$dir" show "$ref:schemas/$f" > "schemas/$f"
done
echo "Copied from: heylid/lid-profiles at $(git -C "$dir" rev-parse "$ref") ($ref)"
