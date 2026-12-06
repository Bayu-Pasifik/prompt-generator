/// Enam bagian sebuah prompt.
enum SectionKey { role, context, task, format, examples, constraints }

class PromptSections {
  final String role;
  final String context;
  final String task;
  final String format;
  final String examples;
  final String constraints;

  const PromptSections({
    this.role = '',
    this.context = '',
    this.task = '',
    this.format = '',
    this.examples = '',
    this.constraints = '',
  });

  static const empty = PromptSections();

  String get(SectionKey key) => switch (key) {
    SectionKey.role => role,
    SectionKey.context => context,
    SectionKey.task => task,
    SectionKey.format => format,
    SectionKey.examples => examples,
    SectionKey.constraints => constraints,
  };

  PromptSections set(SectionKey key, String value) => switch (key) {
    SectionKey.role => copyWith(role: value),
    SectionKey.context => copyWith(context: value),
    SectionKey.task => copyWith(task: value),
    SectionKey.format => copyWith(format: value),
    SectionKey.examples => copyWith(examples: value),
    SectionKey.constraints => copyWith(constraints: value),
  };

  PromptSections copyWith({
    String? role,
    String? context,
    String? task,
    String? format,
    String? examples,
    String? constraints,
  }) => PromptSections(
    role: role ?? this.role,
    context: context ?? this.context,
    task: task ?? this.task,
    format: format ?? this.format,
    examples: examples ?? this.examples,
    constraints: constraints ?? this.constraints,
  );

  /// True bila semua bagian kosong (setelah trim).
  bool get isEmpty => SectionKey.values.every((k) => get(k).trim().isEmpty);

  int get filledCount =>
      SectionKey.values.where((k) => get(k).trim().isNotEmpty).length;

  Map<String, String> toJson() => {
    'role': role,
    'context': context,
    'task': task,
    'format': format,
    'examples': examples,
    'constraints': constraints,
  };

  factory PromptSections.fromJson(Map<String, dynamic> json) {
    String s(String key) {
      final v = json[key];
      return v == null ? '' : v.toString();
    }

    return PromptSections(
      role: s('role'),
      context: s('context'),
      task: s('task'),
      format: s('format'),
      examples: s('examples'),
      constraints: s('constraints'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PromptSections &&
      role == other.role &&
      context == other.context &&
      task == other.task &&
      format == other.format &&
      examples == other.examples &&
      constraints == other.constraints;

  @override
  int get hashCode =>
      Object.hash(role, context, task, format, examples, constraints);
}
