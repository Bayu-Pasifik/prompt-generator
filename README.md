# Prompt Generator

Aplikasi Flutter (Android dan Windows) yang mengubah satu kalimat ide menjadi prompt terstruktur dengan enam bagian: Peran, Konteks, Tugas, Format, Contoh, dan Batasan. Antarmukanya terinspirasi pola promptcowboy.ai: satu kotak input, pemilih tipe (Auto, Standard, Research, Writing, Planning, Agent, Image, Video, Code, Automation), mode Prompt/Template, Discover, Library, Memories, dan Cari.

Dokumen perencanaan: [PRD.md](PRD.md), [DESIGN.md](DESIGN.md), [TASK.md](TASK.md).

## Menjalankan

```bash
flutter pub get
flutter gen-l10n
flutter run -d windows      # atau -d <id emulator Android>
flutter test
```

Prasyarat Windows: Flutter stabil dan Visual Studio dengan workload "Desktop development with C++". Paket `flutter_secure_storage_windows` di-vendor di `third_party/` tanpa kode native C++ sehingga ATL tidak diperlukan.

## API key (BYOK)

**Tanpa key:** pilih **Mode Cepat** (ikon petir) di halaman Buat. Kerangka enam bagian disusun offline dari templat per tipe, tanpa AI dan tanpa internet. Hasilnya panduan siap edit, bukan tulisan pintar. **Mode Manual** juga tetap tersedia.

Untuk hasil AI, aplikasi memakai key Anda sendiri. Buka Pengaturan, pilih penyedia (Anthropic atau endpoint kompatibel OpenAI), tempel key, pilih model, lalu "Uji koneksi". Key disimpan di secure storage perangkat dan hanya dikirim ke penyedia yang Anda pilih. Tanpa key, Mode Manual tetap bisa dipakai penuh.

## Privasi

Ide dan Memories yang aktif dikirim ke penyedia LLM pilihan Anda saat membuat prompt. Tidak ada server perantara, analitik, atau telemetri. Data Library dan Memories tersimpan lokal; "Hapus semua data" di Pengaturan menghapusnya termasuk API key.

## Pintasan (Windows)

Ctrl+N prompt baru, Ctrl+K atau Ctrl+F cari, Ctrl+S simpan, Ctrl+E ekspor .md, Ctrl+Enter salin, Ctrl+Z/Y urungkan/ulangi revisi, Esc hentikan pembuatan.

## Status

Fase 0–6 selesai dan diuji (51+ tes, uji manual di emulator Android dan Windows). Belum diverifikasi: streaming dengan API key sungguhan dan uji mutu 50 ide (T5.12). Sisa pekerjaan rilis ada di TASK.md.
