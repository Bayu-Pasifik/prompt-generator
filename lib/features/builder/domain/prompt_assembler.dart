import 'prompt_sections.dart';

/// Merakit enam bagian menjadi satu prompt Markdown.
///
/// Urutan tetap: Peran, Konteks, Tugas, Format Output, Contoh, Batasan.
/// Bagian kosong (setelah trim) dilewati sepenuhnya.
class PromptAssembler {
  const PromptAssembler();

  static const headings = <SectionKey, String>{
    SectionKey.role: 'Peran',
    SectionKey.context: 'Konteks',
    SectionKey.task: 'Tugas',
    SectionKey.format: 'Format Output',
    SectionKey.examples: 'Contoh',
    SectionKey.constraints: 'Batasan',
  };

  String assemble(PromptSections s) {
    final parts = <String>[];
    for (final key in SectionKey.values) {
      final value = s.get(key).trim();
      if (value.isEmpty) continue;
      parts.add('# ${headings[key]}\n$value');
    }
    return parts.join('\n\n');
  }
}
