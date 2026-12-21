#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p data/mosquitto data/kafka-kraft-logs data/influxdb/meta data/influxdb/data data/influxdb/wal logs

BREW_PREFIX="$(brew --prefix)"
export JAVA_HOME="$BREW_PREFIX/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$BREW_PREFIX/opt/influxdb@1/bin:$PATH"

MOSQ_BIN="$ROOT_DIR/vendor/mosquitto-2.1.2/sbin/mosquitto"
KAFKA_DIR="$ROOT_DIR/vendor/kafka_2.13-3.9.2"

echo "==> [1/4] Validasi & menjalankan Eclipse Mosquitto 2.1.2..."
"$MOSQ_BIN" --test-config -c "$ROOT_DIR/config/mosquitto.conf"
"$MOSQ_BIN" -c "$ROOT_DIR/config/mosquitto.conf" -d
sleep 1

echo "==> [2/4] Format (jika baru) & menjalankan Apache Kafka 3.9.2 (KRaft)..."
if [ ! -f "$ROOT_DIR/data/kafka-kraft-logs/meta.properties" ]; then
  CLUSTER_ID="$("$KAFKA_DIR/bin/kafka-storage.sh" random-uuid)"
  "$KAFKA_DIR/bin/kafka-storage.sh" format -t "$CLUSTER_ID" -c "$ROOT_DIR/config/kafka-kraft.properties" --ignore-formatted
fi
"$KAFKA_DIR/bin/kafka-server-start.sh" -daemon "$ROOT_DIR/config/kafka-kraft.properties"

for i in $(seq 1 25); do
  if "$KAFKA_DIR/bin/kafka-broker-api-versions.sh" --bootstrap-server 127.0.0.1:9092 >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

"$KAFKA_DIR/bin/kafka-topics.sh" --bootstrap-server 127.0.0.1:9092 \
  --create --if-not-exists --topic sensor-raw --partitions 3 --replication-factor 1

echo "==> [3/4] Menjalankan InfluxDB v1 & inisialisasi RP + Continuous Query..."
nohup influxd -config "$ROOT_DIR/config/influxdb.conf" > "$ROOT_DIR/logs/influxdb.log" 2>&1 &
echo $! > "$ROOT_DIR/logs/influxdb.pid"
for i in $(seq 1 20); do
  if curl -sf http://127.0.0.1:8086/ping >/dev/null; then break; fi
  sleep 1
done
influx -host 127.0.0.1 -port 8086 < "$ROOT_DIR/config/influxdb-init.iql" >/dev/null 2>&1 || true

echo "==> [4/4] Menjalankan Node-RED (6 Flow PKS + Dashboard 2.0)..."
nohup node-red --userDir "$ROOT_DIR/nodered" "$ROOT_DIR/nodered/flows.json" > "$ROOT_DIR/logs/nodered.log" 2>&1 &
echo $! > "$ROOT_DIR/logs/nodered.pid"
sleep 3

echo "Semua layanan aktif:"
echo "  - Mosquitto 2.1.2 : 127.0.0.1:1883"
echo "  - Kafka 3.9.2     : 127.0.0.1:9092 (KRaft, topic: sensor-raw)"
echo "  - InfluxDB v1     : http://127.0.0.1:8086 (DB: pks_iot)"
echo "  - Node-RED Editor : http://localhost:1880"
echo "  - SCADA Dashboard : http://localhost:1880/dashboard"