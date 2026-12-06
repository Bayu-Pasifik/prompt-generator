# PRD: Prompt Generator

Versi: 2.0 | Tanggal: 2026-12-06 | Platform: Android, Windows (Flutter)

Perubahan dari v1.0: alur utama diganti dari "isi form enam bagian" menjadi **"tulis ide singkat, pilih tipe, AI menyusun prompt lengkap"**, terinspirasi pola Prompt Cowboy (kolom input tunggal, pemilih tipe seperti Writing, Research, Code, galeri "Discover", Library, Memories). Form enam bagian tetap ada sebagai hasil dan sebagai **Mode Manual**.

## 1. Ringkasan

Prompt Generator mengubah ide atau prompt asal-asalan pengguna menjadi prompt terstruktur yang memuat enam bagian: **Peran, Konteks, Tugas, Format, Contoh, Batasan**. Pengguna menulis satu kalimat di kolom input, memilih tipe prompt (misalnya Writing), lalu aplikasi membuat prompt lengkap yang siap disalin ke Claude, ChatGPT, Gemini, atau LLM lain. Hasil bisa diedit per bagian, diperhalus lewat instruksi lanjutan, dan disimpan ke Library.

## 2. Masalah

- Pengguna awam menulis prompt singkat dan ambigu, sehingga hasil LLM tidak konsisten.
- Pengguna tidak tahu elemen apa saja yang membuat prompt baik.
- Prompt yang berhasil sulit ditemukan dan dipakai ulang.
- Mengisi form enam kolom dari nol terasa berat untuk pengguna baru.

## 3. Tujuan dan Non-Tujuan

### Tujuan
1. Dari ide satu kalimat ke prompt lengkap dalam kurang dari 30 detik.
2. Hasil selalu berstruktur enam bagian dan bisa diedit.
3. Satu basis kode Flutter untuk Android dan Windows dengan UI adaptif.
4. Library, Memories, dan template membuat prompt mudah dipakai ulang dan dipersonalisasi.
5. Tetap berguna tanpa internet lewat Mode Manual.

### Non-Tujuan (v1)
- Menjalankan prompt hasil sebagai chat penuh di dalam aplikasi.
- Akun pengguna, login, dan sinkronisasi cloud.
- Backend milik kami: aplikasi memanggil penyedia LLM langsung dengan API key milik pengguna (BYOK).
- Galeri komunitas atau marketplace.
- Input suara dan lampiran berkas (masuk pasca-MVP).
- iOS, macOS, Linux, web.

## 4. Target Pengguna

| Persona | Kebutuhan | Kebiasaan |
|---|---|---|
| Pelajar/mahasiswa | Ringkasan, belajar, tugas | Android, sesi singkat |
| Pekerja kantoran | Email, laporan, rencana | Windows, sering salin-tempel |
| Kreator konten | Naskah, caption, prompt gambar/video | Android + Windows |
| Developer pemula | Code review, debugging, otomasi | Windows |

Bahasa antarmuka: Indonesia (utama). Prompt hasil mengikuti bahasa ide pengguna.

## 5. Konsep Produk

### 5.1 Tipe prompt
Pemilih tipe menentukan meta-prompt yang dipakai untuk menyusun hasil.

| Tipe | Keterangan | Fokus penyusunan |
|---|---|---|
| Auto | AI memilih tipe yang cocok | Deteksi dari ide |
| Standard | Serba guna | Enam bagian seimbang |
| Research | Analisis, investigasi, ringkasan | Sumber, kedalaman, struktur laporan |
| Writing | Blog, email, artikel | Nada, audiens, panjang, gaya |
| Planning | Eksplorasi dan strategi | Langkah, opsi, kriteria keputusan |
| Agent | Persona, asisten, custom GPT | Peran rinci, aturan perilaku, gaya jawab |
| Image | Gambar dan visual | Subjek, gaya, komposisi, parameter |
| Video | Klip dan adegan | Adegan, gerak kamera, durasi |
| Code | Pengembangan, debugging, refactor | Bahasa, konteks kode, kriteria tes |
| Automation | Alur Zapier, n8n, Make | Pemicu, langkah, penanganan error |

### 5.2 Dua mode
- **Prompt**: tulis ide, hasil prompt langsung.
- **Template**: tulis ide, hasil prompt dengan variabel `{{...}}` yang bisa dipakai ulang dan disimpan.

### 5.3 Memories
Catatan pribadi pengguna (profesi, nada tulisan, bahasa, preferensi format) yang otomatis disertakan saat menyusun prompt. Bisa dimatikan per prompt.

### 5.4 Discover
Galeri prompt siap pakai, dikelompokkan per peran (Umum, Penjualan, Pemasaran, Produk, Engineering, Founder, Operasi, Data, Keuangan, Hukum, HR, Karier) dan per kategori (Writing & Email, Planning, Research, Summarise). Ketuk satu kartu untuk mengisi kolom input atau membuka template.

## 6. Skenario Pengguna

| ID | Sebagai | Saya ingin | Agar |
|---|---|---|---|
| US-01 | Pengguna | menulis ide singkat dan menekan Buat | dapat prompt lengkap tanpa mengisi form |
| US-02 | Pengguna | memilih tipe prompt (Writing, Code, dst.) | hasil sesuai jenis tugas |
| US-03 | Pengguna | melihat hasil dalam enam bagian yang bisa diedit | bisa menyesuaikan |
| US-04 | Pengguna | memberi instruksi lanjutan ("lebih singkat", "tambah contoh") | prompt bisa diperhalus |
| US-05 | Pengguna | menyalin hasil dengan satu ketukan | cepat ditempel ke LLM |
| US-06 | Pengguna | menyimpan prompt ke Library, mencari, memfavoritkan | dipakai ulang |
| US-07 | Pengguna | memilih contoh dari Discover | tidak mulai dari kosong |
| US-08 | Pengguna | menyimpan Memories | prompt otomatis sesuai gaya saya |
| US-09 | Pengguna | membuat template berisi variabel | tugas berulang jadi cepat |
| US-10 | Pengguna | memakai Mode Manual tanpa internet | tetap bisa menyusun prompt |
| US-11 | Pengguna | mengekspor `.md` atau `.txt` | dipakai di aplikasi lain |
| US-12 | Pengguna Windows | memakai shortcut keyboard | kerja lebih cepat |
| US-13 | Pengguna | memasukkan API key sendiri dan memilih model | mengontrol biaya dan privasi |

## 7. Persyaratan Fungsional

### 7.1 MVP (v1.0)

| ID | Persyaratan | Prioritas |
|---|---|---|
| FR-01 | Layar Buat: kolom input besar, pemilih tipe, toggle Prompt/Template, tombol Buat | Must |
| FR-02 | Pemilih tipe dengan 10 opsi (Auto, Standard, Research, Writing, Planning, Agent, Image, Video, Code, Automation) beserta deskripsi satu baris | Must |
| FR-03 | Generator: kirim ide + meta-prompt tipe + Memories ke penyedia LLM, terima enam bagian terstruktur | Must |
| FR-04 | Layar Hasil: enam kartu bagian (Peran, Konteks, Tugas, Format, Contoh, Batasan), bisa diedit; bagian kosong dilewati pada prompt final | Must |
| FR-05 | Kotak "Perhalus": instruksi lanjutan yang merevisi prompt, dengan riwayat revisi dan Undo | Must |
| FR-06 | Salin prompt final (Markdown) ke clipboard dengan umpan balik | Must |
| FR-07 | Ekspor `.md` dan `.txt`; Android juga Share | Should |
| FR-08 | Pengaturan penyedia LLM: pilih penyedia, masukkan API key (disimpan aman), pilih model, tombol uji koneksi | Must |
| FR-09 | Library: simpan otomatis hasil, cari, filter favorit, buka ulang, duplikasi, hapus dengan Undo | Must |
| FR-10 | Discover: minimal 40 prompt siap pakai, difilter per peran dan kategori, dengan pencarian | Must |
| FR-11 | Mode Template: hasil berisi variabel `{{...}}`, dialog pengisian sebelum salin, simpan ke Library sebagai template | Should |
| FR-12 | Memories: tambah/edit/hapus catatan, sakelar aktif per prompt | Should |
| FR-13 | Mode Manual: form enam bagian tanpa AI dengan pratinjau langsung, tersedia offline | Must |
| FR-14 | Penanganan error generator: tanpa internet, key salah, kuota habis, respons tidak valid, dengan opsi coba lagi dan beralih ke Mode Manual | Must |
| FR-15 | Pencarian global (Library, Discover, Memories) | Should |
| FR-16 | Tema terang/gelap/ikuti sistem | Should |
| FR-17 | Layout adaptif: sidebar (Windows) dan drawer/bottom nav (Android) | Must |
| FR-18 | Pemberitahuan privasi sebelum generate pertama: ide dikirim ke penyedia yang dipilih | Must |

### 7.2 Pasca-MVP

| ID | Persyaratan |
|---|---|
| FR-20 | Input suara (dikte) |
| FR-21 | Lampiran berkas sebagai konteks |
| FR-22 | Banding dua versi hasil (A/B) |
| FR-23 | Perkiraan token dan biaya per generate |
| FR-24 | Impor/ekspor Library sebagai JSON |
| FR-25 | Shortcut keyboard lengkap |
| FR-26 | Lokalisasi Inggris |
| FR-27 | Penyedia LLM tambahan |

## 8. Persyaratan Non-Fungsional

| Kategori | Persyaratan |
|---|---|
| Platform | Android 8.0+ (API 26), Windows 10/11 |
| Performa | Cold start < 2 detik; generate tampil bertahap (streaming) bila penyedia mendukung; hasil pertama muncul < 3 detik pada jaringan normal |
| Ukuran | APK < 40 MB |
| Offline | Library, Memories, Discover, Mode Manual, dan ekspor berjalan tanpa internet; Generate dan Perhalus butuh internet |
| Privasi | Tanpa backend dan tanpa analitik. Data tersimpan lokal. Ide dan Memories hanya dikirim ke penyedia LLM saat pengguna menekan Buat atau Perhalus |
| Keamanan | API key di Windows Credential Locker / Android Keystore, tidak pernah ditulis ke log atau berkas ekspor |
| Aksesibilitas | Kontras WCAG AA, target sentuh ≥ 48 dp, navigasi keyboard penuh, label semantik |
| Keandalan | Draf dan ide tidak hilang saat generate gagal; tidak crash saat input kosong |
| Biaya | Pengguna menanggung biaya API sendiri; aplikasi menampilkan model yang dipakai |
| Lokalisasi | Teks UI lewat berkas string |
| Kualitas | Unit test untuk perakit prompt, parser respons, parser variabel; cakupan logika inti ≥ 80% |

## 9. Alur Utama

1. Buka aplikasi di layar Buat.
2. (Opsional) pilih kartu dari Discover untuk mengisi ide.
3. Tulis ide, pilih tipe (atau biarkan Auto), pilih Prompt atau Template.
4. Tekan Buat; hasil muncul dalam enam bagian.
5. Edit bagian atau tulis instruksi di kotak Perhalus.
6. Salin atau ekspor; hasil otomatis tersimpan di Library.

Alur alternatif tanpa internet: Mode Manual, isi enam bagian sendiri, salin.

## 10. Model Data (ringkas)

**Prompt**: `id`, `title`, `idea`, `type`, `mode` (prompt/template), enam bagian (`role`, `context`, `task`, `format`, `examples`, `constraints`), `isFavorite`, `model`, `createdAt`, `updatedAt`

**Revision**: `id`, `promptId`, `instruction`, snapshot enam bagian, `createdAt`

**Memory**: `id`, `text`, `isEnabled`, `createdAt`

**DiscoverItem** (aset JSON bawaan): `id`, `title`, `description`, `roles[]`, `category`, `type`, `idea`

**Settings**: `themeMode`, `provider`, `model`, `privacyAccepted`; API key di secure storage, bukan database.

## 11. Metrik Keberhasilan

| Metrik | Target |
|---|---|
| Waktu dari buka aplikasi sampai prompt tersalin | < 30 detik |
| Peserta uji yang menyelesaikan alur utama tanpa bantuan | ≥ 90% (n ≥ 5) |
| Hasil generate valid (enam bagian terparse) pada 50 ide uji | ≥ 95% |
| Crash pada 30 skenario uji manual | 0 |
| Skor kegunaan (SUS) | ≥ 75 |

## 12. Risiko dan Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Wajib punya API key menghambat pengguna awam | Drop-off saat onboarding | Onboarding langkah demi langkah, Mode Manual dan Discover bisa dipakai tanpa key |
| Respons LLM tidak sesuai format | Gagal parse | Minta keluaran JSON dengan skema tetap, validasi, coba ulang sekali, lalu fallback menampilkan teks mentah |
| API key bocor | Kerugian finansial | Secure storage, tidak dicatat di log, peringatan di dokumentasi |
| Biaya API tak terduga | Keluhan pengguna | Tampilkan model dan perkiraan token; batas panjang input |
| Kualitas prompt bergantung meta-prompt | Hasil biasa saja | Meta-prompt per tipe diuji pada 50 ide dan diiterasi |
| Pengiriman data ke pihak ketiga | Isu privasi | Pemberitahuan eksplisit (FR-18), Memories bisa dimatikan |
| UI Windows terasa seperti aplikasi mobile | Kesan buruk | Sidebar, hover, shortcut sejak awal |
| Terlalu mirip produk acuan | Isu merek | Memakai pola interaksi umum saja; nama, identitas visual, dan teks sendiri |

## 13. Rilis

| Tahap | Isi | Perkiraan |
|---|---|---|
| Alpha | Mode Manual + pratinjau + salin | Minggu 2 |
| Beta | + Generator (BYOK), Hasil, Perhalus, Library | Minggu 6 |
| v1.0 | + Discover, Memories, Template, polish, uji | Minggu 9 |
| v1.1 | Pasca-MVP terpilih | Menyusul |

## 14. Pertanyaan Terbuka

1. Penyedia LLM mana yang didukung di v1.0: satu (misalnya Anthropic) atau dua (+ endpoint kompatibel OpenAI)?
2. Apakah perlu opsi tanpa API key lewat backend kami di masa depan (berarti ada biaya dan akun)?
3. Apakah Discover perlu dalam Inggris juga?
4. Distribusi: Play Store atau APK langsung; Microsoft Store atau installer mandiri?
