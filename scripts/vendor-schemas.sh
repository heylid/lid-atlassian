#!/usr/bin/env bash
# Re-vendors the JSON Schemas from heylid/lid-profiles (private) at a ref and prints the commit
# to name in schemas/README.md:
#   LID_PROFILES_REF=main scripts/vendor-schemas.sh
# Needs the gh CLI signed in with read access to heylid/lid-profiles. Each file is written to
# a temporary file and moved into place, so a failure leaves the old copy whole.
# While lid-profiles' epic 109 is unmerged, `integration.json` lacks `credential` on `mcp`:
# re-add the one line described in schemas/README.md after running this.
set -euo pipefail
cd "$(dirname "$0")/.."
ref=${LID_PROFILES_REF:-main}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for f in extension.json integration.json; do
  gh api -H "Accept: application/vnd.github.raw" "repos/heylid/lid-profiles/contents/schemas/$f?ref=$ref" > "$tmp/$f"
  mv "$tmp/$f" "schemas/$f"
done
gh api "repos/heylid/lid-profiles/commits/$ref" -q .sha
