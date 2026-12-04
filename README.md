# VOKSEL ONE — Enterprise Advanced Prototype

**Integrated Smart Employee & Industrial Management System**  
Prototype demonstrasi untuk rancangan digitalisasi lintas departemen. Bukan produk resmi PT Voksel dan tidak terhubung ke sistem internal perusahaan.

## Isi repository
- `frontend/` — website statis untuk GitHub Pages; mode demo berjalan dengan data contoh di browser.
- `backend/` — REST API Node.js + Express + MySQL.
- `database/schema.sql` — struktur database.
- `firmware/esp32_rfid/` — proof-of-concept ESP32 + RFID MFRC522.
- `docs/` — panduan arsitektur, deployment, pengujian, privasi, dan batasan.

## Jalankan website lokal
Buka `frontend/index.html` langsung, atau jalankan static server dari folder `frontend`:
```bash
python -m http.server 5500
```
Buka `http://localhost:5500`.

Fitur demo: navigasi dashboard, data karyawan fiktif, simulasi tap RFID, input produksi, update stok, tiket maintenance, catatan QC, laporan HSE, persetujuan cuti/lembur, ekspor CSV.

## Backend
1. Siapkan MySQL dan jalankan `database/schema.sql`.
2. Masuk ke `backend/`, jalankan `npm install`.
3. Salin `.env.example` menjadi `.env`, isi kredensial database dan `CORS_ORIGIN`.
4. Jalankan `npm start`.
5. Cek `GET /api/health`.

**Penting:** backend ini adalah fondasi API tahap awal. Sebelum deployment publik wajib menambahkan autentikasi (mis. OIDC/JWT), role-based access control, device authentication, rate limiting, validasi skema, TLS, backup, audit trail lengkap, dan secret management. Jangan expose endpoint write ke internet tanpa autentikasi.

## GitHub Pages
Publikasikan folder `frontend` sebagai root website atau gunakan GitHub Actions workflow yang disediakan di `docs/github-pages.yml`. Backend tidak berjalan di GitHub Pages; deploy `backend` ke layanan Node hosting dan MySQL terkelola secara terpisah. Masukkan URL API ke menu Pengaturan frontend setelah API tersedia. CORS backend harus mengizinkan domain Pages.

## IoT
Firmware berada di `firmware/esp32_rfid/`. Sesuaikan Wi-Fi, URL API, dan device ID untuk jaringan uji yang diotorisasi. Firmware memakai library MFRC522 dan ArduinoJson. Endpoint API saat ini belum menerapkan autentikasi perangkat; jangan gunakan pada jaringan/lingkungan produksi sampai autentikasi dan TLS diverifikasi.

## Data & privasi
Gunakan data fiktif di demo. Untuk uji coba nyata, lakukan persetujuan tertulis perusahaan, batasi pengumpulan data, tentukan retensi, hak akses, dan prosedur koreksi data. Jangan simpan password, nomor identitas sensitif, atau data biometrik mentah di kartu RFID. RFID UID bukan bukti identitas yang kuat dan kartu dapat disalin; gunakan mekanisme verifikasi yang disetujui perusahaan.
