#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

[ -f "$ROOT_DIR/logs/nodered.pid" ] && kill "$(cat "$ROOT_DIR/logs/nodered.pid")" 2>/dev/null || true
[ -f "$ROOT_DIR/logs/influxdb.pid" ] && kill "$(cat "$ROOT_DIR/logs/influxdb.pid")" 2>/dev/null || true
"$ROOT_DIR/vendor/kafka_2.13-3.9.2/bin/kafka-server-stop.sh" 2>/dev/null || true
pkill -f "mosquitto -c $ROOT_DIR/config/mosquitto.conf" 2>/dev/null || true
rm -f "$ROOT_DIR/logs/nodered.pid" "$ROOT_DIR/logs/influxdb.pid"
echo "Semua layanan telah dihentikan."