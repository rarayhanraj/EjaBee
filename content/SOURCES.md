# Sumber Data & Atribusi Lisensi — EjaBee

Dokumen ini mencatat seluruh sumber data, referensi CEFR, dan daftar kata yang digunakan dalam aplikasi **EjaBee** sesuai dengan spesifikasi PRD 1.1 Bagian 7.

---

## 1. Referensi CEFR (Common European Framework of Reference)

Dataset kosakata EjaBee dikelompokkan ke dalam tiga tingkat kesulitan berdasarkan referensi CEFR terdokumentasi:

### A. CEFR-J Vocabulary Profile (v1.5)
- **Cakupan Level**: A1, A2, B1, B2 (Digunakan untuk level **Mudah** dan **Sedang**)
- **Penyusun**: Tono Laboratory, Tokyo University of Foreign Studies (TUFS)
- **Repositori**: [openlanguageprofiles/olp-en-cefrj](https://github.com/openlanguageprofiles/olp-en-cefrj)
- **Lisensi**: Dapat digunakan secara bebas untuk keperluan penelitian dan non-komersial/komersial dengan sitasi yang benar.
- **Sitasi Resmi**:
  > Tono, Y. (2013). *CEFR-J Vocabulary Profile v1.5*. Tokyo: Tokyo University of Foreign Studies.

### B. Octanove Vocabulary Profile (v1.0)
- **Cakupan Level**: C1, C2 (Digunakan untuk level **Sulit**)
- **Penyusun**: Octanove Labs
- **Repositori**: [openlanguageprofiles/olp-en-cefrj](https://github.com/openlanguageprofiles/olp-en-cefrj)
- **Lisensi**: Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)
- **Ketentuan**: Setiap turunan atau distribusi ulang dataset yang memuat kosakata tingkat C1–C2 wajib menyertakan atribusi yang sesuai dan dilisensikan di bawah ketentuan yang kompatibel.

---

## 2. Kamus Validasi Lokal (SCOWL)

Kamus lokal digunakan secara offline untuk memvalidasi bahwa opsi distraktor yang dihasilkan oleh algoritma maupun fallback distractors **bukan** merupakan kata bahasa Inggris yang sah:

- **Nama Sumber**: SCOWL (Spell Checking Oriented Word Lists)
- **Penyusun**: Kevin Atkinson
- **Ukuran**: Skala ~70 mencakup varian ejaan US, GB, CA, dan AU serta bentuk infleksi (jamak, -s, -ed, -ing).
- **Lisensi**: MIT-like Notice / Open Source BSD-compatible notice.
- **Pemberitahuan Hak Cipta**:
  > Copyright 2000-2018 by Kevin Atkinson. Permission to use, copy, modify, distribute and sell this software and its documentation for any purpose is hereby granted without fee, provided that the above copyright notice appear in all copies.

---

## 3. Metodologi Seleksi Kosakata EjaBee

Seluruh kosakata yang dimasukkan ke dalam `assets/words.json` telah melewati penyaringan ketat berdasarkan aturan seleksi:
1. **Kata Tunggal**: Hanya huruf `a–z` tanpa spasi, tanda hubung (`-`), atau apostrof (`'`).
2. **Panjang Minimal**: $\ge 3$ huruf.
3. **Ejaan Standar US**: Menggunakan ejaan resmi bahasa Inggris Amerika (contoh: *color*, *center*, *theater*, *traveler*).
4. **Bebas Homofon**: Kata-kata yang memiliki pelafalan identik dengan ejaan berbeda dieliminasi (misal: *their*/*there*, *knight*/*night*, *flower*/*flour*, *peace*/*piece*).
5. **Bebas Homograf Ambigu**: Kata-kata yang lafalnya berubah berdasarkan konteks atau kelas kata dieliminasi (misal: *read*, *lead*, *wind*, *tear*).
6. **Definisi & Terjemahan Edukatif**: Memuat satu makna utama yang paling representatif dalam bahasa Indonesia lengkap dengan contoh kalimat alami $\le 15$ kata.
7. **Tiga Fallback Distractors Terverifikasi**: Tepat 3 opsi ejaan salah yang memenuhi 6 kriteria validasi PRD §6.3.

---

## 4. Statistik & Distribusi Dataset EjaBee Fase 1

- **Total Kosakata**: 360 kata terverifikasi (memenuhi target PRD: 300–500 kata).
  - **Level Mudah (Easy / CEFR A1–A2)**: 120 kata ($\ge 100$ kata).
  - **Level Sedang (Medium / CEFR B1–B2)**: 120 kata ($\ge 100$ kata).
  - **Level Sulit (Hard / CEFR C1–C2)**: 120 kata ($\ge 100$ kata).
- **Fallback Distractors**: 1.080 opsi ejaan salah (tepat 3 per kata, 100% lolos 6 kriteria PRD).
- **Kamus Validasi SCOWL Offline**: 91.964 kata bahasa Inggris unik terintegrasi di `assets/wordlist_scowl.txt`.

