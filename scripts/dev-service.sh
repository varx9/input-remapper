#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PYTHON_BIN="${PYTHON_BIN:-/usr/bin/python3}"
CONFIG_ROOT="${IR_DEV_CONFIG:-/tmp/input-remapper-dev-config-${SUDO_USER:-$USER}}"
LOG_ROOT="${IR_DEV_LOGS:-/tmp/input-remapper-dev-logs-${SUDO_USER:-$USER}}"
SERVICE_BIN="$REPO_ROOT/bin/input-remapper-service"
PACKAGED_SERVICE_BIN="/usr/sbin/input-remapper-service"
DATA_DIR="${INPUT_REMAPPER_DATA_DIR:-$REPO_ROOT/data}"
XDG_CONFIG_HOME="$CONFIG_ROOT"
PYTHONPATH="$REPO_ROOT"
PYTHONUNBUFFERED=1

export XDG_CONFIG_HOME
export PYTHONPATH
export PYTHONUNBUFFERED
export INPUT_REMAPPER_DATA_DIR="$DATA_DIR"

service_log="$LOG_ROOT/service.log"

stop_repo_service() {
    sudo pkill -f "$SERVICE_BIN" || true
}

stop_packaged_service() {
    sudo systemctl stop input-remapper || true
    sudo pkill -f "$PACKAGED_SERVICE_BIN" || true
}

start_repo_service() {
    mkdir -p "$XDG_CONFIG_HOME"
    mkdir -p "$LOG_ROOT"

    sudo --preserve-env=PYTHONPATH,XDG_CONFIG_HOME,INPUT_REMAPPER_DATA_DIR,USER,SUDO_USER \
        "$SERVICE_BIN" -d \
        >"$service_log" 2>&1 &
}

start() {
    echo "Switching to repo service..."
    sudo -v
    stop_packaged_service
    stop_repo_service
    start_repo_service
    status
}

stop() {
    echo "Stopping repo service..."
    sudo -v
    stop_repo_service
}

packaged() {
    echo "Switching to packaged service..."
    sudo -v
    stop_repo_service
    stop_packaged_service
    sudo systemctl reset-failed input-remapper || true
    sudo systemctl start input-remapper
    status
}

status() {
    echo "Repo root: $REPO_ROOT"
    echo "Dev config: $XDG_CONFIG_HOME"
    echo "Data dir: $INPUT_REMAPPER_DATA_DIR"
    echo "Logs: $LOG_ROOT"
    echo
    echo "Repo service:"
    pgrep -af "$SERVICE_BIN" || true
    echo
    echo "Packaged service:"
    pgrep -af "$PACKAGED_SERVICE_BIN" || true
    systemctl is-active input-remapper || true
}

logs() {
    touch "$service_log"
    tail -n 40 "$service_log"
}

usage() {
    cat <<EOF
Usage: scripts/dev-service.sh <start|stop|restart|packaged|status|logs>

Commands:
  start      Stop the packaged service and start the repo service in background
  stop       Stop the repo service only
  restart    Restart the repo service in background
  packaged   Stop the repo service and restore the packaged systemd service
  status     Show repo-service processes and packaged service status
  logs       Show recent repo service logs

Environment overrides:
  IR_DEV_CONFIG   Isolated config root. Default: $CONFIG_ROOT
  IR_DEV_LOGS     Log directory. Default: $LOG_ROOT
  INPUT_REMAPPER_DATA_DIR  Data directory. Default: $DATA_DIR
  PYTHON_BIN      Python interpreter. Default: $PYTHON_BIN
EOF
}

case "${1:-status}" in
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
    packaged)
        packaged
        ;;
    status)
        status
        ;;
    logs)
        logs
        ;;
    *)
        usage
        exit 1
        ;;
esac
