// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Prompt Generator';

  @override
  String get navCreate => 'Buat';

  @override
  String get navLibrary => 'Library';

  @override
  String get navMemories => 'Memories';

  @override
  String get navSearch => 'Cari';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get recentLabel => 'TERAKHIR';

  @override
  String get newPrompt => 'Prompt baru';

  @override
  String get menu => 'Menu';

  @override
  String get createHeadline => 'Ubah ide asal jadi prompt hebat';

  @override
  String get createSub => 'Tulis satu kalimat, kami susun sisanya';

  @override
  String get createPlaceholder1 =>
      'Bantu saya menulis proposal bisnis untuk startup baru…';

  @override
  String get createPlaceholder2 => 'Ringkas artikel ini untuk pembaca awam…';

  @override
  String get createPlaceholder3 =>
      'Buat rencana belajar Flutter selama 30 hari…';

  @override
  String get build => 'Buat';

  @override
  String get modePrompt => 'Prompt';

  @override
  String get modeTemplate => 'Template';

  @override
  String get useMemories => 'Pakai memori';

  @override
  String get promptTypeLabel => 'Tipe';

  @override
  String get manualMode => 'Mode Manual';

  @override
  String get manualModeHint => 'Isi enam bagian sendiri, tanpa AI';

  @override
  String get quickMode => 'Mode Cepat';

  @override
  String get quickModeHint =>
      'Susun kerangka otomatis dari templat, tanpa AI dan tanpa internet';

  @override
  String get quickModeLabel => 'Mode Cepat (offline)';

  @override
  String get useQuick => 'Pakai Mode Cepat';

  @override
  String get typeAuto => 'Auto';

  @override
  String get typeAutoDesc => 'AI memilih tipe yang cocok';

  @override
  String get typeStandard => 'Standard';

  @override
  String get typeStandardDesc => 'Serba guna untuk tugas apa pun';

  @override
  String get typeResearch => 'Research';

  @override
  String get typeResearchDesc => 'Analisis, investigasi, ringkasan';

  @override
  String get typeWriting => 'Writing';

  @override
  String get typeWritingDesc => 'Blog, email, artikel';

  @override
  String get typePlanning => 'Planning';

  @override
  String get typePlanningDesc => 'Eksplorasi dan strategi';

  @override
  String get typeAgent => 'Agent';

  @override
  String get typeAgentDesc => 'Persona, asisten, custom GPT';

  @override
  String get typeImage => 'Image';

  @override
  String get typeImageDesc => 'Gambar dan visual';

  @override
  String get typeVideo => 'Video';

  @override
  String get typeVideoDesc => 'Klip dan adegan';

  @override
  String get typeCode => 'Code';

  @override
  String get typeCodeDesc => 'Pengembangan, debugging, refactor';

  @override
  String get typeAutomation => 'Automation';

  @override
  String get typeAutomationDesc => 'Alur Zapier, n8n, Make';

  @override
  String get sectionRole => 'Peran';

  @override
  String get sectionContext => 'Konteks';

  @override
  String get sectionTask => 'Tugas';

  @override
  String get sectionFormat => 'Format';

  @override
  String get sectionExamples => 'Contoh';

  @override
  String get sectionConstraints => 'Batasan';

  @override
  String get hintRole =>
      'Siapa yang harus diperankan AI? Contoh: \"Editor berita senior\"';

  @override
  String get hintContext => 'Latar belakang yang perlu AI ketahui';

  @override
  String get hintTask => 'Apa yang harus dikerjakan? (wajib)';

  @override
  String get hintFormat => 'Bentuk keluaran: panjang, struktur, gaya bahasa';

  @override
  String get hintExamples => 'Satu atau dua contoh masukan dan keluaran';

  @override
  String get hintConstraints => 'Hal yang harus dihindari atau dibatasi';

  @override
  String get sectionEmpty => 'Kosong';

  @override
  String get sectionAdd => 'Tambah';

  @override
  String get sectionEdit => 'Ubah';

  @override
  String get resultTitle => 'Hasil';

  @override
  String get previewTitle => 'Pratinjau';

  @override
  String get tabCards => 'Kartu';

  @override
  String get tabPreview => 'Pratinjau';

  @override
  String filledOf(int n, int total) {
    return '$n dari $total bagian terisi';
  }

  @override
  String characters(int n) {
    return '$n karakter';
  }

  @override
  String get copyPrompt => 'Salin prompt';

  @override
  String get copied => 'Prompt tersalin';

  @override
  String get copySection => 'Salin bagian';

  @override
  String get exportMd => 'Ekspor .md';

  @override
  String get exportTxt => 'Ekspor .txt';

  @override
  String get share => 'Bagikan';

  @override
  String exported(String path) {
    return 'Tersimpan: $path';
  }

  @override
  String get exportFailed => 'Gagal menyimpan berkas';

  @override
  String get savedIndicator => 'Tersimpan';

  @override
  String get favorite => 'Favorit';

  @override
  String get undo => 'Urungkan';

  @override
  String get redo => 'Ulangi';

  @override
  String get cancel => 'Batal';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get duplicate => 'Duplikat';

  @override
  String get open => 'Buka';

  @override
  String get edit => 'Ubah';

  @override
  String get retry => 'Coba lagi';

  @override
  String get titleLabel => 'Judul';

  @override
  String get untitled => 'Tanpa judul';

  @override
  String get emptyPromptHint => 'Prompt masih kosong';

  @override
  String get refineHint => 'Minta perubahan, mis. \"buat lebih singkat\"';

  @override
  String get refineShorter => 'Lebih singkat';

  @override
  String get refineExample => 'Tambah contoh';

  @override
  String get refineFormal => 'Lebih formal';

  @override
  String get refineShorterPrompt => 'Buat prompt ini lebih singkat dan padat';

  @override
  String get refineExamplePrompt => 'Tambahkan satu contoh yang jelas';

  @override
  String get refineFormalPrompt => 'Gunakan nada yang lebih formal';

  @override
  String get generating => 'Menyusun prompt…';

  @override
  String get stopGenerating => 'Hentikan';

  @override
  String detectedType(String type) {
    return 'Tipe terdeteksi: $type';
  }

  @override
  String get rawFallbackNote =>
      'Respons tidak berformat standar. Teks ditampilkan apa adanya, silakan edit.';

  @override
  String get varsTitle => 'Isi variabel';

  @override
  String get varsBody =>
      'Prompt ini punya variabel. Isi nilainya sebelum disalin.';

  @override
  String get varsSkip => 'Salin apa adanya';

  @override
  String get varsCopy => 'Salin';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryEmpty => 'Belum ada prompt. Mulai dari satu kalimat.';

  @override
  String get searchHint => 'Cari…';

  @override
  String get tabAll => 'Semua';

  @override
  String get tabFavorites => 'Favorit';

  @override
  String get tabTemplates => 'Template';

  @override
  String get deleted => 'Prompt dihapus';

  @override
  String get noResults => 'Tidak ada hasil';

  @override
  String get saveAsTemplate => 'Simpan sebagai template';

  @override
  String get templateSaved => 'Template disimpan';

  @override
  String get timeNow => 'baru saja';

  @override
  String timeMinutes(int n) {
    return '$n menit lalu';
  }

  @override
  String timeHours(int n) {
    return '$n jam lalu';
  }

  @override
  String timeDays(int n) {
    return '$n hari lalu';
  }

  @override
  String get discoverTitle => 'Discover';

  @override
  String get discoverSub =>
      'Prompt siap pakai untuk berbagai peran. Pilih satu lalu sesuaikan.';

  @override
  String get discoverAll => 'Semua';

  @override
  String get memoriesTitle => 'Memories';

  @override
  String get memoriesHint =>
      'Memori disertakan saat menyusun prompt dan dikirim ke penyedia LLM Anda.';

  @override
  String get memoriesEmpty => 'Belum ada memori.';

  @override
  String get memoriesAdd => 'Tambah memori';

  @override
  String get memoryPlaceholder =>
      'Contoh: Saya mahasiswa teknik, suka penjelasan singkat dengan contoh';

  @override
  String get memoryEnabled => 'Aktif';

  @override
  String get searchTitle => 'Cari';

  @override
  String get searchGroupLibrary => 'Library';

  @override
  String get searchGroupDiscover => 'Discover';

  @override
  String get searchGroupMemories => 'Memories';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsProvider => 'Penyedia LLM';

  @override
  String get providerAnthropic => 'Anthropic';

  @override
  String get providerOpenAi => 'Kompatibel OpenAI';

  @override
  String get settingsBaseUrl => 'Base URL';

  @override
  String get settingsApiKey => 'API key';

  @override
  String get settingsApiKeyHint => 'Disimpan aman di perangkat ini';

  @override
  String get settingsApiKeySaved => 'API key tersimpan';

  @override
  String get settingsApiKeyNone => 'Belum ada API key';

  @override
  String get settingsApiKeyRemove => 'Hapus key';

  @override
  String get settingsApiKeyShow => 'Tampilkan atau sembunyikan';

  @override
  String get settingsModelHint => 'ID model, mis. claude-sonnet-5-5';

  @override
  String get settingsModel => 'Model';

  @override
  String get settingsTest => 'Uji koneksi';

  @override
  String get settingsTesting => 'Menguji…';

  @override
  String get settingsTestOk => 'Koneksi berhasil';

  @override
  String settingsTestFail(String reason) {
    return 'Koneksi gagal: $reason';
  }

  @override
  String get settingsPrivacy => 'Privasi';

  @override
  String get settingsPrivacyBody =>
      'Aplikasi tidak punya server dan tidak melacak Anda. Ide dan memori hanya dikirim ke penyedia LLM pilihan Anda saat menekan Buat atau Perhalus. API key disimpan di penyimpanan aman perangkat.';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Ikuti sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get settingsDeleteAll => 'Hapus semua data';

  @override
  String get settingsDeleteAllBody =>
      'Semua prompt, memori, pengaturan, dan API key akan dihapus. Tindakan ini tidak bisa dibatalkan.';

  @override
  String get settingsDeleteAllDone => 'Semua data dihapus';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String settingsVersion(String v) {
    return 'Versi $v';
  }

  @override
  String get privacyNoticeTitle => 'Sebelum mulai';

  @override
  String get privacyNotice =>
      'Ide dan memori Anda dikirim ke penyedia LLM pilihan Anda saat menekan Buat. Lanjutkan?';

  @override
  String get privacyContinue => 'Lanjutkan';

  @override
  String get needKeyTitle => 'API key belum diatur';

  @override
  String get needKeyBody =>
      'Untuk menyusun prompt dengan AI, masukkan API key penyedia LLM Anda di Pengaturan. Atau pakai Mode Cepat (kerangka otomatis, offline) atau Mode Manual, keduanya tanpa AI.';

  @override
  String get openSettings => 'Buka Pengaturan';

  @override
  String get useManual => 'Pakai Mode Manual';

  @override
  String get errNetwork => 'Tidak ada koneksi internet.';

  @override
  String get errKey =>
      'API key salah atau tidak berhak. Periksa di Pengaturan.';

  @override
  String get errQuota =>
      'Kuota atau batas permintaan tercapai. Coba lagi nanti.';

  @override
  String get errTimeout => 'Permintaan terlalu lama. Coba lagi.';

  @override
  String get errInvalid => 'Respons tidak bisa dibaca.';

  @override
  String get errGeneric => 'Terjadi kesalahan saat menyusun prompt.';

  @override
  String get emptyIdea => 'Tulis ide dulu';
}
