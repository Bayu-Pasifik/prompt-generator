import '../../builder/domain/prompt_sections.dart';
import '../../create/domain/prompt_type.dart';

/// Satu prompt tersimpan di Library.
class PromptRecord {
  final String id;
  final String title;
  final String idea;
  final PromptType type;
  final bool isTemplate;
  final PromptSections sections;
  final bool isFavorite;
  final String? model;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PromptRecord({
    required this.id,
    required this.title,
    this.idea = '',
    this.type = PromptType.standard,
    this.isTemplate = false,
    this.sections = PromptSections.empty,
    this.isFavorite = false,
    this.model,
    required this.createdAt,
    required this.updatedAt,
  });

  PromptRecord copyWith({
    String? title,
    String? idea,
    PromptType? type,
    bool? isTemplate,
    PromptSections? sections,
    bool? isFavorite,
    String? model,
    DateTime? updatedAt,
  }) => PromptRecord(
    id: id,
    title: title ?? this.title,
    idea: idea ?? this.idea,
    type: type ?? this.type,
    isTemplate: isTemplate ?? this.isTemplate,
    sections: sections ?? this.sections,
    isFavorite: isFavorite ?? this.isFavorite,
    model: model ?? this.model,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'idea': idea,
    'type': type.id,
    'isTemplate': isTemplate,
    'sections': sections.toJson(),
    'isFavorite': isFavorite,
    'model': model,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory PromptRecord.fromJson(Map<String, dynamic> j) {
    final now = DateTime.now();
    return PromptRecord(
      id: j['id'] as String,
      title: (j['title'] ?? '') as String,
      idea: (j['idea'] ?? '') as String,
      type: PromptType.fromId(j['type'] as String?),
      isTemplate: j['isTemplate'] == true,
      sections: PromptSections.fromJson(
        Map<String, dynamic>.from((j['sections'] ?? const {}) as Map),
      ),
      isFavorite: j['isFavorite'] == true,
      model: j['model'] as String?,
      createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String) ?? now,
      updatedAt: DateTime.tryParse((j['updatedAt'] ?? '') as String) ?? now,
    );
  }

  /// Teks gabungan huruf kecil untuk pencarian.
  String get searchText =>
      [title, idea, ...sections.toJson().values].join('\n').toLowerCase();
}

/// Judul otomatis: beberapa kata pertama dari teks.
String autoTitle(String text, {int words = 6}) {
  final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return '';
  final parts = cleaned.split(' ');
  final head = parts.take(words).join(' ');
  return parts.length > words ? '$head…' : head;
}
