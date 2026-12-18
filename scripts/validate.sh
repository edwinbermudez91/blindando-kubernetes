#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for script in scripts/*.sh 05-network-policies/check-access.sh; do bash -n "$script"; done
sh -n scripts/configure-openbao.sh
python3 -m unittest discover -s tests -v
