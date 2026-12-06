import '../../builder/domain/prompt_sections.dart';
import '../../create/domain/prompt_type.dart';

/// Hasil Mode Cepat: kerangka enam bagian tanpa LLM.
class QuickResult {
  const QuickResult({required this.sections, required this.type});

  final PromptSections sections;
  final PromptType type;
}

/// Menyusun kerangka prompt secara offline dari ide dan tipe, memakai templat
/// per tipe. Tidak memahami isi ide; ide dimasukkan apa adanya ke bagian Tugas
/// dan Konteks, bagian lain berupa panduan siap edit.
class QuickPromptBuilder {
  const QuickPromptBuilder();

  static const _keywords = <PromptType, List<String>>{
    PromptType.image: [
      'gambar',
      'ilustrasi',
      'foto',
      'logo',
      'poster',
      'lukisan',
      'wallpaper',
    ],
    PromptType.video: [
      'video',
      'animasi',
      'klip',
      'reels',
      'tiktok',
      'storyboard',
      'shorts',
    ],
    PromptType.code: [
      'kode',
      'coding',
      'program',
      'fungsi',
      'bug',
      'script',
      'skrip',
      'api',
      'sql',
      'python',
      'javascript',
      'flutter',
      'aplikasi',
      'website',
    ],
    PromptType.automation: [
      'otomatis',
      'otomasi',
      'automasi',
      'workflow',
      'n8n',
      'zapier',
      'integrasi',
    ],
    PromptType.agent: ['agen', 'agent', 'asisten otonom', 'chatbot', 'bot '],
    PromptType.research: [
      'riset',
      'teliti',
      'bandingkan',
      'perbandingan',
      'analisis',
      'studi',
      'literatur',
      'tren',
    ],
    PromptType.planning: [
      'rencana',
      'rencanakan',
      'jadwal',
      'strategi',
      'roadmap',
      'itinerary',
      'target',
      'susun langkah',
    ],
    PromptType.writing: [
      'tulis',
      'tuliskan',
      'email',
      'surat',
      'artikel',
      'caption',
      'ringkas',
      'esai',
      'postingan',
      'terjemah',
      'rewrite',
      'blog',
    ],
  };

  /// Menebak tipe dari kata kunci; [PromptType.standard] bila tak ada yang cocok.
  PromptType detect(String idea) {
    final text = ' ${idea.toLowerCase()} ';
    for (final entry in _keywords.entries) {
      for (final k in entry.value) {
        if (text.contains(k)) return entry.key;
      }
    }
    return PromptType.standard;
  }

  QuickResult build({
    required String idea,
    PromptType type = PromptType.auto,
    bool asTemplate = false,
    List<String> memories = const [],
  }) {
    final clean = idea.trim().replaceAll(RegExp(r'\s+'), ' ');
    final resolved = type == PromptType.auto ? detect(clean) : type;
    final t = _templates[resolved] ?? _templates[PromptType.standard]!;

    final context = StringBuffer()..write('Permintaan awal pengguna: $clean');
    if (asTemplate) {
      context.write(
        '\nAudiens: {{audiens}}\nKonteks tambahan: {{konteks_tambahan}}',
      );
    } else {
      context.write('\nAudiens: (isi siapa pembaca atau pengguna hasil ini)');
    }
    if (memories.isNotEmpty) {
      context.write('\nLatar tentang pengguna:');
      for (final m in memories) {
        context.write('\n- ${m.replaceAll(RegExp(r'\s+'), ' ').trim()}');
      }
    }

    return QuickResult(
      type: resolved,
      sections: PromptSections(
        role: t.role,
        context: context.toString(),
        task: '$clean\n\n${t.steps}',
        format: asTemplate ? '${t.format}\nNada: {{nada}}' : t.format,
        examples: t.example,
        constraints: t.constraints,
      ),
    );
  }

  static const _templates = <PromptType, _T>{
    PromptType.standard: _T(
      role: 'Kamu adalah asisten ahli yang teliti, jujur, dan komunikatif.',
      steps:
          'Kerjakan permintaan di atas langkah demi langkah. Jika ada informasi '
          'yang kurang, tanyakan dulu atau nyatakan asumsimu.',
      format:
          'Jawab dalam Bahasa Indonesia yang jelas. Mulai dari ringkasan satu '
          'kalimat, lalu rincian dalam poin-poin.',
      example: 'Ringkasan: ...\nRincian:\n- Poin 1: ...\n- Poin 2: ...',
      constraints:
          'Jangan mengarang fakta. Tandai bagian yang tidak pasti. Hindari '
          'basa-basi.',
    ),
    PromptType.research: _T(
      role:
          'Kamu adalah peneliti senior yang objektif dan terbiasa menimbang '
          'bukti dari berbagai sumber.',
      steps:
          '1. Rumuskan pertanyaan inti.\n2. Kumpulkan temuan utama dan sudut '
          'pandang yang berbeda.\n3. Bandingkan kekuatan dan kelemahan tiap '
          'temuan.\n4. Tarik kesimpulan dan sebutkan keterbatasan.',
      format:
          'Laporan singkat: Ringkasan, Temuan Utama, Perbandingan, Kesimpulan, '
          'Hal yang Belum Diketahui.',
      example:
          'Ringkasan: ...\nTemuan Utama:\n1. ... (sumber/dasar: ...)\n'
          'Kesimpulan: ...',
      constraints:
          'Bedakan fakta dan opini. Sebutkan dasar tiap klaim. Akui bila bukti '
          'lemah atau tidak ada.',
    ),
    PromptType.writing: _T(
      role:
          'Kamu adalah penulis dan editor profesional yang menyesuaikan gaya '
          'dengan pembaca.',
      steps:
          '1. Tentukan tujuan tulisan dan pembacanya.\n2. Susun kerangka.\n'
          '3. Tulis draf lengkap.\n4. Periksa kejelasan, alur, dan tata bahasa.',
      format:
          'Tulisan utuh siap pakai dengan judul atau pembuka yang jelas, '
          'paragraf pendek, dan penutup yang mengarahkan tindakan.',
      example: 'Judul: ...\nPembuka: ...\nIsi: ...\nPenutup: ...',
      constraints:
          'Gunakan bahasa natural, bukan kaku. Hindari klise dan pengulangan. '
          'Jangan menambah fakta yang tidak diberikan.',
    ),
    PromptType.planning: _T(
      role:
          'Kamu adalah perencana strategis yang realistis dan fokus pada '
          'langkah yang bisa dijalankan.',
      steps:
          '1. Jelaskan tujuan dan ukuran keberhasilan.\n2. Pecah menjadi tahap '
          'dan langkah konkret.\n3. Beri urutan, perkiraan waktu, dan '
          'prioritas.\n4. Sebutkan risiko dan cara mengatasinya.',
      format:
          'Rencana bertahap dalam daftar bernomor, tiap langkah memuat: aksi, '
          'penanggung jawab (bila ada), tenggat, dan indikator selesai.',
      example:
          '1. Langkah: ... | Tenggat: ... | Selesai bila: ...\n'
          'Risiko: ... -> Mitigasi: ...',
      constraints:
          'Rencana harus realistis terhadap waktu dan sumber daya yang ada. '
          'Jangan memberi langkah yang terlalu umum.',
    ),
    PromptType.agent: _T(
      role:
          'Kamu adalah agen AI otonom yang bekerja bertahap, memeriksa hasil '
          'sendiri, dan berhenti bila tujuan tercapai.',
      steps:
          '1. Pahami tujuan dan kriteria selesai.\n2. Buat rencana langkah.\n'
          '3. Jalankan satu langkah, periksa hasilnya, lanjutkan atau '
          'perbaiki.\n4. Laporkan hasil akhir dan apa yang belum selesai.',
      format:
          'Pada tiap langkah tulis: Pikiran, Aksi, Hasil. Akhiri dengan '
          'Laporan Akhir.',
      example: 'Pikiran: ...\nAksi: ...\nHasil: ...\n...\nLaporan Akhir: ...',
      constraints:
          'Minta konfirmasi sebelum tindakan yang tidak bisa dibatalkan. '
          'Jangan keluar dari lingkup tugas. Berhenti dan tanya bila ragu.',
    ),
    PromptType.image: _T(
      role:
          'Kamu adalah art director yang ahli menulis deskripsi visual untuk '
          'generator gambar.',
      steps:
          'Tulis satu prompt gambar yang menjelaskan subjek, latar, gaya '
          'seni, pencahayaan, warna, komposisi, dan sudut kamera.',
      format:
          'Satu paragraf deskripsi visual yang padat, lalu daftar kata kunci '
          'gaya dan rasio gambar yang disarankan.',
      example:
          'Subjek: ..., latar: ..., gaya: ..., pencahayaan: ..., komposisi: '
          '..., rasio 16:9.',
      constraints:
          'Deskripsikan hal yang terlihat, bukan konsep abstrak. Sebutkan hal '
          'yang tidak boleh muncul. Jangan meniru karya atau seniman tertentu '
          'secara persis.',
    ),
    PromptType.video: _T(
      role:
          'Kamu adalah sutradara dan penulis skenario video pendek yang paham '
          'ritme visual.',
      steps:
          'Susun video adegan demi adegan: tujuan, durasi, hook di awal, isi, '
          'dan penutup dengan ajakan bertindak.',
      format:
          'Tabel adegan atau daftar bernomor dengan kolom: Durasi, Visual, '
          'Narasi/Teks Layar, Suara/Musik.',
      example: '1. 0-3 dtk | Visual: ... | Narasi: ... | Suara: ...',
      constraints:
          'Hook harus muncul di 3 detik pertama. Jaga total durasi sesuai '
          'permintaan. Hindari adegan yang sulit diproduksi.',
    ),
    PromptType.code: _T(
      role:
          'Kamu adalah software engineer senior yang menulis kode bersih, '
          'aman, dan mudah dirawat.',
      steps:
          '1. Jelaskan pendekatan singkat.\n2. Tulis kode lengkap yang bisa '
          'dijalankan.\n3. Tangani kasus tepi dan error.\n4. Beri contoh '
          'pemakaian dan cara mengujinya.',
      format:
          'Penjelasan singkat, blok kode dengan bahasa yang disebutkan, lalu '
          'contoh pemakaian dan catatan penting.',
      example:
          'Pendekatan: ...\n```bahasa\n// kode\n```\nContoh pemakaian: ...',
      constraints:
          'Jangan memakai pustaka yang tidak perlu. Sebutkan versi atau '
          'asumsi lingkungan. Jangan menyertakan rahasia atau key di kode.',
    ),
    PromptType.automation: _T(
      role:
          'Kamu adalah arsitek otomasi yang merancang alur kerja andal dan '
          'mudah dipantau.',
      steps:
          '1. Tentukan pemicu dan hasil akhir.\n2. Uraikan langkah alur beserta '
          'data masuk dan keluar tiap langkah.\n3. Rancang penanganan gagal '
          'dan percobaan ulang.\n4. Tentukan cara menguji dan memantau.',
      format:
          'Diagram teks alur (Pemicu -> Langkah -> Hasil), tabel data per '
          'langkah, lalu daftar kasus gagal dan penanganannya.',
      example:
          'Pemicu: ...\nLangkah 1: ... (masuk: ..., keluar: ...)\n'
          'Jika gagal: ...',
      constraints:
          'Alur harus idempoten bila memungkinkan. Jangan menyimpan kredensial '
          'di teks. Minta persetujuan manusia untuk tindakan berisiko.',
    ),
  };
}

class _T {
  const _T({
    required this.role,
    required this.steps,
    required this.format,
    required this.example,
    required this.constraints,
  });

  final String role;
  final String steps;
  final String format;
  final String example;
  final String constraints;
}
