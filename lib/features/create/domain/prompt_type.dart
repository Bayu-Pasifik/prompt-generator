/// Jenis prompt yang menentukan meta-prompt untuk generator.
enum PromptType {
  auto,
  standard,
  research,
  writing,
  planning,
  agent,
  image,
  video,
  code,
  automation;

  String get id => name;

  /// Nama berkas meta-prompt di assets/meta_prompts/.
  String get metaPromptAsset => 'assets/meta_prompts/$id.md';

  static PromptType fromId(String? id) {
    for (final t in PromptType.values) {
      if (t.name == id) return t;
    }
    return PromptType.standard;
  }
}
