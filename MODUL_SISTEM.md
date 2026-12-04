# Spesifikasi modul

| Modul | Aktor | Fungsi inti | Status prototype |
|---|---|---|---|
| HRD | HRD, admin | Master karyawan, departemen, status kerja | UI demo + schema |
| Absensi | Staff, HRD | Tap RFID, event masuk/keluar, rekap | Simulasi UI + API write |
| Shift | HRD, supervisor | Jadwal kerja dan kalender shift | Schema awal |
| Cuti | Staff, atasan, HRD | Pengajuan dan approval | UI demo + schema |
| Lembur | Staff, supervisor, HRD | Pengajuan, approval, rekap | UI demo + schema |
| Produksi | Operator, supervisor | Target, aktual, progres | UI demo + schema |
| Gudang | Warehouse | Stok, minimum, mutasi material | UI demo + schema |
| Maintenance | Teknisi, supervisor | Tiket, jadwal, riwayat | UI demo + schema |
| QC | Inspector, QC lead | Inspeksi lot dan hasil | UI demo + schema |
| HSE | Karyawan, HSE | Laporan kondisi/risiko dan tindak lanjut | UI demo + schema |
| Purchasing | Purchasing, approver | Permintaan pembelian dan status PO | Rencana fase berikut |
| Manajemen | Manajemen | KPI dan laporan lintas departemen | Dashboard demo |

## Peran & otorisasi yang disarankan
- Super Admin: konfigurasi platform.
- HRD: data kepegawaian dan kehadiran.
- Supervisor: data tim dan persetujuan sesuai kewenangan.
- Staff: data diri dan pengajuan sendiri.
- Produksi/Gudang/Maintenance/QC/HSE/Purchasing: hanya modul dan area kerja yang relevan.
- Manajemen: laporan agregat sesuai kebijakan perusahaan.

Semua akses harus ditegakkan di backend, bukan hanya menyembunyikan menu pada frontend.
