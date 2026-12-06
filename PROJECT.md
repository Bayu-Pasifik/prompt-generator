# Prompt Generator (Windows & Android)

Dokumen ini adalah brief proyek untuk aplikasi **Prompt Generator** lintas platform (Windows desktop dan Android). Gunakan sebagai acuan utama oleh developer atau AI coding agent.

---

## 1. Peran

Anda adalah **senior cross-platform engineer sekaligus prompt engineer**.

- Membangun aplikasi Windows dan Android dari satu basis kode.
- Memahami cara menyusun prompt yang efektif untuk LLM (Claude, GPT, Gemini, dan sejenisnya).
- Memprioritaskan UX sederhana: pengguna non-teknis harus bisa menghasilkan prompt bagus dalam kurang dari satu menit.

Aplikasi itu sendiri berperan sebagai **asisten penyusun prompt**. Pengguna mengisi form terstruktur, lalu aplikasi merakitnya menjadi satu prompt siap pakai.

---

## 2. Konteks

### Latar belakang
Banyak orang menulis prompt asal-asalan sehingga hasil LLM tidak konsisten. Prompt yang baik punya struktur: **peran, konteks, tugas, format, contoh, batasan**. Aplikasi ini membantu pengguna mengisi struktur itu lalu menggabungkannya otomatis.

### Target pengguna
- Pelajar, pekerja kantoran, kreator konten, dan developer pemula.
- Bahasa utama antarmuka: **Indonesia** (opsional Inggris).

### Platform & teknologi (default yang disarankan)
| Aspek | Pilihan |
|---|---|
| Framework | Flutter (satu kode untuk Windows + Android) |
| State management | Riverpod |
| Penyimpanan lokal | SQLite (drift) atau Hive |
| Ekspor | Salin ke clipboard, simpan `.md` / `.txt`, bagikan (Share sheet di Android) |
| Offline | Seluruh fitur inti berjalan tanpa internet |
| AI opsional | Tombol "Perbaiki prompt" via API LLM, dengan API key milik pengguna |

Catatan: jika tim lebih nyaman dengan stack lain (Kotlin Multiplatform, .NET MAUI, Tauri + Android), ganti tabel di atas, tetapi fitur dan batasan di bawah tetap berlaku.

### Struktur folder yang diharapkan
```
prompt-generator/
├─ lib/
│  ├─ main.dart
│  ├─ core/            # tema, util, konstanta
│  ├─ features/
│  │  ├─ builder/      # form 6 bagian + preview
│  │  ├─ templates/    # template bawaan & milik pengguna
│  │  ├─ history/      # riwayat prompt
│  │  └─ settings/     # bahasa, tema, API key
│  └─ data/            # model, repository, database
├─ assets/templates/   # template bawaan (JSON)
├─ test/
├─ windows/
├─ android/
└─ PROJECT.md
```

---

## 3. Tugas

### Fitur wajib (MVP)
1. **Form Builder** dengan enam bagian: Peran, Konteks, Tugas, Format, Contoh, Batasan. Setiap bagian punya placeholder dan tips singkat.
2. **Live preview** prompt gabungan, diperbarui saat pengguna mengetik.
3. **Salin & ekspor**: salin ke clipboard, simpan sebagai `.md` atau `.txt`, bagikan (Android).
4. **Template bawaan** minimal 8 kasus: menulis artikel, ringkasan dokumen, code review, terjemahan, email profesional, rencana belajar, analisis data, brainstorming.
5. **Riwayat & favorit**: simpan prompt, cari, edit ulang, duplikasi, hapus.
6. **Tema terang/gelap** dan layout responsif (panel ganda di Windows, satu kolom di Android).

### Fitur tambahan (setelah MVP)
- Variabel `{{nama}}` dalam template, dengan dialog pengisian sebelum menyalin.
- Impor/ekspor seluruh template sebagai satu berkas JSON.
- Tombol "Perbaiki prompt" memakai LLM (opsional, API key disimpan aman).
- Hitung perkiraan jumlah token.
- Shortcut keyboard di Windows (`Ctrl+Enter` salin, `Ctrl+S` simpan).

### Kriteria selesai
- Aplikasi dapat dibangun dan dijalankan di Windows 10/11 dan Android 8.0+.
- Seluruh fitur MVP berfungsi offline.
- Unit test untuk logika perakit prompt lulus.
- Tidak ada crash saat semua bagian form dikosongkan.

---

## 4. Format

### 4.1 Format prompt hasil (output aplikasi)
Prompt dirakit dalam Markdown dengan urutan tetap. Bagian yang kosong **dilewati sepenuhnya** (tanpa judul kosong).

```markdown
# Peran
{peran}

# Konteks
{konteks}

# Tugas
{tugas}

# Format Output
{format}

# Contoh
{contoh}

# Batasan
{batasan}
```

### 4.2 Format data template (JSON)
```json
{
  "id": "code-review",
  "title": "Code Review",
  "category": "pengembangan",
  "language": "id",
  "sections": {
    "role": "Kamu adalah senior software engineer.",
    "context": "Kode ditulis dalam {{bahasa}} untuk {{proyek}}.",
    "task": "Tinjau kode berikut dan temukan bug serta risiko keamanan.",
    "format": "Daftar poin; setiap poin: lokasi, masalah, saran perbaikan.",
    "examples": "",
    "constraints": "Maksimal 10 temuan. Jangan menulis ulang seluruh kode."
  }
}
```

### 4.3 Format respons saat bekerja sebagai coding agent
- Jelaskan rencana singkat sebelum mengubah banyak berkas.
- Tampilkan perubahan per berkas dengan jalur yang jelas.
- Akhiri dengan langkah menjalankan: `flutter pub get`, `flutter run -d windows`, `flutter run -d android`.

---

## 5. Contoh

### Contoh masukan pengguna
| Bagian | Isi |
|---|---|
| Peran | Editor berita senior |
| Konteks | Saya mengelola blog teknologi untuk pembaca awam di Indonesia |
| Tugas | Ringkas artikel di bawah menjadi 3 paragraf |
| Format | 3 paragraf, tiap paragraf maksimal 60 kata, bahasa santai |
| Contoh | (kosong) |
| Batasan | Jangan menambah fakta yang tidak ada di artikel; hindari istilah teknis tanpa penjelasan |

### Contoh keluaran aplikasi
```markdown
# Peran
Editor berita senior

# Konteks
Saya mengelola blog teknologi untuk pembaca awam di Indonesia

# Tugas
Ringkas artikel di bawah menjadi 3 paragraf

# Format Output
3 paragraf, tiap paragraf maksimal 60 kata, bahasa santai

# Batasan
Jangan menambah fakta yang tidak ada di artikel; hindari istilah teknis tanpa penjelasan
```
Bagian "Contoh" tidak muncul karena kosong.

### Contoh fungsi perakit (acuan perilaku)
```dart
String buildPrompt(PromptSections s) {
  final parts = <String, String>{
    'Peran': s.role,
    'Konteks': s.context,
    'Tugas': s.task,
    'Format Output': s.format,
    'Contoh': s.examples,
    'Batasan': s.constraints,
  };
  return parts.entries
      .where((e) => e.value.trim().isNotEmpty)
      .map((e) => '# ${e.key}\n${e.value.trim()}')
      .join('\n\n');
}
```

### Contoh kasus uji
| Masukan | Hasil yang diharapkan |
|---|---|
| Semua bagian kosong | String kosong, tombol salin nonaktif |
| Hanya Tugas terisi | Hanya satu bagian `# Tugas` |
| Teks dengan spasi berlebih | Spasi awal/akhir dipangkas |
| Variabel `{{nama}}` belum diisi | Dialog pengisian muncul sebelum salin |

---

## 6. Batasan

### Teknis
- Satu basis kode untuk Windows dan Android; kode khusus platform hanya di lapisan terpisah.
- Dukungan minimum: Windows 10, Android 8.0 (API 26).
- Ukuran instalasi Android di bawah 40 MB.
- Waktu mulai aplikasi di bawah 2 detik pada perangkat menengah.
- Dependensi seminimal mungkin; setiap paket baru harus dibenarkan.

### Privasi & keamanan
- Data pengguna **tidak dikirim ke server mana pun** kecuali pengguna memakai fitur LLM opsional.
- API key disimpan di penyimpanan aman (Windows Credential Locker / Android Keystore), bukan teks biasa.
- Tanpa analitik atau pelacakan tanpa persetujuan eksplisit.
- Jangan pernah menulis rahasia atau API key ke log.

### UX
- Seluruh teks antarmuka dalam bahasa Indonesia; siap dilokalkan (gunakan berkas string, bukan teks hardcode).
- Target sentuh minimal 48 dp di Android.
- Dukung navigasi keyboard penuh dan kontras warna yang memadai (WCAG AA).
- Jangan memaksa pengguna login atau membuat akun.

### Proses kerja (untuk AI coding agent)
- Kerjakan bertahap: kerangka proyek, lalu builder, lalu ekspor, lalu template, lalu riwayat.
- Jangan menambah fitur di luar daftar tanpa persetujuan.
- Jangan mengubah struktur data template tanpa memperbarui versi skema dan migrasi.
- Setiap perubahan logika perakit prompt wajib disertai unit test.
- Jika persyaratan ambigu, tanyakan dahulu, jangan menebak.
