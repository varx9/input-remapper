#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-/usr/bin/python3}"
CONFIG_ROOT="${IR_DEV_CONFIG:-/tmp/input-remapper-dev-config-${SUDO_USER:-$USER}}"
LOG_ROOT="${IR_DEV_LOGS:-/tmp/input-remapper-dev-logs-${SUDO_USER:-$USER}}"
GTK_BIN="$REPO_ROOT/bin/input-remapper-gtk"
SERVICE_BIN="$REPO_ROOT/bin/input-remapper-service"
READER_BIN="$REPO_ROOT/bin/input-remapper-reader-service"
DATA_DIR="${INPUT_REMAPPER_DATA_DIR:-$REPO_ROOT/data}"
XDG_CONFIG_HOME="$CONFIG_ROOT"
PYTHONPATH="$REPO_ROOT"
PYTHONUNBUFFERED=1

export XDG_CONFIG_HOME
export PYTHONPATH
export PYTHONUNBUFFERED
export INPUT_REMAPPER_DATA_DIR="$DATA_DIR"
export DISPLAY="${DISPLAY:-}"
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-}"
export XAUTHORITY="${XAUTHORITY:-}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-}"

reader_log="$LOG_ROOT/reader-service.log"
service_log="$LOG_ROOT/service.log"
gtk_log="$LOG_ROOT/gtk.log"

start() {
    mkdir -p "$XDG_CONFIG_HOME"
    mkdir -p "$LOG_ROOT"

    echo "Stopping packaged service and any existing input-remapper processes..."
    sudo -v
    sudo systemctl stop input-remapper || true
    pkill -f input-remapper-gtk || true
    pkill -f "$GTK_BIN" || true
    sudo pkill -f "$SERVICE_BIN" || true
    sudo pkill -f "$READER_BIN" || true

    echo "Starting repo version with isolated config at $XDG_CONFIG_HOME"
    echo "Data dir: $INPUT_REMAPPER_DATA_DIR"
    echo "Logs: $LOG_ROOT"
    sudo --preserve-env=PYTHONPATH,XDG_CONFIG_HOME,INPUT_REMAPPER_DATA_DIR,USER,SUDO_USER \
        "$READER_BIN" -d \
        >"$reader_log" 2>&1 &
    sudo --preserve-env=PYTHONPATH,XDG_CONFIG_HOME,INPUT_REMAPPER_DATA_DIR,USER,SUDO_USER \
        "$SERVICE_BIN" -d \
        >"$service_log" 2>&1 &
    "$GTK_BIN" -d \
        >"$gtk_log" 2>&1 || {
        status
        echo
        echo "GTK exited. Check $gtk_log"
        exit 1
    }
}

stop() {
    echo "Stopping dev processes..."
    pkill -f input-remapper-gtk || true
    pkill -f "$GTK_BIN" || true
    sudo pkill -f "$SERVICE_BIN" || true
    sudo pkill -f "$READER_BIN" || true

    echo "Restarting packaged service..."
    sudo systemctl start input-remapper
}

status() {
    echo "Repo root: $REPO_ROOT"
    echo "Python: $PYTHON_BIN"
    echo "Dev config: $XDG_CONFIG_HOME"
    echo "Data dir: $INPUT_REMAPPER_DATA_DIR"
    echo "Logs: $LOG_ROOT"
    echo
    pgrep -af "$GTK_BIN|$SERVICE_BIN|$READER_BIN" || true
}

usage() {
    cat <<EOF
Usage: scripts/dev-run.sh <start|stop|restart|status>

Environment overrides:
  IR_DEV_CONFIG   Isolated config root. Default: $CONFIG_ROOT
  IR_DEV_LOGS     Log directory. Default: $LOG_ROOT
  INPUT_REMAPPER_DATA_DIR  Data directory. Default: $DATA_DIR
  PYTHON_BIN      Python interpreter. Default: $PYTHON_BIN
EOF
}

case "${1:-start}" in
    start)
        start
        ;;
    stop)
        stop
        ;;
    restart)
        stop
        start
        ;;
    status)
        status
        ;;
    *)
        usage
        exit 1
        ;;
esac
