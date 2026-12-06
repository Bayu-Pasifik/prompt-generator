# Design: Prompt Generator

Versi 2.0. Rujukan kebutuhan: `PRD.md`. Urutan kerja: `TASK.md`.

> Nama paket dan versi adalah pilihan awal. Verifikasi dukungan Windows + Android dan versi terbaru di pub.dev sebelum dipasang. Detail API penyedia LLM harus dicek ke dokumentasi resminya saat implementasi.

---

## Bagian A. Desain Teknis

### A1. Prinsip

- Satu basis kode Flutter; logika bisnis di Dart murni tanpa dependensi UI.
- Arsitektur berlapis per fitur: `presentation` → `domain` → `data`.
- Tanpa backend: aplikasi memanggil penyedia LLM langsung memakai API key pengguna (BYOK).
- Semua yang tidak butuh LLM berjalan offline.
- Penyedia LLM di balik satu interface agar mudah ditambah.

### A2. Stack

| Kebutuhan | Pilihan awal |
|---|---|
| UI | Flutter + Material 3 |
| State | Riverpod |
| Navigasi | go_router |
| Database | drift (SQLite) |
| HTTP | dio atau `http` |
| Penyimpanan rahasia | flutter_secure_storage (cek dukungan Windows) |
| Pengaturan | shared_preferences |
| Berkas/ekspor | file_selector, share_plus |
| Lokalisasi | `flutter_localizations` + ARB |
| Pengujian | flutter_test, mocktail |

### A3. Struktur Folder

```
lib/
├─ main.dart
├─ app.dart
├─ core/
│  ├─ theme/
│  ├─ layout/              # breakpoint, AppShell (sidebar/drawer)
│  ├─ router/
│  └─ utils/
├─ features/
│  ├─ create/              # layar Buat: input, tipe, mode
│  │  ├─ domain/           # PromptType, GenerationRequest
│  │  └─ presentation/
│  ├─ result/              # enam kartu, Perhalus, salin/ekspor
│  ├─ generator/
│  │  ├─ domain/           # LlmProvider, MetaPromptBuilder, ResponseParser
│  │  └─ data/             # AnthropicProvider, OpenAiCompatProvider
│  ├─ manual/              # Mode Manual (form enam bagian + pratinjau)
│  ├─ library/             # PromptRepository, daftar, cari
│  ├─ discover/            # katalog aset + filter
│  ├─ memories/
│  ├─ export/
│  └─ settings/            # penyedia, API key, tema, privasi
├─ l10n/
└─ assets/
   ├─ discover/            # discover.json
   └─ meta_prompts/        # satu berkas per tipe prompt
```

### A4. Domain Inti

```dart
enum PromptType {
  auto, standard, research, writing, planning,
  agent, image, video, code, automation,
}

class PromptSections {
  final String role, context, task, format, examples, constraints;
  const PromptSections({
    this.role = '', this.context = '', this.task = '',
    this.format = '', this.examples = '', this.constraints = '',
  });
}

class GenerationRequest {
  final String idea;
  final PromptType type;
  final bool asTemplate;            // true: sisipkan {{variabel}}
  final List<String> memories;      // hanya yang aktif
  final PromptSections? current;    // diisi saat Perhalus
  final String? refineInstruction;
}

abstract class LlmProvider {
  Stream<String> generate(String system, String user, {required String model});
  Future<bool> testConnection(String model);
}

class PromptAssembler {
  // Urutan tetap; bagian kosong dilewati; hasil Markdown.
  String assemble(PromptSections s);
}
```

### A5. Pipeline Generate

```
Ide + tipe + mode + Memories aktif
   ↓ MetaPromptBuilder (muat meta_prompts/<tipe>.md, sisipkan Memories)
   ↓ LlmProvider.generate (streaming)
   ↓ ResponseParser (JSON skema tetap → PromptSections)
   ↓ gagal parse? coba ulang 1×, lalu tampilkan teks mentah di satu kartu
   ↓ HasilController → enam kartu → PromptAssembler → prompt final
```

**Skema keluaran yang diminta dari LLM**

```json
{
  "title": "string",
  "detected_type": "writing",
  "role": "string",
  "context": "string",
  "task": "string",
  "format": "string",
  "examples": "string",
  "constraints": "string"
}
```

**Kerangka meta-prompt (per tipe)**

```
Kamu adalah ahli penyusun prompt untuk tipe: {tipe}.
Ubah ide pengguna menjadi prompt yang efektif dengan enam bagian:
peran, konteks, tugas, format, contoh, batasan.
Aturan:
- Tulis dalam bahasa yang sama dengan ide pengguna.
- Jangan mengarang fakta tentang pengguna; bila perlu data tambahan, jadikan variabel {{nama}} (hanya pada mode template).
- Bagian yang tidak relevan boleh dikosongkan.
- Keluaran HANYA JSON sesuai skema.
Preferensi pengguna (Memories): {memories}
Ide pengguna: {ide}
```

**Perhalus**: kirim `PromptSections` saat ini + instruksi ("buat lebih singkat"), minta JSON skema sama; simpan satu baris `Revision` sebelum menimpa agar bisa Undo.

Penanganan injeksi: ide pengguna ditempatkan sebagai data di dalam penanda yang jelas pada meta-prompt; keluaran hanya diperlakukan sebagai teks yang ditampilkan, tidak pernah dieksekusi.

### A6. Skema Database (drift)

| `prompts` | Tipe |
|---|---|
| id | integer PK |
| title, idea | text |
| type | text |
| mode | text (`prompt`/`template`) |
| role, context, task, format, examples, constraints | text default '' |
| model | text nullable |
| is_favorite | bool default false |
| created_at, updated_at | datetime |

| `revisions` | Tipe |
|---|---|
| id | integer PK |
| prompt_id | FK → prompts |
| instruction | text |
| snapshot_json | text |
| created_at | datetime |

| `memories` | Tipe |
|---|---|
| id | integer PK |
| text | text |
| is_enabled | bool default true |
| created_at | datetime |

Indeks: `prompts(updated_at DESC)`, `prompts(is_favorite)`. Discover disimpan sebagai aset JSON, bukan di database. API key tidak pernah masuk database.

### A7. Aliran State

```
CreateController: idea, type, mode
   → generate() → GenerationState (idle | streaming | success | error)
   → ResultController: PromptSections + riwayat Revision
   → previewProvider (assemble) → PreviewPanel
   → Simpan otomatis ke Library saat sukses
```

### A8. Perilaku per Platform

| Hal | Android | Windows |
|---|---|---|
| Navigasi | Drawer + bottom bar (Buat, Library, Cari) | Sidebar tetap (Buat Baru, Library, Memories, Cari, Recent) |
| Layar Hasil | satu kolom, tab Kartu / Pratinjau | dua panel: kartu kiri, pratinjau kanan |
| Ekspor | Share sheet | Dialog "Simpan sebagai" |
| Input | sentuh | mouse, hover, shortcut |
| Jendela | n/a | minimum 900×600 |

### A9. Error dan Keamanan

| Kasus | Perilaku |
|---|---|
| Tanpa internet | Pesan jelas, tombol "Coba lagi" dan "Buka Mode Manual" |
| API key salah/kedaluwarsa | Arahkan ke Pengaturan dengan kolom key terfokus |
| Kuota/rate limit | Pesan dan saran menunggu; ide tetap di kolom |
| Respons tidak valid | Coba ulang 1×, lalu tampilkan teks mentah yang bisa diedit |
| Timeout | Batas 60 detik, tombol batal selalu ada |

Keamanan: API key hanya di secure storage; tidak ada di log, ekspor, atau pesan error. Pemberitahuan privasi tampil sebelum generate pertama dan bisa dibaca ulang di Pengaturan. Log debug tidak mencetak ide atau isi prompt.

### A10. Pengujian

| Level | Cakupan |
|---|---|
| Unit | `PromptAssembler`, `ResponseParser` (JSON valid, kurang field, teks di luar JSON, kode fence), `MetaPromptBuilder`, parser variabel, repository (DB in-memory) |
| Widget | Layar Buat, Hasil (dua lebar layar), dialog variabel, status error |
| Integrasi | `LlmProvider` palsu mengembalikan JSON tetap; alur Buat → Hasil → Salin |
| Manual | 50 ide uji per tipe untuk menilai mutu prompt; daftar periksa Windows + Android |

---

## Bagian B. Desain UI/UX

### B1. Prinsip

1. **Satu kolom, satu niat**: layar Buat hanya berisi satu kolom input besar.
2. **Terstruktur setelahnya**: kompleksitas enam bagian baru muncul di hasil.
3. **Mulai dari mana saja**: ide sendiri, kartu Discover, atau template.
4. **Adaptif**: tiap platform punya tata letak sendiri.

### B2. Sistem Visual

Gaya: terang, lapang, tipografi besar, aksen hangat. Identitas visual milik sendiri, tidak meniru aset produk acuan.

| Peran | Terang | Gelap |
|---|---|---|
| Primary | `#C2410C` (oranye terbakar) | `#FDBA74` |
| Surface | `#FFFBF7` | `#17130F` |
| Kartu | `#FFFFFF` | `#211B16` |
| Garis | `#EADFD3` | `#3A3027` |
| On surface | `#1F1A15` | `#EFE8DF` |
| Sukses | `#16A34A` | `#4ADE80` |
| Error | `#DC2626` | `#F87171` |

Latar layar Buat: gradasi lembut hangat di bagian bawah (statis; tanpa animasi berat).

**Tipografi**: Inter (UI), judul hero 40/500 di Windows dan 28/500 di Android; JetBrains Mono untuk pratinjau prompt.

**Jarak**: skala 4 dp. Radius: kartu 16, input 20, chip 999, tombol 12. Elevasi minimal; pemisah lewat garis 1 dp.

**Ikon enam bagian** (hanya ikon dan label, bukan warna saja): Peran `person`, Konteks `info`, Tugas `checklist`, Format `view_list`, Contoh `lightbulb`, Batasan `block`.

### B3. Breakpoint

| Lebar | Mode | Navigasi |
|---|---|---|
| < 600 dp | Compact | Drawer + bottom bar |
| 600–900 dp | Medium | NavigationRail |
| ≥ 900 dp | Expanded | Sidebar tetap 240 dp |

### B4. Peta Layar

```
Buat (beranda) ── Hasil ── (Perhalus, Salin, Ekspor)
   │                 └── Mode Manual (opsional)
   ├─ Discover (bagian bawah layar Buat) 
Library ── detail prompt (buka di Hasil)
Memories
Cari
Pengaturan (penyedia & API key, tema, privasi, tentang)
Dialog: Isi Variabel, Konfirmasi Hapus, Onboarding API key
```

### B5. Layar Utama

#### Buat (beranda)

Windows:
```
┌──────────┬─────────────────────────────────────────────────┐
│ Prompt   │       Ubah ide asal jadi prompt hebat           │
│ Generator│       Tulis satu kalimat, kami susun sisanya    │
│          │  ┌───────────────────────────────────────────┐  │
│ + Baru   │  │ Bantu saya menulis proposal bisnis...     │  │
│ Library  │  │                                           │  │
│ Memories │  │ [Tipe: Auto ▾]           [Model ▾]  [ ➤ ] │  │
│ Cari     │  └───────────────────────────────────────────┘  │
│          │             [ Prompt ]  [ Template ]            │
│ RECENT   │                                                 │
│ · Email… │   Discover                      [🔍 Cari...]    │
│ · Kode…  │   [Umum][Penjualan][Marketing][Engineering]...  │
│          │   Writing & Email                               │
│ ⚙ Setelan│   ┌──────────┐ ┌──────────┐ ┌──────────┐        │
│          │   │Email prof│ │Poles draf│ │Tindak lan│        │
└──────────┴───┴──────────┴─┴──────────┴─┴──────────┴────────┘
```

Android:
```
┌──────────────────────────┐
│ ☰  Prompt Generator      │
│   Ubah ide asal jadi     │
│   prompt hebat           │
│ ┌──────────────────────┐ │
│ │ Tulis ide kamu...    │ │
│ │ [Auto ▾]        [ ➤ ]│ │
│ └──────────────────────┘ │
│  ( Prompt )  ( Template )│
│  Discover  [Umum][Sales]…│
│  ┌────────────────────┐  │
│  │ Email profesional  │  │
│  └────────────────────┘  │
├──────────────────────────┤
│  Buat   Library   Cari   │
└──────────────────────────┘
```

Perilaku:
- Teks placeholder berganti contoh ide secara berkala.
- Pemilih tipe: menu berisi 10 tipe, masing-masing dengan deskripsi satu baris (Writing: "Blog, email, artikel"; Code: "Pengembangan, debugging, refactor"; dst.).
- Tombol ➤ aktif bila input tidak kosong; `Ctrl+Enter` di Windows.
- Bila belum ada API key: tombol tetap aktif, tetapi memicu dialog onboarding (tempel key, uji koneksi) atau pilihan "Pakai Mode Manual".
- Ketuk kartu Discover: mengisi kolom input (dan tipe), tidak langsung generate.

#### Hasil

Windows (dua panel):
```
┌──────────┬────────────────────────────┬─────────────────────┐
│ sidebar  │ Proposal bisnis startup    │ Pratinjau           │
│          │ Tipe: Writing  [Simpan ★]  │ # Peran             │
│          │ ┌────────────────────────┐ │ Kamu adalah ...     │
│          │ │👤 Peran            ✎  │ │ # Konteks ...       │
│          │ │ Kamu adalah ...        │ │ # Tugas ...         │
│          │ └────────────────────────┘ │ ...                 │
│          │ (Konteks, Tugas, Format,   │                     │
│          │  Contoh, Batasan)          │ [Salin] [.md] [.txt]│
│          │ ┌────────────────────────┐ │                     │
│          │ │ Perhalus: "buat lebih  │ │                     │
│          │ │ singkat…"          [➤] │ │                     │
│          │ └────────────────────────┘ │                     │
└──────────┴────────────────────────────┴─────────────────────┘
```

Android: satu kolom dengan tab **Kartu / Pratinjau**, FAB "Salin", kotak Perhalus menempel di bawah.

Perilaku:
- Saat streaming, kartu terisi bertahap dengan indikator; tombol Batal terlihat.
- Tiap kartu bisa diedit langsung; kartu kosong tampil redup dengan tombol "+ Tambah".
- Perhalus menyimpan versi sebelumnya; tombol Undo/Redo di header.
- Dalam mode Template, variabel `{{...}}` di-highlight; "Salin" membuka dialog variabel.
- Prompt otomatis tersimpan ke Library; indikator "Tersimpan".

#### Library
- Daftar dengan judul, tipe (chip), cuplikan, waktu relatif, bintang.
- Tab: Semua, Favorit, Template.
- Android: geser untuk hapus (Undo di SnackBar). Windows: hover + klik kanan.
- Layar lebar: panel detail di kanan.

#### Memories
- Daftar catatan dengan sakelar aktif; tombol "Tambah memori".
- Contoh placeholder: "Saya mahasiswa teknik, suka penjelasan singkat dengan contoh".
- Teks bantu: "Memori disertakan saat menyusun prompt dan dikirim ke penyedia LLM Anda."

#### Cari
- Satu kolom pencarian; hasil dikelompokkan: Library, Discover, Memories.

#### Pengaturan
- Penyedia LLM: pilihan penyedia, kolom API key (tersamarkan), pilih model, tombol "Uji koneksi".
- Privasi: penjelasan data apa dikirim ke mana.
- Tema, hapus semua data (dengan konfirmasi), versi.

#### Mode Manual
Form enam kartu dengan pratinjau langsung (desain v1), dibuka dari menu "⋮" di layar Buat atau dari pesan error.

### B6. Komponen Kunci

| Komponen | Spesifikasi |
|---|---|
| PromptInputCard | Input multibaris tumbuh 3–10 baris, radius 20, baris bawah berisi pemilih tipe, pemilih model, tombol kirim |
| TypeMenu | 10 baris, nama tebal + deskripsi abu; centang pada pilihan; opsi "Auto" dengan ikon acak |
| ModeToggle | Segmented dua opsi: Prompt / Template |
| DiscoverCard | Judul, deskripsi satu baris, chip kategori; tinggi seragam |
| RoleChips | Baris chip yang bisa digulir horizontal; satu terpilih |
| SectionCard | Ikon + judul, isi bisa diedit, tombol salin per bagian, status kosong |
| RefineBar | Input satu baris, saran cepat (chip): "Lebih singkat", "Tambah contoh", "Lebih formal" |
| PreviewPanel | Mono, seleksi teks, hitung karakter |
| StreamingIndicator | Titik berdenyut pada kartu yang sedang diisi |
| EmptyState | Satu kalimat dan satu aksi |

### B7. Interaksi dan Umpan Balik

- Tersalin: ikon berubah jadi centang 1,5 detik + SnackBar "Prompt tersalin".
- Aksi destruktif memakai Undo, kecuali "Hapus semua data".
- Transisi 150–200 ms; hormati "kurangi animasi" sistem.
- Pesan error ramah, menyebut tindakan berikutnya, tanpa menampilkan API key atau isi respons mentah.

### B8. Shortcut Keyboard (Windows)

| Pintasan | Aksi |
|---|---|
| `Ctrl+Enter` | Buat (di layar Buat) / Salin (di layar Hasil) |
| `Ctrl+N` | Prompt baru |
| `Ctrl+S` | Simpan / favorit |
| `Ctrl+E` | Ekspor `.md` |
| `Ctrl+K` atau `Ctrl+F` | Fokus ke Cari |
| `Ctrl+Z` / `Ctrl+Y` | Undo / Redo revisi |
| `Esc` | Batalkan generate |

### B9. Aksesibilitas

- Kontras teks minimal 4,5:1 di kedua tema; fokus keyboard terlihat (outline 2 dp).
- Target sentuh ≥ 48 dp; semua ikon-tombol punya `Semantics` dan tooltip.
- Status streaming diumumkan ke pembaca layar secara ringkas, bukan per token.
- Skala teks sistem hingga 200% tidak memotong konten.

### B10. Teks Antarmuka (contoh)

| Kunci | Teks |
|---|---|
| create.headline | Ubah ide asal jadi prompt hebat |
| create.sub | Tulis satu kalimat, kami susun sisanya |
| create.placeholder | Bantu saya menulis proposal bisnis untuk startup baru… |
| create.mode.prompt | Prompt |
| create.mode.template | Template |
| type.writing | Writing — Blog, email, artikel |
| type.research | Research — Analisis, investigasi, ringkasan |
| type.planning | Planning — Eksplorasi dan strategi |
| type.agent | Agent — Persona, asisten, custom GPT |
| type.image | Image — Gambar dan visual |
| type.video | Video — Klip dan adegan |
| type.code | Code — Pengembangan, debugging, refactor |
| type.automation | Automation — Alur Zapier, n8n, Make |
| result.refine.hint | Minta perubahan, mis. "buat lebih singkat" |
| privacy.notice | Ide dan memori Anda dikirim ke penyedia LLM pilihan Anda saat menekan Buat. |
| toast.copied | Prompt tersalin |
| empty.library | Belum ada prompt. Mulai dari satu kalimat. |
