# Peningkatan Efisiensi UI, Pengaturan Situs (SEO), Optimasi CRUD Project, Pengaturan Logo, & Fitur Cropping Gambar

## Ringkasan Tujuan
Tujuan dari perubahan ini adalah:
1. **Efisiensi Tampilan Home (UI/UX)**: Mengurangi ruang kosong (whitespace) yang berlebihan pada halaman utama.
2. **Pengaturan Dinamis (Site Settings) & Logo**:
   - Menambahkan pengaturan **Judul Web (SEO Title)** dan **Deskripsi Web (SEO Description)**.
   - Menambahkan fitur **Upload Logo Website** di panel pengaturan agar Navbar tidak hanya menampilkan teks, tetapi bisa diganti menjadi gambar logo (SVG/PNG). Dilengkapi juga dengan panduan/hint di bawah form upload.
3. **Optimasi Dashboard Admin (CRUD Project)**: Mengoptimalkan tampilan tabel daftar project agar aksi Edit, Delete, dan View lebih interaktif.
4. **Fitur Upload & Crop Gambar Project/Logo**: 
   - Mengubah form input gambar pada penambahan/pengeditan project menjadi fitur **Upload Gambar** ke Supabase Storage.
   - Menambahkan **Fitur Crop (Client-side Cropping)** sebelum gambar diunggah ke Supabase Storage, menggunakan pustaka `nuxt crop` untuk memastikan rasio gambar (misal 16:9 untuk proyek, 1:1 untuk logo) konsisten dan rapi.
5. **Pembuatan Aset Gambar Visual (Mockup)**: Membuat aset visual/gambar mockup berkualitas tinggi menggunakan tool image generator AI untuk portofolio awal agar tampilan website langsung terlihat profesional dan premium.

> [!IMPORTANT]
> **User Review Required**
> Mohon tinjau rencana di bawah ini. Pastikan Anda memiliki *storage bucket* di Supabase bernama `projects` dan `avatars` (untuk logo). Kami juga akan menambahkan dependensi `cropperjs` untuk fitur cropping.

## Ide Tambahan yang Diusulkan
- **Auto-Compression**: Sebelum gambar di-upload ke Supabase, hasil crop akan dikompresi ke format WebP/JPEG dengan kualitas 80% untuk menghemat penyimpanan Supabase dan mempercepat loading halaman bagi pengunjung.
- **Rasio Aspek Fleksibel**: Menyediakan opsi rasio crop (bebas, 1:1, atau 16:9) pada saat mengedit gambar proyek.
- **Asset Mockup Generator**: Kami akan membuatkan 3-4 gambar ilustrasi mockup bertema teknologi/web development untuk digunakan sebagai gambar proyek default agar portofolio tidak kosong.

## Proposed Changes

### 1. Dependensi Tambahan
- Menginstal `cropperjs` untuk menangani fitur crop gambar di sisi klien.

### 2. Database & Storage (Supabase)

#### [MODIFY] [site_settings.sql](file:///c:/cv0n_web/CVQais/sql/site_settings.sql)
- Menambahkan kolom `seo_title text default 'CVQais - Portfolio'`.
- Menambahkan kolom `seo_description text`.
- Menambahkan kolom `site_logo text` (untuk menyimpan URL logo).

### 3. Pengaturan Global, Header & Admin

#### [NEW] [ImageCropperModal.vue](file:///c:/cv0n_web/CVQais/app/components/ImageCropperModal.vue)
- Komponen modal baru menggunakan `@nuxt/ui` Modal dan `cropperjs` yang menerima input file gambar, menampilkan antarmuka cropping, dan mengembalikan data Blob/File yang telah di-crop.

#### [MODIFY] [settings.vue](file:///c:/cv0n_web/CVQais/app/pages/admin/settings.vue)
- Integrasi `ImageCropperModal` untuk cropping logo dengan rasio 1:1 sebelum upload ke Supabase.
- Form upload logo website dan input SEO Title/Description.

#### [MODIFY] [Navbar.vue](file:///c:/cv0n_web/CVQais/app/components/Navbar.vue)
- Mengubah teks nama web menjadi logo `<img>` jika `site_logo` tersedia.

#### [MODIFY] [app.vue](file:///c:/cv0n_web/CVQais/app/app.vue)
- Menginjeksi meta tags SEO secara dinamis.

### 4. Halaman Admin (CRUD Project)

#### [MODIFY] [admin/new.vue](file:///c:/cv0n_web/CVQais/app/pages/admin/new.vue) & [admin/edit/[id].vue](file:///c:/cv0n_web/CVQais/app/pages/admin/edit/[id].vue)
- Integrasi `ImageCropperModal` dengan aspek rasio 16:9 atau bebas untuk gambar proyek sebelum upload.

### 5. Pembuatan Aset Gambar Awal
- Membuat beberapa aset gambar proyek berestetika tinggi menggunakan generator gambar untuk diunggah sebagai konten demo proyek.

## Verification Plan
1. **Pembaruan Database**: Jalankan SQL migration.
2. **Uji Fitur Cropping**: Memilih gambar besar, memastikan modal crop muncul, memotong gambar, dan mengunggah hasilnya.
3. **Uji Tampilan & SEO**: Memastikan logo terpotong dengan rapi 1:1 di Navbar dan deskripsi SEO terdeteksi di Meta Tags.
