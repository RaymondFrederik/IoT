#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p vendor data/mosquitto data/kafka-kraft-logs data/influxdb logs nodered

BREW_PREFIX="$(brew --prefix)"
echo "==> [1/4] Memasang dependensi Homebrew (cmake, openssl@3, cjson, openjdk@17, influxdb@1)..."
brew install cmake openssl@3 cjson openjdk@17 influxdb@1

# Rekomendasi resmi Node-RED: Node.js 24 LTS
if ! command -v node >/dev/null 2>&1; then
  brew install node@24
  export PATH="$BREW_PREFIX/opt/node@24/bin:$PATH"
fi

echo "==> [2/4] Membangun Eclipse Mosquitto 2.1.2 (non-WebSocket, mitigasi CVE-2026-110486)..."
MOSQ_PREFIX="$ROOT_DIR/vendor/mosquitto-2.1.2"
if [ ! -x "$MOSQ_PREFIX/sbin/mosquitto" ]; then
  curl -fL "https://mosquitto.org/files/source/mosquitto-2.1.2.tar.gz" -o vendor/mosquitto-2.1.2.tar.gz
  tar -xzf vendor/mosquitto-2.1.2.tar.gz -C vendor/
  cmake -S vendor/mosquitto-2.1.2 -B vendor/mosquitto-2.1.2/build \
    -DCMAKE_INSTALL_PREFIX="$MOSQ_PREFIX" \
    -DOPENSSL_ROOT_DIR="$BREW_PREFIX/opt/openssl@3" \
    -DCMAKE_PREFIX_PATH="$BREW_PREFIX/opt/cjson;$BREW_PREFIX/opt/openssl@3" \
    -DWITH_WEBSOCKETS=OFF \
    -DWITH_DOCS=OFF \
    -DWITH_TESTS=OFF \
    -DWITH_BUNDLED_DEPS=ON
  cmake --build vendor/mosquitto-2.1.2/build -j"$(sysctl -n hw.ncpu)"
  cmake --install vendor/mosquitto-2.1.2/build
fi
"$MOSQ_PREFIX/sbin/mosquitto" -h | head -n 2

echo "==> [3/4] Mengunduh Apache Kafka 3.9.2 (Scala 2.13)..."
KAFKA_DIR="$ROOT_DIR/vendor/kafka_2.13-3.9.2"
if [ ! -d "$KAFKA_DIR" ]; then
  curl -fL "https://archive.apache.org/dist/kafka/3.9.2/kafka_2.13-3.9.2.tgz" -o vendor/kafka_2.13-3.9.2.tgz
  tar -xzf vendor/kafka_2.13-3.9.2.tgz -C vendor/
fi

echo "==> [4/4] Memasang Node-RED dan 3 Palette (Dashboard 2.0, InfluxDB v1, KafkaJS)..."
if ! command -v node-red >/dev/null 2>&1; then
  npm install -g --unsafe-perm node-red
fi
(cd "$ROOT_DIR/nodered" && npm install)

echo "Instalasi selesai! Lanjutkan dengan ./scripts/start-all.sh"