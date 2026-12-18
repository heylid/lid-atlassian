#!/usr/bin/env bash
# Tests the validator: the manifests pass, and each broken copy is refused.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

python3 -I scripts/validate.py > /dev/null || fail "the manifests are refused"

# broken NAME EDIT: copy the repo's manifests, apply a sed edit to the integration, expect refusal.
broken() {
  rm -rf "$tmp/r"; mkdir -p "$tmp/r/integrations"
  cp lid-extension.yaml setup.md "$tmp/r/"
  sed -e "$2" integrations/atlassian.yaml > "$tmp/r/integrations/atlassian.yaml"
  if python3 -I scripts/validate.py "$tmp/r" 2> /dev/null; then fail "$1 was accepted"; fi
}
broken "an unknown slot"        's/^    credential: atlassian/    credential: nope/'
broken "a bad host in rules"    '0,/hosts: \[mcp.atlassian.com\]/s//hosts: [example.com]/'
broken "an Authorization header" 's/^    credential: atlassian/    credential: atlassian\n    headers: {Authorization: "Bearer x"}/'
broken "an unknown key"         's/^    credential: atlassian/    credential: atlassian\n    bogus: 1/'

# The pinned facts: the endpoint, the slot's types and the Bearer placement.
grep -q 'url: "https://mcp.atlassian.com/v2/mcp"' integrations/atlassian.yaml || fail "url"
grep -q 'type: mcp-oauth' integrations/atlassian.yaml || fail "mcp-oauth"
grep -q 'format: "Bearer {secret}"' integrations/atlassian.yaml || fail "placement"
echo "tests passed"

scripts/test-setup-guide.sh
