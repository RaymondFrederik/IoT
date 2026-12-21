# Sistem Monitoring & Kontrol Virtual Pabrik Kelapa Sawit (PKS)

Prototipe IoT end-to-end berbasis macOS dengan arsitektur **6 Flow All-in-Node-RED**
(Simulator Sensor, MQTT -> Kafka, Kafka -> InfluxDB, Alert & Kontrol Otomatis,
Aktuator Virtual, serta Dashboard & Kontrol Manual).

## Tumpukan Teknologi (macOS)
- **MQTT Broker**: Eclipse Mosquitto **2.1.2** (TCP `127.0.0.1:1883`, build lokal non-WebSocket)
- **Event Streaming**: Apache Kafka **3.9.2** mode KRaft (`127.0.0.1:9092`, topik `sensor-raw`, 3 partisi)
- **Time-Series DB**: InfluxDB **v1** (`influxdb@1`, database `pks_iot`, RP 7h/90h/30h + CQ 1-menit)
- **Orkestrasi & HMI**: Node-RED + FlowFuse Dashboard 2.0 (`@flowfuse/node-red-dashboard`), `node-red-contrib-influxdb`, `node-red-contrib-kafkajs-no-crash`

## Prasyarat macOS
- Homebrew terpasang (`brew --version`) dan Xcode Command Line Tools (`xcode-select --install`).

## Langkah Menjalankan dari Nol (5 Perintah)

1. **Clone repositori dan masuk ke direktori proyek:**
   ```bash
   git clone https://github.com/<username>/pks-iot-simple.git && cd pks-iot-simple
   ```

2. **Pasang seluruh dependensi (Mosquitto 2.1.2, Kafka 3.9.2, InfluxDB v1, Node-RED, dan 3 palette):**
   ```bash
   chmod +x scripts/*.sh && ./scripts/setup-mac.sh
   ```

3. **Jalankan Mosquitto 2.1.2, Kafka 3.9.2 KRaft (+ topik `sensor-raw`), InfluxDB v1 (+ RP/CQ), dan Node-RED:**
   ```bash
   ./scripts/start-all.sh
   ```

4. **Buka Node-RED Editor untuk memantau 6 Flow serta tombol uji F2 (Stop/Start Consumer):**
   ```bash
   open http://localhost:1880
   ```

5. **Buka SCADA Dashboard untuk monitoring real-time, alert F5, dan kontrol aktuator F6:**
   ```bash
   open http://localhost:1880/dashboard
   ```

## Menghentikan Seluruh Layanan
```bash
./scripts/stop-all.sh
```