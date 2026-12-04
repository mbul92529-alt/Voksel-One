# VOKSEL ONE — Enterprise Advanced

Platform jasa konstruksi, penjualan material, pengadaan, dan pengelolaan proyek.

## Modul
- Company profile dan layanan konstruksi
- Katalog penjualan material dengan pencarian dan filter
- Form permintaan konsultasi / quotation
- Database PostgreSQL dengan Supabase
- Kerangka backend API (Supabase Edge Function)
- Skema proyek, progres, procurement, inventori, order, invoice, notifikasi, dan audit log
- Simulasi katalog dan alur proyek yang dapat dipresentasikan tanpa hardware

## Struktur
```
.
├── index.html
├── assets/
│   ├── css/style.css
│   └── js/{config.js,app.js}
├── supabase/
│   ├── schema.sql
│   └── functions/api/index.ts
└── docs/DEPLOYMENT.md
```

## Menjalankan lokal
Buka `index.html` melalui Live Server atau jalankan `python -m http.server 8000`, lalu akses http://localhost:8000.

## Deployment
Frontend di-host melalui GitHub Pages. Backend dan database menggunakan Supabase. Ikuti [panduan deployment](docs/DEPLOYMENT.md).

## Catatan
Katalog dan harga awal merupakan data demo, bukan penawaran komersial. Ganti identitas perusahaan, kontak, portofolio, harga, stok, dan kebijakan bisnis dengan data resmi sebelum menerima transaksi nyata. Website statis GitHub Pages tidak menyimpan transaksi tanpa backend online yang dikonfigurasi.

## Keamanan
- Jangan pernah memasukkan Supabase service-role key ke file frontend.
- Gunakan anon key dengan Row Level Security aktif.
- Batasi hak admin melalui role database.
- Aktifkan verifikasi email, backup, monitoring, rate limiting, dan audit keamanan sebelum produksi.
