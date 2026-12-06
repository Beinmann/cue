#!/usr/bin/env bash
# Pull the newest vocabulary and install it for Claude.
#
#   ./update.sh     -> git pull --ff-only, then ./install.sh claude
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
git pull --ff-only
./install.sh claude
