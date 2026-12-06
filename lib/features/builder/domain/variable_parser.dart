import 'prompt_sections.dart';

/// Mengurus variabel bergaya `{{nama}}` di dalam prompt.
class VariableParser {
  const VariableParser();

  static final _pattern = RegExp(r'\{\{\s*([^{}\n]+?)\s*\}\}');

  /// Nama variabel unik dari teks, sesuai urutan kemunculan.
  Set<String> extractFromText(String text) {
    final names = <String>{};
    for (final m in _pattern.allMatches(text)) {
      names.add(m.group(1)!.trim());
    }
    return names;
  }

  Set<String> extract(PromptSections s) {
    final names = <String>{};
    for (final key in SectionKey.values) {
      names.addAll(extractFromText(s.get(key)));
    }
    return names;
  }

  /// Mengganti variabel dengan nilai. Variabel tanpa nilai (atau bernilai
  /// kosong) dibiarkan utuh sebagai `{{nama}}`.
  String applyToText(String text, Map<String, String> values) {
    return text.replaceAllMapped(_pattern, (m) {
      final name = m.group(1)!.trim();
      final v = values[name];
      if (v == null || v.trim().isEmpty) return m.group(0)!;
      return v;
    });
  }

  PromptSections apply(PromptSections s, Map<String, String> values) {
    var out = s;
    for (final key in SectionKey.values) {
      out = out.set(key, applyToText(s.get(key), values));
    }
    return out;
  }
}
