# Catatan Rilis (Release Notes) — EjaBee

Dokumen ini mencatat riwayat versi, fitur baru, perbaikan bug, dan pembaruan arsitektur pada aplikasi **EjaBee**.

---

## [3.2.0] — 8 Desember 2026

Rilis ini mencakup seluruh perubahan aplikasi setelah versi 3.1.2. Versi Android: `3.2.0`, build number: `2`.

### Fitur Baru
* **Transkripsi fonetik IPA**: Menampilkan pelafalan IPA asli pada antarmuka kata, dengan normalisasi simbol dan tanda stres serta koreksi data untuk kata tertentu. Transkripsi fallback yang tidak tersedia tidak ditampilkan.
* **Statistik baru**: Mengganti grafik tren lama dengan ringkasan akurasi, daftar Kata Dikuasai, dan Kata Sering Salah berdasarkan riwayat percobaan. Mendukung pemilihan mode dan tingkat kesulitan serta halaman daftar lengkap.
* **Lisensi sumber data**: Menambahkan halaman atribusi dan lisensi sumber data pelafalan.

### Penyempurnaan
* Menyeragamkan header layar, tombol kembali, dan tombol aksi permainan.
* Menyelaraskan kartu feedback benar dan salah serta menambahkan tombol Lanjut pada feedback benar.
* Memperbaiki ikon dialog keluar, penjajaran kartu Home, warna semantik statistik, dan tampilan daftar panjang.
* Statistik menggunakan mode bermain terakhir sebagai pilihan awal.

### Data dan Kompatibilitas
* Menambahkan data IPA dan pembaruan konten versi 2.
* Menaikkan skema database ke versi 3, termasuk migrasi penambahan kolom IPA dan indeks statistik. Nomor skema database terpisah dari versi aplikasi.
* Memperkuat sinkronisasi konten melalui pembaruan transaksional, mekanisme retry, dan perlindungan instance database.
* Menambahkan pengujian migrasi database v1/v2 ke v3, repository statistik, dan tampilan statistik.

### Pemeliharaan Repository
* Memisahkan file internal agent, perencanaan, dan referensi desain dari riwayat Git yang akan dibagikan. Catatan rilis dan atribusi lisensi tetap disertakan.

---

## [3.1.2] — 6 November 2026

### ✨ Fitur Baru & Pembaruan
* **Animated Splash Screen**:
  * Menambahkan layar splash dengan maskot lebah animasi (*scale & fade entrance*), tipografi brand, dan transisi mulus ke Home Screen.
* **Header Sesi Bermain & Feedback (Mode + Tingkat Kesulitan 2 Baris)**:
  * Mengubah judul header menjadi dua baris: Nama Mode di baris atas (17sp w800) dan Tingkat Kesulitan di baris bawah dengan ukuran lebih kecil (12sp w600) dan warna kontras lembut (*onSurfaceVariant*).
* **Sinkronisasi Volume Audio dengan Media Perangkat**:
  * Mengalihkan stream audio TTS dan Sound Effects (`audioplayers`) ke stream media perangkat Android (`AndroidUsageType.media` dan `AndroidContentType.music`) serta kategori `playback` di iOS sehingga volume aplikasi dapat diatur langsung menggunakan tombol volume media fisik perangkat.
* **Home Screen Button Spacing**:
  * Mengatur ulang bobot spacer elastis agar tombol Mulai, Pengaturan, dan Statistik naik sedikit lebih tinggi dan seimbang dengan maskot hero.
* **Animasi Transisi Statistik 7 Hari vs 30 Hari**:
  * Memperbaiki pemanggilan asynchronous pada ringkasan statistik sehingga widget tree tetap bertahan (*mounted*) dan efek geser (*sliding animation*) pada tombol switch 7 Hari vs 30 Hari berjalan mulus tanpa kedip.

---

## [3.1.1] — 6 November 2026

### 🐛 Perbaikan Bug & Penyempurnaan Tampilan
* **Ikon Aplikasi (*App Launcher Icon*)**:
  * Menghasilkan suite lengkap aset ikon launcher (resolusi mdpi, hdpi, xhdpi, xxhdpi, xxxhdpi) dengan maskot lebah EjaBee vector di atas latar krem hangat (`#FEF3C7`).
  * Mengonfigurasi ikon adaptif modern Android 8.0+ (`mipmap-anydpi-v26/ic_launcher.xml` & `ic_launcher_round.xml`) serta mendeklarasikan `android:roundIcon` di `AndroidManifest.xml` agar ikon tampil sempurna di semua launcher perangkat (MIUI/HyperOS, Samsung One UI, Pixel Launcher, dll.).
* **Home Screen & Layout Spacing**:
  * Menggunakan sistem *LayoutBuilder* dan *Spacer* elastis untuk menyeimbangkan tata letak Home Screen secara optis dan vertikal sehingga tidak lagi menumpuk di bagian atas layar.
* **Pilih Mode (Play Selection)**:
  * Menyesuaikan bantalan vertikal (*bottom offset*) kartu pilihan mode agar berada persis di tengah visual (*optical vertical center*).
* **Header Sesi Bermain & Feedback**:
  * Mengganti label statis *"Sesi Bermain"* di bagian AppBar dengan informasi dinamis mode dan tingkat kesulitan (misal: *"Mode Ketik • Mudah"*, *"Pilihan Ganda • Sedang"*).
  * Menghapus teks *"Dengarkan Kata"* pada mode ketik dan mode pilihan ganda untuk antarmuka yang lebih bersih dan tenang.
* **Mode Ketik (Input Slot & Hint Text)**:
  * Menghilangkan warna kontras persegi (*inner square contrast*) pada box input jawaban dengan menonaktifkan fill background bawaan tema (`filled: false`, `fillColor: Colors.transparent`) sehingga latar rounded menyatu mulus tanpa garis kotak.
  * Mengubah teks placeholder menjadi *"Ketik jawaban"* dan memastikan posisinya rata tengah sempurna (*center-aligned*) secara horizontal dan vertikal.
* **Layar Feedback Benar & Salah**:
  * **Feedback Benar**:
    * Mengubah badge status *"Benar Sekali!"* menjadi *"Benar!"* dengan ukuran font yang sedikit lebih besar dan proporsional.
    * Menambahkan kotak contoh kalimat penggunaan kata (*example sentence*) dengan format yang konsisten seperti pada feedback salah.
    * Menata ulang jarak/spacing antara bar timer, ikon audio, dan kartu jawaban sehingga posisi kartu naik sedikit lebih proporsional.
  * **Feedback Salah**:
    * Menghapus judul *"CONTOH PENGGUNAAN"* pada kartu contoh kalimat sehingga langsung menampilkan kalimat contoh.
    * Menipiskan ketebalan garis bawah (*underline thickness*) pada kata soal di contoh kalimat.
* **Statistik**:
  * Menambahkan animasi geser halus (*sliding animated indicator*) 220ms pada tombol switch rentang waktu (*7 Hari* vs *30 Hari*).
* **Transisi Layar Global**:
  * Mempercepat durasi transisi antar-layar dari 200ms menjadi 150ms agar aplikasi terasa lebih responsif dan gesit.
* **Efek Suara (*SFX*) Salah**:
  * Memperbesar volume audio getaran buzz ejaan salah (`sfx_wrong.wav`) sebesar 1.65x (puncak amplitudo naik dari 15.822 ke 26.106) agar terdengar jelas dan tegas di speaker perangkat.

---

## [3.1.0] — 6 November 2026

### 🎨 Desain Minimalis & Pembersihan UI
* **Home Screen**:
  * Menghapus pill *"Siap Bermain"*, subjudul *"Tingkat Mudah • 360 Kata"*, dan indikator *streak*.
  * Menghapus baris *"Uji Suara Pelafalan"* di bagian bawah.
  * Menukar posisi grid Bento: **Pengaturan di kiri**, **Statistik di kanan** dengan ikon dan teks rata tengah (*centered*).
  * Memperbaiki kontras ikon play tombol *Mulai* di Dark Mode (*amber-300* di atas *dark amber* dengan rasio kontras 10.4:1).
* **Alur Pemilihan Mode & Tingkat**:
  * Menghapus stepper pill *"LANGKAH 1 DARI 2"*.
  * Memposisikan kartu pilihan mode dan pilihan tingkat kesulitan tepat di tengah layar (*vertically centered*).
* **Mode Ketik & Keyboard Native**:
  * Menghapus banner peringatan *"Kata diganti! Dengarkan kembali..."*.
  * Mengganti virtual keyboard custom dengan **keyboard bawaan perangkat (native)**.
  * Menonaktifkan koreksi otomatis, rekomendasi kata, dan spellcheck (`autocorrect: false`, `enableSuggestions: false`, `spellCheckConfiguration: disabled`) untuk menjaga integritas tes ejaan.
  * Menghaluskan kontras latar kotak input agar menyatu alami tanpa garis tepi yang kontras mencolok.
* **Peningkatan Kontras Dark Mode**:
  * Meningkatkan kontras warna *surface card* (`#1F293D`), elevated surface (`#2A364E`), dan hairline border (`#45556F`) terhadap background canvas (`#0F172A`) agar kartu dan tombol terlihat lebih tegas dan nyaman dibaca.
* **Dialog Konfirmasi Keluar**:
  * Menghapus kalimat *"Progres jawaban Anda telah otomatis tersimpan."* sehingga dialog menjadi ringkas dan langsung ke opsi tindakan.
* **Layar Feedback & Kotak Koreksi Huruf**:
  * **Jawaban Salah (Mode Ketik)**:
    * Menghapus terjemahan kalimat bahasa Indonesia (`exampleId`), menyisakan kalimat contoh bahasa Inggris.
    * Memberi garis bawah (*underline*) dan aksen tebal pada kata soal di dalam contoh kalimat bahasa Inggris.
    * Menghaluskan ukuran kotak huruf koreksi (*letter diff tiles*) dengan penskalaan adaptif dan membungkusnya dalam *FittedBox* satu baris agar kata-kata panjang (seperti `DECISION`, `PRONUNCIATION`) muat rapi dalam satu baris tanpa terpotong ke baris kedua.
  * **Jawaban Salah (Mode Pilihan Ganda)**:
    * Menghapus label hitam *"Benar"* pada kartu opsi.
    * Menghapus kotak bento kata target tersendiri di bawah 4 opsi.
    * Menghapus kalimat instruksi *"Dengarkan dan pilih..."* di bagian atas.
  * **Jawaban Benar**:
    * Menghapus teks instruksi *"Tap untuk lanjut • Tahan untuk jeda"* beserta ikon tap.
    * Menghapus duplikasi kata soal di bawah kartu arti kata.
    * Durasi jeda otomatis default disesuaikan menjadi **5 detik**.
* **Layar Pengaturan**:
  * Menyederhanakan bagian Manajemen Data: menghapus card pembungkus dan deskripsi, langsung menampilkan tombol merah *"Reset Riwayat Latihan"*.
  * Menambahkan animasi transisi geser (*sliding animated indicator*) halus berdurasi 220ms pada pemilih Tema dan Kecepatan Audio.
  * Memperbaiki fungsionalitas tombol *"Uji Suara"* agar memutar sampel audio kata sesuai kecepatan suara yang dipilih.

### ⚡ Perbaikan Fitur & Optimalisasi
* **Penghapusan Fitur Streak**: Menghapus fitur dan tracking *streak* secara global di seluruh aplikasi (Home dan Statistik).
* **Penghapusan Haptic Feedback**: Menghapus seluruh getaran haptic dari semua alur aplikasi.

---

## [2.0.0] — 4 November 2026

### 🌟 Fitur Baru (Phase 2 & Audio-Visual Enhancements)
* **Layar Pengaturan Lengkap (`SettingsScreen`)**:
  * **Kecepatan Audio**: Pengaturan kecepatan suara pemutaran kata (0.75x Lambat, 1.0x Normal, 1.25x Cepat).
  * **Tema Gelap (*Dark Mode*)**: Dukungan penuh tema Terang (*Light*), Gelap (*Dark*), dan Ikuti Sistem dengan palet *Warm Educational Tactile*.
  * **Jeda Otomatis (*Auto-Advance Delay*)**: Pilihan durasi bar timer (1.5 detik Cepat, 3.0 detik Normal, 5.0 detik Santai).
  * **Pengaturan Efek & Getaran**: Switch toggle ON/OFF mandiri untuk suara dan haptik.
  * **Reset Data Progres**: Kemampuan menghapus seluruh riwayat dan statistik dari SQLite dengan dialog konfirmasi aman.
* **Pengulangan Kata Sering Salah (*Spaced Repetition*)**:
  * Logika `WordSelector` kini membobotkan frekuensi kesalahan pengguna (`mistake_count`). Kata-kata yang sering salah akan memiliki probabilitas muncul kembali lebih tinggi untuk dilatih ulang, dengan tetap mematuhi jendela anti-repetisi (*anti-repetition window*).
* **Efek Suara (*Sound Effects*) & Haptic**:
  * Audio *chime* ceria saat mengeja benar (`sfx_correct.wav`).
  * Audio *buzz* lembut saat mengeja salah (`sfx_wrong.wav`).
  * Getaran haptik (*haptic feedback*) saat jawaban salah.
* **Kotak Contoh Kalimat pada Jawaban Benar**:
  * Ditambahkan kartu bernada warna samar (*subtle container*) di bawah definisi kata untuk menampilkan contoh kalimat bahasa Inggris dan artinya.

### 🎨 Desain & Antarmuka Minimalis
* **Pemisahan Layar Mulai Main**:
  * Alur baru yang terpisah dan cepat: **Pilih Mode** &rarr; **Pilih Tingkat** &rarr; **Permainan Langsung Dimulai**.
* **Typewriting & Tombol Minimalis**:
  * Menghilangkan seluruh teks subjudul panjang yang tidak esensial.
  * Label tombol dibuat ringkas:
    * Home: `Main`, `Statistik`, `Pengaturan`.
    * Mode Ketik: `Cek`.
    * Feedback Sheet: `Lanjut`.
* **Tata Letak Tombol Hint & Lewati**:
  * Tombol `Hint` dipindahkan ke **kiri atas**.
  * Tombol `Lewati` berada di **kanan atas**.
* **Kotak Koreksi Huruf (*Diff Letter Tiles*) Adaptif**:
  * Ukuran dasar kotak huruf diperkecil dari `38x46` menjadi `26x34`.
  * Sistem penskalaan otomatis hingga `18–24px` untuk kata panjang (8–12+ huruf) sehingga kata seperti `DECISION` pas dalam satu baris tanpa terpotong.
* **Statistik Lebih Bersih & Cepat**:
  * Menghapus log panjang riwayat percobaan dan daftar 10 kata sering salah agar layar statistik berfokus pada metrik utama: Akurasi, Ringkasan Angka, Grafik Tren Performa (7 Hari / 30 Hari / Mingguan), dan Rincian per Mode & Tingkat.
* **Pembersihan Info Sistem**:
  * Menghapus badge info offline di Home. Banner error hanya ditampilkan jika terjadi kendala sistem riil dan dapat ditutup pengguna via tombol `(X)`.
* **Animasi Halus (*Smooth Transitions*)**:
  * Transisi halaman menggunakan `FadeTransition` dan kartu feedback menggunakan kombinasi `ScaleTransition` dan `FadeTransition`.

---

## [1.2.0] — 4 November 2026

### 🚀 Perubahan Arsitektur Audio (100% Pre-bundled Offline MP3)
* **Peralihan dari Google TTS ke Bundled MP3**:
  * Menghilangkan ketergantungan pada Google Text-to-Speech bawaan perangkat yang menyebabkan *NullPointerException* dan crash pada perangkat Xiaomi/MIUI/HyperOS.
  * Memaketkan **360 file audio MP3** berkualitas tinggi dengan pengucapan US English natural langsung di dalam paket aplikasi (`assets/audio/`, total 3.88 MB).
  * Mengganti library dengan `audioplayers` untuk pemutaran audio lokal yang stabil, tanpa izin internet, dan tanpa konfigurasi pengaturan HP.
* **Zero Configuration**:
  * Pengguna tidak lagi diwajibkan mengunduh voice pack tambahan di menu pengaturan HP.

---

## [1.1.0] — 3 November 2026

### 🛠️ Perbaikan Stabilitas & Optimalisasi Cold Startup
* **Font Lokal Offline**:
  * Memaketkan font `Plus Jakarta Sans` dan `Inter` langsung ke dalam folder `assets/fonts/` dan mematikan pengunduhan runtime via `GoogleFonts.config.allowRuntimeFetching = false;` untuk mencegah *freeze* 10–30 detik saat aplikasi pertama kali dibuka tanpa internet.
* **Kepatuhan Gradle & Java 21**:
  * Memperbarui Gradle Wrapper ke versi 8.14.6 dan AGP 8.3.2 untuk kompatibilitas penuh dengan JDK 21.

---

## [1.0.0] — 2 November 2026

### 🐣 Rilis Awal (MVP Fase 1)
* **Dua Mode Permainan**: Mode Ketik (*Typing Challenge*) dan Mode Pilihan Ganda (*Multiple Choice* dengan 4 opsi pilihan).
* **Tiga Tingkat Kesulitan**: Mudah (A1–A2), Sedang (B1–B2), dan Sulit (C1–C2).
* **Dual-Row Diff Alignment**: Visualisasi koreksi huruf salah ketik (substitusi, kelebihan huruf, kekurangan huruf) berbasis algoritma modifikasi Levenshtein Distance.
* **Instagram Story Bar Timer**: Bar timer dinamis dengan gestur tap untuk lanjut cepat dan tahan untuk jeda.
* **Database SQLite Lokal**: Penyimpanan riwayat percobaan dan 360 kosakata dengan skema transaksi aman dan *idempotency guard* (`attempt_id`).
* **Desain Warm Educational Tactile**: Mengadopsi sistem token desain warna bertema madu, karamel, dan hijau zamrud.
