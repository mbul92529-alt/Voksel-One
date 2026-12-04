# Panduan deployment

## A. Frontend ke GitHub Pages
1. Buat repository GitHub baru, misalnya `voksel-one-demo`.
2. Upload isi folder `frontend/` ke root repository (index.html harus di root).
3. Repository → Settings → Pages.
4. Pilih Deploy from a branch, branch `main`, folder `/root`, lalu Save.
5. Tunggu URL Pages muncul.
6. Uji halaman melalui browser desktop dan mobile.

Alternatif: upload seluruh repository dan gunakan workflow `github-pages.yml` dari file terpisah ini dengan menyesuaikan path artifact.

## B. Backend online
1. Pilih layanan hosting Node.js dan MySQL managed yang disetujui perusahaan.
2. Buat database dari `database/schema.sql`.
3. Deploy folder `backend/`, set start command `npm start`.
4. Isi environment variables dari `.env.example` melalui dashboard hosting, bukan di source code.
5. Atur `CORS_ORIGIN` ke domain GitHub Pages.
6. Aktifkan HTTPS, log, backup, health check, dan pembatasan akses.
7. Uji `GET /api/health`.

## C. Catatan keamanan wajib
API contoh belum memiliki login, role permissions, device key verification, CSRF strategy, atau rate limiting. Jangan menganggapnya siap produksi. Sebelum dibuka ke internet, implementasikan:
- OIDC/JWT dengan masa berlaku dan refresh token aman.
- Role-based authorization pada setiap endpoint.
- Device credentials unik yang dapat dicabut dan diputar.
- Rate limiting, request validation, TLS, dan allowlist jaringan bila sesuai.
- Audit log append-only, backup terenkripsi, pemantauan, serta prosedur incident response.
- Uji penetrasi dan review keamanan oleh pihak kompeten.
