import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:prompt_generator/features/discover/domain/discover_item.dart';
import 'package:prompt_generator/features/discover/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prompt_generator/app.dart';
import 'package:prompt_generator/features/library/data/prompt_repository.dart';
import 'package:prompt_generator/features/library/providers.dart';
import 'package:prompt_generator/features/memories/data/memory_repository.dart';
import 'package:prompt_generator/features/memories/providers.dart';
import 'package:prompt_generator/features/settings/data/settings_repository.dart';
import 'package:prompt_generator/features/settings/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _catalog = DiscoverCatalog.fromJson(
  Map<String, dynamic>.from(
    jsonDecode(File("assets/discover/discover.json").readAsStringSync()) as Map,
  ),
);

/// Menjalankan aplikasi penuh dengan penyimpanan di memori.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1200, 800),
  List<Override> extra = const [],
  PromptRepository? prompts,
  MemoryRepository? memories,
  SecureKeyStore? keyStore,
}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      discoverCatalogProvider.overrideWith((ref) async => _catalog),
      promptRepositoryProvider.overrideWithValue(prompts ?? PromptRepository()),
      memoryRepositoryProvider.overrideWithValue(
        memories ?? MemoryRepository(),
      ),
      settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
      secureKeyStoreProvider.overrideWithValue(
        keyStore ?? MemorySecureKeyStore(),
      ),
      ...extra,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const PromptGeneratorApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}
