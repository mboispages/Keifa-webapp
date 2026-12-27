# Keifa Indonesia

Platform pembelajaran bahasa Jepang untuk LPK Keifa Indonesia. Starter project web responsif menggunakan React, TypeScript, Vite, Supabase-ready.

## Fitur pada versi starter

- Dashboard siswa dan navigasi admin (switch role demo dari profil kanan atas).
- Materi pembelajaran dengan pencarian dan tambah/hapus materi demo.
- Ujian: randomisasi urutan soal, pilihan jawaban, skor, koreksi dan pembahasan.
- Flashcard interaktif dan text-to-speech browser.
- Absensi yang meminta izin GPS browser (belum validasi radius/server).
- UI AI Kaiwa demo dan struktur untuk integrasi AI.
- Halaman manajemen siswa dengan data contoh.
- Login email/password dan Google OAuth melalui Supabase jika dikonfigurasi.
- SQL awal untuk database Supabase.

> **Penting:** versi ini adalah starter/demo yang dapat dibuild dan di-host. Data dashboard contoh dan perubahan konten yang belum dihubungkan ke Supabase hanya tersimpan di memori browser dan tidak menjadi database bersama. Jangan gunakan untuk ujian resmi atau absensi resmi sebelum backend, RLS, validasi server, dan pengamanan selesai.

## 1. Jalankan lokal

Butuh Node.js 20+ dan npm.

```bash
npm install
cp .env.example .env
npm run dev
```

Buka URL yang ditampilkan Vite (biasanya http://localhost:5173).

Build production:

```bash
npm run build
npm run preview
```

## 2. Setup Supabase

1. Buat project di https://supabase.com.
2. Buka SQL Editor dan jalankan `supabase/schema.sql`.
3. Buka Project Settings > API, salin Project URL dan anon/publishable key.
4. Isi `.env`:

```env
VITE_SUPABASE_URL=https://PROJECT_ID.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_OR_PUBLISHABLE_KEY
```

5. Aktifkan Email provider di Authentication > Providers.
6. Untuk Google: buat OAuth Client di Google Cloud Console, masukkan Client ID/Secret di Supabase Authentication > Providers > Google, lalu tambahkan URL callback Supabase ke konfigurasi OAuth Google.
7. Tambahkan URL lokal dan URL production di Authentication > URL Configuration.

**Jangan pernah memasukkan Supabase `service_role` key atau API secret AI ke variabel `VITE_*` atau frontend.** Variabel `VITE_*` dapat dibaca publik.

Skema SQL adalah fondasi, bukan konfigurasi keamanan final. Baca komentar SECURITY TODO di bagian akhir file SQL. Role admin tidak boleh ditentukan dari input pendaftaran publik. Buat akun awal dan tetapkan role melalui prosedur admin tepercaya.

## 3. Upload ke GitHub

Buat repository baru, lalu dari folder proyek:

```bash
git init
git add .
git commit -m "Initial Keifa Indonesia learning platform"
git branch -M main
git remote add origin https://github.com/USERNAME/keifa-indonesia.git
git push -u origin main
```

## 4. Deploy ke Vercel

1. Buka https://vercel.com dan login dengan GitHub.
2. Pilih Add New > Project, import repository `keifa-indonesia`.
3. Framework preset: Vite.
4. Build command: `npm run build`.
5. Output directory: `dist`.
6. Tambahkan `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY` pada Environment Variables jika Supabase sudah disiapkan.
7. Deploy. Setiap push ke branch utama akan memicu deployment baru.

## 5. Fitur yang masih membutuhkan backend/pekerjaan lanjutan

- **Persistensi semua data:** hubungkan halaman CRUD, materi, ujian, nilai, absensi, dan flashcard ke Supabase.
- **Exam yang aman:** buat Edge Function/server API untuk mengambil snapshot soal acak tanpa mengirim kunci jawaban, menyimpan jawaban, mengelola timer di server, dan melakukan grading server-side. Jangan pernah mengirim `correct_index` ke browser selama ujian.
- **GPS attendance:** validasi jarak dari koordinat LPK di server, radius, waktu, dan audit. Lokasi dari browser dapat dipalsukan.
- **AI generator & AI Kaiwa:** buat server endpoint/Edge Function, simpan API key di server, validasi output AI, dan wajibkan approval admin sebelum soal dipublikasikan.
- **Voice:** integrasikan speech-to-text dan real-time voice provider di server.
- **Exam lockdown:** browser web tidak dapat menjamin blokir screenshot atau mencegah keluar aplikasi. Untuk Android perlu aplikasi native/kiosk/Lock Task Mode yang dikelola dengan tepat.
- **Mobile:** gunakan backend dan schema yang sama untuk aplikasi Flutter Android/iOS.
- **RLS:** review semua policy, tambah scope per kelas, storage policies, dan test dengan akun tiap role sebelum production.

## 6. Struktur

```text
keifa-indonesia/
├── public/
├── src/
│   ├── App.tsx
│   ├── main.tsx
│   ├── style.css
│   └── supabase.ts
├── supabase/
│   └── schema.sql
├── .env.example
├── index.html
├── package.json
└── README.md
```

## License

Private project — Keifa Indonesia.
