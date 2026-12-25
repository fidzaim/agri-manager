# Agri Manager — starter PWA

## Menjalankan
Buka `index.html` di browser untuk uji awal. Agar dapat dipasang sebagai PWA dan service worker aktif, host folder ini melalui HTTPS (misalnya GitHub Pages atau layanan hosting statis).

## Fitur prototipe
- Siklus budidaya dan hitung HST
- Inventaris saprotan
- Kalender kegiatan dan catatan dosis
- Kalkulator dosis dasar
- Catatan biaya/pemasukan
- Catatan hasil panen
- Ekspor/impor backup JSON

## Catatan penting
Versi ini adalah prototipe awal dan menyimpan data di penyimpanan browser perangkat. Sinkronisasi cloud lintas iPhone dan komputer belum diaktifkan. Untuk itu perlu membuat proyek backend (misalnya Supabase), mengatur autentikasi privat, tabel database, aturan akses (RLS), dan penyimpanan foto. Jangan masukkan data penting sebelum backup diuji.

Kalkulator hanya melakukan aritmetika berdasarkan angka yang dimasukkan; bukan rekomendasi dosis. Ikuti label resmi produk, APD, REI, PHI, dan ketentuan setempat.


## Setup database cloud pribadi
Gunakan `supabase_schema.sql` di Supabase SQL Editor untuk membuat tabel dan kebijakan RLS satu pengguna. Buat akun Supabase pribadi terlebih dahulu. Jangan pernah membagikan service_role key; aplikasi browser hanya boleh menggunakan project URL dan anon/publishable key dengan RLS aktif.
