#!/usr/bin/env bash
# Shell lint of this repository's own scripts (the manifests run no scripts).
set -euo pipefail
cd "$(dirname "$0")/.."
shellcheck scripts/*.sh
