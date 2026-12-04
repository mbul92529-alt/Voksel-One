# Rencana pengujian

## Pengujian demo frontend
1. Buka `frontend/index.html`.
2. Navigasi setiap menu.
3. Absensi: klik Simulasikan Tap RFID; pastikan event baru muncul pada log.
4. Karyawan: tambah data fiktif dan gunakan pencarian.
5. Produksi: input hasil dan cek persentase progres.
6. Gudang: ubah stok dan cek status minimum.
7. Maintenance/QC/HSE: buat catatan baru.
8. Cuti/lembur: buat pengajuan, setujui, dan tolak.
9. Laporan: unduh CSV dan buka dengan Excel.
10. Uji tampilan pada layar ponsel.

## Pengujian backend
- `GET /api/health`
- `GET /api/departments`
- `GET /api/employees`
- `POST /api/iot/attendance` dengan UID yang sudah terdaftar.
- `POST /api/iot/telemetry` dengan device ID uji dan angka suhu/kelembapan.
- Uji input kosong, format salah, kartu tidak dikenal, dan database tidak tersedia.

## Kriteria penerimaan
- UI tidak rusak pada desktop/mobile.
- Event absensi hanya tercatat untuk kartu yang terdaftar dan aktif.
- Timestamp disimpan server-side.
- Data yang salah ditolak dengan respons 4xx.
- Kegagalan database tidak membocorkan detail kredensial.
- Endpoint write hanya aktif setelah autentikasi ditambahkan.
