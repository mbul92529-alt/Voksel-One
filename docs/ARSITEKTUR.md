# Arsitektur VOKSEL ONE

## Komponen
1. Frontend statis (GitHub Pages): UI lintas departemen, responsif, mode demo.
2. Backend Node.js/Express: REST API untuk data master, absensi, dan telemetry.
3. MySQL: data departemen, karyawan, RFID, absensi, produksi, inventaris, maintenance, QC, HSE, telemetry, audit.
4. Edge IoT: ESP32 + MFRC522 untuk demonstrasi event tap kartu.
5. Integrasi: HTTPS REST untuk proof-of-concept; MQTT dapat ditambahkan sebagai message broker pada fase berikutnya.

## Diagram
```mermaid
flowchart LR
  RFID[RFID Reader] --> ESP[ESP32]
  ESP -->|HTTPS JSON| API[Node.js API]
  API --> DB[(MySQL)]
  WEB[GitHub Pages Frontend] -->|HTTPS REST| API
  API --> HR[HRD]
  API --> OPS[Produksi / Gudang / Maintenance]
  API --> QH[QC / HSE]
  API --> MGT[Manajemen]
```

## Batasan rancangan
- Data dashboard saat ini contoh dan state demo di memori browser, tidak tersinkron lintas perangkat.
- API baru menyediakan health, department, employee read, attendance write, telemetry write/read.
- Modul lain masih berupa alur UI prototipe dan perlu endpoint, validasi, autentikasi, dan workflow persetujuan.
- Jangan menghubungkan ke PLC, mesin, sistem keselamatan, atau jaringan OT perusahaan tanpa kajian keamanan dan persetujuan tim terkait.
