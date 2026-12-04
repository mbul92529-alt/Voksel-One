# Deployment VOKSEL ONE

## A. GitHub Pages (frontend)
1. Buka repository `mbul92529-alt/Voksel-One`.
2. Masuk ke Settings → Pages.
3. Pada Build and deployment, pilih Deploy from a branch.
4. Pilih branch `main` dan folder `/ (root)`, lalu Save.
5. Tunggu workflow Pages selesai. URL project: `https://mbul92529-alt.github.io/Voksel-One/`.

## B. Supabase (database + auth + backend)
1. Buat project baru di https://supabase.com.
2. Buka SQL Editor, jalankan seluruh isi `supabase/schema.sql`.
3. Buka Project Settings → API, salin Project URL dan anon/public key.
4. Isi `assets/js/config.js`:
   - SUPABASE_URL = Project URL
   - SUPABASE_ANON_KEY = anon/public key
   - API_BASE_URL = URL function API jika Edge Function digunakan
5. Jangan salin service_role key ke frontend.
6. Authentication → URL Configuration: tambahkan URL GitHub Pages ke Site URL dan Redirect URLs.
7. Daftarkan akun admin melalui Auth, lalu jalankan SQL promosi role admin yang ada di akhir schema.sql dengan email admin yang benar.

## C. Deploy Edge Function
Instal Supabase CLI dan login:
```bash
supabase login
supabase link --project-ref PROJECT_REF
supabase functions deploy api --no-verify-jwt
``
Fungsi menerima POST /leads. Endpoint ini memakai anon context dan RLS insert publik pada tabel leads. Tambahkan rate limiting / CAPTCHA sebelum membuka form ke trafik publik.

Setelah deploy, isi API_BASE_URL dengan URL function:
`https://PROJECT_REF.supabase.co/functions/v1/api`

## D. Verifikasi
- Buka URL GitHub Pages dan uji tampilan desktop/mobile.
- Uji pencarian dan filter katalog.
- Kirim formulir permintaan dan pastikan baris baru muncul di tabel leads.
- Cek policy RLS menggunakan akun customer dan staff.
- Pastikan akun customer tidak dapat membaca data customer lain.
- Pastikan service role key tidak ada pada repository.

## E. Simulasi tanpa hardware
Website ini merupakan simulasi software. Katalog demo, pencarian, alur layanan, dan formulir dapat didemonstrasikan melalui browser tanpa perangkat fisik. Data demo bukan data stok atau harga riil.

## F. Sebelum produksi
- Ganti data contoh dengan identitas, alamat, kontak, legalitas, layanan, portofolio, SKU, harga, dan stok resmi.
- Tambahkan CAPTCHA/rate limit pada lead form.
- Implementasikan checkout/payment gateway hanya setelah akun merchant dan kebijakan refund siap.
- Implementasikan upload dokumen dengan storage private dan signed URL.
- Audit RLS, logging, backup, monitoring, serta prosedur pemulihan.
- Minta peninjauan keamanan sebelum menyimpan data pelanggan atau transaksi riil.
