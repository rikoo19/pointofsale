# Deploy Backend (Node/Express + Neon) to Vercel

## Prasyarat
- Akun Vercel (login via vercel CLI)
- Akun Neon (DATABASE_URL sudah siap)

## Struktur
- backend/app.js -> Express app (exported)
- api/index.js -> Vercel Serverless entry
- vercel.json -> Build & routes

## Langkah Deploy
1. Install vercel CLI (jika belum):
   npm i -g vercel

2. Login:
   vercel login

3. Inisialisasi proyek (dari root repo):
   vercel init  # atau langsung vercel

4. Set environment variables (Project Settings di dashboard Vercel atau CLI):
   - DATABASE_URL=postgresql://<user>:<pass>@<host>/<db>?sslmode=require
   - JWT_SECRET=<random-secret>

   Alternatif via CLI:
   vercel env add DATABASE_URL
   vercel env add JWT_SECRET

5. Deploy:
   vercel --prod

6. Uji endpoint:
   curl https://<your-app>.vercel.app/health

## Flutter Web konfigurasi
Jalankan aplikasi Flutter Web dengan base URL API Vercel:

flutter run -d chrome --dart-define=API_BASE_URL=https://<your-app>.vercel.app

Atau saat build web:

flutter build web --dart-define=API_BASE_URL=https://<your-app>.vercel.app

## Catatan
- Pastikan Neon IP Allow list memperbolehkan koneksi dari Vercel (umumnya SSL ok tanpa IP allowlist).
- Tidak perlu `app.listen()` di serverless. Gunakan export `app`.
- Jika ingin memisahkan frontend hosting juga di Vercel, upload folder build `build/web` sebagai project terpisah dan set env yang sama pada build time.
