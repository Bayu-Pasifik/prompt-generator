import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/discover_item.dart';

const discoverAsset = 'assets/discover/discover.json';

/// Katalog Discover dari aset. Gagal baca = katalog kosong, bukan crash.
final discoverCatalogProvider = FutureProvider<DiscoverCatalog>((ref) async {
  try {
    final raw = await rootBundle.loadString(discoverAsset);
    return DiscoverCatalog.fromJson(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
  } catch (_) {
    return DiscoverCatalog.empty;
  }
});
