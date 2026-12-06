import '../../create/domain/prompt_type.dart';

class DiscoverRole {
  const DiscoverRole({required this.id, required this.label});

  final String id;
  final String label;
}

class DiscoverItem {
  const DiscoverItem({
    required this.id,
    required this.title,
    required this.description,
    required this.roles,
    required this.category,
    required this.type,
    required this.idea,
  });

  final String id;
  final String title;
  final String description;
  final List<String> roles;
  final String category;
  final PromptType type;
  final String idea;

  factory DiscoverItem.fromJson(Map<String, dynamic> j) => DiscoverItem(
    id: j['id'] as String,
    title: j['title'] as String,
    description: (j['description'] ?? '') as String,
    roles: [for (final r in (j['roles'] as List? ?? const [])) r.toString()],
    category: (j['category'] ?? '') as String,
    type: PromptType.fromId(j['type'] as String?),
    idea: j['idea'] as String,
  );

  String get searchText => '$title $description $category $idea'.toLowerCase();
}

class DiscoverCatalog {
  const DiscoverCatalog({required this.roles, required this.items});

  final List<DiscoverRole> roles;
  final List<DiscoverItem> items;

  static const empty = DiscoverCatalog(roles: [], items: []);

  factory DiscoverCatalog.fromJson(Map<String, dynamic> j) {
    final roles = [
      for (final r in (j['roles'] as List? ?? const []))
        DiscoverRole(
          id: (r as Map)['id'] as String,
          label: r['label'] as String,
        ),
    ];
    final items = <DiscoverItem>[];
    for (final i in (j['items'] as List? ?? const [])) {
      try {
        items.add(DiscoverItem.fromJson(Map<String, dynamic>.from(i as Map)));
      } catch (_) {
        // lewati item rusak
      }
    }
    return DiscoverCatalog(roles: roles, items: items);
  }

  /// Kategori unik sesuai urutan kemunculan.
  List<String> categoriesFor(Iterable<DiscoverItem> source) {
    final seen = <String>{};
    return [
      for (final i in source)
        if (seen.add(i.category)) i.category,
    ];
  }
}
