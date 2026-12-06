import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/library/data/prompt_repository.dart';
import 'features/library/providers.dart';
import 'features/memories/data/memory_repository.dart';
import 'features/memories/providers.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationSupportDirectory();
  final prompts = PromptRepository(
    File('${dir.path}${Platform.pathSeparator}prompts.json'),
  );
  final memories = MemoryRepository(
    File('${dir.path}${Platform.pathSeparator}memories.json'),
  );
  await prompts.load();
  await memories.load();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        promptRepositoryProvider.overrideWithValue(prompts),
        memoryRepositoryProvider.overrideWithValue(memories),
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
      ],
      child: const PromptGeneratorApp(),
    ),
  );
}
