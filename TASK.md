# TASK: Rencana Pengerjaan Prompt Generator

Versi 2.0. Rujukan: `PRD.md` (apa), `DESIGN.md` (bagaimana). Centang `[x]` saat selesai. Estimasi untuk satu developer, satuan jam kerja (j).

Prioritas: **M** = Must, **S** = Should, **C** = Could (pasca-MVP).

Urutan sengaja memajukan Mode Manual dan Library lebih awal agar aplikasi sudah berguna sebelum integrasi LLM selesai.

---

## Fase 0. Persiapan (± 4 j)

- [x] T0.1 Pasang Flutter SDK stabil; aktifkan target Windows dan Android; `flutter doctor` bersih (M)
- [x] T0.2 Pasang Visual Studio dengan workload "Desktop development with C++" (M)
- [x] T0.3 Siapkan emulator atau perangkat Android fisik (M)
- [x] T0.4 `flutter create` dengan platform `android,windows`; atur nama paket dan ID aplikasi (M)
- [x] T0.5 Inisialisasi git, `.gitignore`, commit pertama (M)
- [x] T0.6 Aktifkan lint dan format otomatis (S)

**Selesai bila**: `flutter run -d windows` dan `flutter run -d android` menampilkan aplikasi contoh.

---

## Fase 1. Fondasi (± 12 j)

- [x] T1.1 Struktur folder sesuai DESIGN A3 (M)
- [x] T1.2 Tambah dependensi; verifikasi dukungan Windows + Android tiap paket, terutama secure storage dan share (M)
- [x] T1.3 Tema Material 3 terang/gelap dengan token DESIGN B2 (M)
- [x] T1.4 `AppShell` adaptif: sidebar 240 dp (Windows), drawer + bottom bar (Android) (M)
- [x] T1.5 Router: Buat, Hasil, Library, Memories, Cari, Pengaturan, Mode Manual (M)
- [x] T1.6 Lokalisasi ARB; semua teks lewat `AppLocalizations` (M)
- [x] T1.7 Ukuran jendela minimum 900×600 di Windows (S)

**Selesai bila**: navigasi antar layar kosong berfungsi di kedua platform dengan layout benar.

---

## Fase 2. Inti Domain (± 10 j)

- [x] T2.1 Model `PromptSections`, enum `PromptType`, `GenerationRequest` (M)
- [x] T2.2 `PromptAssembler`: urutan tetap, lewati bagian kosong, pangkas spasi (M)
- [x] T2.3 Parser variabel `{{nama}}`: ekstrak, terapkan, biarkan yang belum diisi (S)
- [x] T2.4 Unit test assembler dan parser variabel (M)

**Selesai bila**: unit test lulus; folder `domain` tanpa dependensi Flutter.

---

## Fase 3. Penyimpanan dan Mode Manual (± 20 j)

- [x] T3.1 Penyimpanan: diganti berkas JSON atomik (bukan drift) untuk `prompts` dan `memories`; revisi disimpan di memori sesi (M)
- [x] T3.2 `PromptRepository`: simpan, perbarui, hapus, daftar, cari (M)
- [x] T3.3 Uji repository dengan database in-memory (M)
- [x] T3.4 Widget `SectionCard` (ikon, judul, edit, kosong/terisi, salin per bagian) (M)
- [x] T3.5 Layar Mode Manual: enam kartu + `PreviewPanel` (mono, seleksi, hitung karakter) (M)
- [x] T3.6 Layout Hasil/Manual: Android tab Kartu/Pratinjau + FAB Salin; Windows dua panel 55/45 (M)
- [x] T3.7 Salin ke clipboard dengan umpan balik; nonaktif bila prompt kosong (M)
- [x] T3.8 Ekspor `.md` dan `.txt` (nama berkas aman), Windows dialog simpan, Android Share (S)
- [x] T3.9 Library: daftar, cuplikan, cari, favorit, buka ulang, duplikasi, hapus dengan Undo (M)
- [x] T3.10 Simpan otomatis ke Library saat salin/ekspor (S)
- [x] T3.11 Widget test layar Hasil/Manual pada lebar 400 dan 1200 dp (M)

**Selesai bila (Alpha)**: bisa mengisi enam bagian, melihat pratinjau, salin, ekspor, dan menemukan prompt di Library setelah restart.

---

## Fase 4. Pengaturan dan Penyedia LLM (± 18 j)

- [x] T4.1 Interface `LlmProvider` (generate streaming, testConnection) (M)
- [x] T4.2 Implementasi penyedia pertama; baca dokumentasi API resmi untuk endpoint, header, format streaming, dan ID model terkini (M)
- [x] T4.3 (Opsional) penyedia kedua kompatibel OpenAI (C)
- [x] T4.4 Secure storage untuk API key; verifikasi di Windows dan Android (M)
- [x] T4.5 Layar Pengaturan: penyedia, kolom key tersamarkan, pilih model, "Uji koneksi" (M)
- [x] T4.6 Dialog onboarding API key dan pemberitahuan privasi (FR-18) (M)
- [x] T4.7 Pastikan key dan isi prompt tidak pernah masuk log, ekspor, atau pesan error (M)
- [x] T4.8 Timeout 60 detik, tombol Batal, pemetaan error (jaringan, key salah, kuota, respons rusak) ke pesan ramah (M)
- [x] T4.9 Tes penyedia dengan server tiruan (M)

**Selesai bila**: "Uji koneksi" berhasil dengan key valid dan menampilkan error yang tepat untuk key salah dan tanpa internet.

---

## Fase 5. Generator (± 26 j)

- [x] T5.1 Tulis meta-prompt per tipe di `assets/meta_prompts/` (10 berkas: Auto, Standard, Research, Writing, Planning, Agent, Image, Video, Code, Automation) (M)
- [x] T5.2 `MetaPromptBuilder`: muat meta-prompt, sisipkan Memories dan ide dengan penanda data yang jelas (M)
- [x] T5.3 `ResponseParser`: JSON skema tetap; toleran terhadap code fence dan teks di sekitar; validasi field (M)
- [x] T5.4 Coba ulang sekali bila gagal parse; fallback teks mentah di satu kartu yang bisa diedit (M)
- [x] T5.5 Unit test parser: valid, field kurang, JSON rusak, ada fence, kosong (M)
- [x] T5.6 Layar Buat: `PromptInputCard`, `TypeMenu` (10 tipe + deskripsi), `ModeToggle`, tombol Buat (M)
- [x] T5.7 Pipeline Buat → Hasil dengan status streaming, kartu terisi bertahap, tombol Batal (M)
- [x] T5.8 Mode Template: minta variabel `{{...}}`; highlight; dialog pengisian sebelum salin (S)
- [x] T5.9 Auto: baca `detected_type` dan tampilkan tipe terpilih di hasil (S)
- [x] T5.10 Perhalus: `RefineBar`, chip saran, simpan `Revision`, Undo/Redo (M)
- [x] T5.11 Fallback "Buka Mode Manual" dari semua pesan error generator (M)
- [ ] T5.12 Uji mutu: 50 ide uji, nilai keterbacaan dan kepatuhan skema, iterasi meta-prompt; catat hasil (M)
- [x] T5.13 Integrasi test dengan `LlmProvider` palsu: Buat → Hasil → Salin (M)

**Selesai bila (Beta)**: ≥ 95% dari 50 ide uji menghasilkan enam bagian yang terparse; Perhalus dan Undo bekerja.

---

## Fase 6. Discover, Memories, Pencarian (± 22 j)

- [x] T6.1 Tulis `discover.json` minimal 40 item dengan peran dan kategori (Writing & Email, Planning, Research, Summarise, Karier, dst.) dalam Bahasa Indonesia, teks orisinal (M)
- [x] T6.2 Komponen `RoleChips`, `DiscoverCard`, filter dan pencarian Discover (M)
- [x] T6.3 Ketuk kartu mengisi kolom input dan tipe (M)
- [x] T6.4 Layar Memories: tambah, edit, hapus, sakelar aktif (S)
- [x] T6.5 Sakelar "Pakai memori" per prompt di layar Buat (S)
- [x] T6.6 Cari global: Library, Discover, Memories dengan hasil dikelompokkan (S)
- [ ] T6.7 Library: tab Semua/Favorit/Template, panel detail di layar lebar (S)
- [x] T6.8 Test: semua item Discover valid terhadap skema (M)

**Selesai bila**: memilih kartu Discover lalu Buat menghasilkan prompt; Memories aktif terlihat memengaruhi permintaan (diverifikasi lewat penyedia palsu).

---

## Fase 7. Polish (± 16 j)

- [x] T7.1 Beranda: latar gradasi, placeholder berganti, kartu Discover responsif (M)
- [ ] T7.2 Empty state dan pesan error ramah di semua layar (M)
- [ ] T7.3 Tema terang/gelap/sistem tersimpan (M)
- [x] T7.4 Shortcut Windows: `Ctrl+Enter`, `Ctrl+N`, `Ctrl+S`, `Ctrl+E`, `Ctrl+K`, `Ctrl+Z/Y`, `Esc` (S)
- [ ] T7.5 Audit aksesibilitas: kontras, Semantics, fokus, skala teks 200%, streaming ringkas untuk pembaca layar (M)
- [ ] T7.6 Hormati "kurangi animasi" sistem (S)
- [ ] T7.7 Ikon aplikasi dan splash Android dan Windows; nama dan identitas visual orisinal (M)
- [x] T7.8 Hapus semua data di Pengaturan (termasuk API key) dengan konfirmasi (M)

---

## Fase 8. Uji dan Rilis (± 16 j)

- [ ] T8.1 Daftar periksa manual 30 skenario di Windows 10/11 dan 2 versi Android (M)
- [ ] T8.2 Performa: cold start < 2 detik, hasil pertama < 3 detik, APK < 40 MB (M) — APK per-ABI 16-20 MB (lolos); cold start belum diukur di rilis
- [ ] T8.3 Uji pengguna ≥ 5 orang termasuk onboarding API key; catat waktu dan hambatan (S)
- [ ] T8.4 Perbaiki temuan prioritas tinggi (M)
- [ ] T8.5 Android: keystore, penandatanganan, build AAB/APK rilis (M)
- [ ] T8.6 Windows: build rilis dan installer (MSIX atau Inno Setup) (M)
- [x] T8.7 README (instalasi, build, cara mendapat API key, privasi) dan changelog (S)
- [ ] T8.8 Tag `v1.0.0` (M)

**Selesai bila**: installer Windows dan APK/AAB Android terpasang bersih dan lolos daftar periksa.

---

## Pasca-MVP (backlog)

- [ ] B1 Input suara (C)
- [ ] B2 Lampiran berkas sebagai konteks (C)
- [ ] B3 Banding dua versi hasil A/B (C)
- [ ] B4 Perkiraan token dan biaya (C)
- [ ] B5 Impor/ekspor Library JSON (C)
- [ ] B6 Lokalisasi Inggris (C)
- [ ] B7 Penyedia LLM tambahan (C)

---

## Ringkasan Estimasi

| Fase | Jam |
|---|---|
| 0 Persiapan | 4 |
| 1 Fondasi | 12 |
| 2 Inti domain | 10 |
| 3 Penyimpanan & Mode Manual | 20 |
| 4 Pengaturan & penyedia LLM | 18 |
| 5 Generator | 26 |
| 6 Discover, Memories, Cari | 22 |
| 7 Polish | 16 |
| 8 Uji & rilis | 16 |
| **Total** | **± 144 j** (± 9 minggu paruh waktu) |

## Milestone

1. **Alpha** (akhir Fase 3): Mode Manual, pratinjau, salin, ekspor, Library.
2. **Beta** (akhir Fase 5): Generator BYOK, Hasil, Perhalus.
3. **v1.0** (akhir Fase 8): Discover, Memories, Template, polish, uji, paket rilis.

## Definition of Done (setiap tugas)

- `flutter analyze` tanpa peringatan baru.
- Logika baru punya unit test; UI baru punya widget test bila bermakna.
- Diuji manual di Windows dan Android.
- Teks UI lewat lokalisasi; tidak ada API key atau isi prompt di log.
