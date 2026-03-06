#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-/usr/bin/python3}"
CONFIG_ROOT="${IR_DEV_CONFIG:-/tmp/input-remapper-dev-config-${SUDO_USER:-$USER}}"
DATA_DIR="${INPUT_REMAPPER_DATA_DIR:-$REPO_ROOT/data}"

export PYTHONPATH="$REPO_ROOT"
export XDG_CONFIG_HOME="$CONFIG_ROOT"
export INPUT_REMAPPER_DATA_DIR="$DATA_DIR"

exec "$PYTHON_BIN" "$REPO_ROOT/bin/input-remapper-control" "$@"
