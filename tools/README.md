# EjaBee IPA Data Pipeline

Dokumentasi dan panduan reproduksi untuk transkripsi fonetik International Phonetic Alphabet (IPA) pada aplikasi **EjaBee**.

---

## 1. Sumber Data & Lisensi

* **Repositori Sumber:** [open-dict-data/ipa-dict](https://github.com/open-dict-data/ipa-dict)
* **Verified Master Commit SHA:** `972cd67dd5f96bc5660e28070cde26e3928abcd7` (diverifikasi langsung via `git ls-remote`)
* **Berkas Sumber:** `data/en_US.txt` (American English / General American)
* **Hulu Data (Upstream):**
  * `ipa-dict` (@dohliam) — MIT License, Copyright (c) 2016 dohliam
  * `cmudict-ipa` (@lingz / Lingliang Zhang) — MIT License, Copyright (c) 2016 Lingliang Zhang
  * `syllabify` (@kylebgorman / Kyle Gorman) — MIT License, Copyright (c) 2012-2013 Kyle Gorman
  * `CMUdict 0.7b` (Carnegie Mellon University) — BSD-style (2-Clause), Copyright (C) 1993-2015 Carnegie Mellon University

### Kewajiban Lisensi
1. Menyertakan copyright notice dan teks lisensi MIT dan BSD di dalam aplikasi (diimplementasikan via `LicenseRegistry` pada menu Pengaturan dan dialog sumber data).
2. Data bersifat bebas digunakan secara komersial maupun non-komersial tanpa batasan copyleft atau share-alike pada kode aplikasi.

---

## 2. Cara Mengunduh Berkas Sumber

Jika berkas `tools/cache/en_US_ipa.txt` tidak ada di repositori lokal, skrip `tools/add_ipa_to_words.py` akan mengunduhnya secara otomatis dari:
```text
https://raw.githubusercontent.com/open-dict-data/ipa-dict/master/data/en_US.txt
```
Atau dapat diunduh manual melalui terminal:
```bash
mkdir -p tools/cache
curl -L -o tools/cache/en_US_ipa.txt https://raw.githubusercontent.com/open-dict-data/ipa-dict/master/data/en_US.txt
```

---

## 3. Aturan Pemilihan Varian (Multi-Variant Resolution)

Ketika satu kata memiliki beberapa varian pelafalan di `en_US.txt` (terdapat 55 kata):
1. **Weak Vowel Merger (`/ə/` vs `/ɪ/`):** Vokal tak bertekanan di suku kata non-akhir memilih schwa `/ə/` (mis. `blanket` -> `/ˈblæŋkət/`).
2. **Silabis Utuh Pedagogis (Anti-Syncope):** Menghindari kontraksi ucapan cepat demi kejelasan ejaan (*spelling bee*), mis. `camera` -> `/ˈkæmɚə/`, `family` -> `/ˈfæməli/`, `boundary` -> `/ˈbaʊndɚi/`.
3. **Anti-Reduksi Konsonan:** Mempertahankan konsonan kluster penting agar terlihat ejaannya, mis. `government` -> `/ˈɡʌvɚnmənt/` (dengan `n`), `landscape` -> `/ˈlændˌskeɪp/` (dengan `d`).
4. **Kesesuaian Aksen US & Kelas Kata:**
   * `tomato` -> `/təˈmeɪˌtoʊ/` (diphthong US `/eɪ/`, bukan British `/ɑ/`).
   * `museum` -> `/mjuˈziəm/` (stres suku kata kedua).
   * `umbrella` -> `/əmˈbrɛlə/` (stres suku kata kedua).
   * `progress` (noun) -> `/ˈprɑˌɡrɛs/` (stres awal untuk kata benda).

---

## 4. Aturan Normalisasi Simbol Fonetik

Setelah varian terpilih, simbol dinormalisasi dengan aturan berikut:
1. `ɫ` (U+026B) dinormalisasi menjadi `l` (U+006C).
2. `ɹ` (U+0279) dinormalisasi menjadi `r` (U+0072).
3. Vokal `ə` (schwa) yang menjadi **vokal pertama setelah tanda tekanan** (`ˈ` atau `ˌ`, melewati onset konsonan) dinormalisasi menjadi `ʌ` (wedge), mis. `ˈbrʌðɚ`, `ˈbʌtɚ`.
4. Vokal `ɝ` yang **BUKAN vokal pertama setelah tanda tekanan** dinormalisasi menjadi `ɚ` (unstressed schwar), mis. `ˈdɑktɚ`, `ˈkæmɚə`.
5. **Pembersihan Stres Sekunder Bersebelahan:** Tanda tekanan sekunder `ˌ` di awal kata dihapus apabila suku kata pertama bertanda `ˌ` dan suku kata kedua langsung bertanda `ˈ` (dua suku kata bertekanan berdampingan langsung, mis. `initiative` -> `/ɪˈnɪʃətɪv/`, `eccentric` -> `/ɛkˈsɛntrɪk/`). Kata dengan jeda vokal/suku kata di antaranya (seperti `pioneer` -> `/ˌpaɪəˈnɪr/`) tetap mempertahankan `ˌ`.
6. **Koreksi Override Deklaratif Anomali CMUdict:**
   * `insidious` -> `/ɪnˈsɪdiəs/` (menghapus tanda `ˌ` sekunder pada sufiks tak bertekanan `-ious`).
   * `hospital` -> `/ˈhɑspɪtəl/` (menghapus tanda `ˌ` sekunder di dalam klaster `-spi-`).

---

## 5. Menjalankan Pipeline

Skrip bersifat **idempoten** (hanya mengisi kata yang belum memiliki nilai `ipa` atau bernilai null):
```bash
python tools/add_ipa_to_words.py
```
Untuk menimpa ulang seluruh entri (force refresh):
```bash
python tools/add_ipa_to_words.py --force
```
