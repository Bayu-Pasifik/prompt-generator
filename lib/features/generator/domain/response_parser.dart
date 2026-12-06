import 'dart:convert';

import '../../builder/domain/prompt_sections.dart';
import '../../create/domain/prompt_type.dart';

class ParsedPrompt {
  const ParsedPrompt({
    required this.sections,
    this.title = '',
    this.detectedType,
  });

  final PromptSections sections;
  final String title;
  final PromptType? detectedType;
}

/// Mengurai respons LLM menjadi [ParsedPrompt].
class ResponseParser {
  const ResponseParser();

  /// Parsing ketat. Melempar [FormatException] bila bukan JSON yang valid
  /// atau tidak ada satu pun bagian terisi.
  ParsedPrompt parse(String raw) {
    final json = _extractJson(raw);
    if (json == null) {
      throw const FormatException('Tidak ada objek JSON');
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      throw const FormatException('JSON rusak');
    }
    if (decoded is! Map) throw const FormatException('Bukan objek JSON');
    final map = decoded;

    String str(String key) {
      final v = map[key];
      if (v == null) return '';
      if (v is String) return v;
      if (v is List) return v.map((e) => e.toString()).join('\n');
      return v.toString();
    }

    final sections = PromptSections(
      role: str('role'),
      context: str('context'),
      task: str('task'),
      format: str('format'),
      examples: str('examples'),
      constraints: str('constraints'),
    );
    if (sections.isEmpty) throw const FormatException('Semua bagian kosong');
    return ParsedPrompt(
      sections: sections,
      title: str('title').trim(),
      detectedType: _typeOrNull(str('detected_type')),
    );
  }

  /// Mengambil nilai string yang sudah (sebagian) tertulis dari JSON yang
  /// belum lengkap. Dipakai agar kartu terisi bertahap saat streaming.
  ParsedPrompt partial(String raw) {
    final text = _stripFence(raw);
    String get(String key) => _partialString(text, key) ?? '';
    return ParsedPrompt(
      sections: PromptSections(
        role: get('role'),
        context: get('context'),
        task: get('task'),
        format: get('format'),
        examples: get('examples'),
        constraints: get('constraints'),
      ),
      title: get('title').trim(),
      detectedType: _typeOrNull(get('detected_type')),
    );
  }

  PromptType? _typeOrNull(String id) {
    final t = id.trim().toLowerCase();
    for (final v in PromptType.values) {
      if (v != PromptType.auto && v.id == t) return v;
    }
    return null;
  }

  String _stripFence(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      final nl = s.indexOf('\n');
      s = nl == -1 ? '' : s.substring(nl + 1);
      final end = s.lastIndexOf('```');
      if (end != -1) s = s.substring(0, end);
    }
    return s.trim();
  }

  /// Objek JSON pertama yang seimbang, toleran terhadap teks di sekitarnya.
  String? _extractJson(String raw) {
    final s = _stripFence(raw);
    final start = s.indexOf('{');
    if (start == -1) return null;
    var depth = 0;
    var inString = false;
    var escaped = false;
    for (var i = start; i < s.length; i++) {
      final c = s[i];
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (c == r'\') {
          escaped = true;
        } else if (c == '"') {
          inString = false;
        }
        continue;
      }
      if (c == '"') {
        inString = true;
      } else if (c == '{') {
        depth++;
      } else if (c == '}') {
        depth--;
        if (depth == 0) return s.substring(start, i + 1);
      }
    }
    return null;
  }

  String? _partialString(String text, String key) {
    final m = RegExp('"${RegExp.escape(key)}"\\s*:\\s*"').firstMatch(text);
    if (m == null) return null;
    final out = StringBuffer();
    var i = m.end;
    while (i < text.length) {
      final c = text[i];
      if (c == '"') return out.toString();
      if (c == r'\') {
        if (i + 1 >= text.length) break; // escape terpotong
        final n = text[i + 1];
        switch (n) {
          case 'n':
            out.write('\n');
          case 't':
            out.write('\t');
          case 'r':
            break;
          case '"':
            out.write('"');
          case r'\':
            out.write(r'\');
          case '/':
            out.write('/');
          case 'u':
            if (i + 5 >= text.length) return out.toString();
            final code = int.tryParse(text.substring(i + 2, i + 6), radix: 16);
            if (code != null) out.writeCharCode(code);
            i += 4;
          default:
            out.write(n);
        }
        i += 2;
        continue;
      }
      out.write(c);
      i++;
    }
    return out.toString();
  }
}
