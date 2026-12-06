import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../create/domain/prompt_type.dart';
import '../memories/providers.dart';
import '../result/providers.dart';
import 'domain/quick_prompt_builder.dart';
import 'generator_controller.dart';

/// Label model yang dicatat pada prompt buatan Mode Cepat.
const quickModeModel = 'Mode Cepat';

/// Menyusun prompt offline dan menaruhnya di layar Hasil. Tanpa API key,
/// tanpa jaringan, tanpa dialog privasi.
void runQuickMode(
  WidgetRef ref, {
  required String idea,
  required PromptType type,
  required bool asTemplate,
  required bool useMemories,
}) {
  ref.read(generatorProvider).cancel(silent: true);
  final memories = useMemories
      ? ref.read(activeMemoryTextsProvider)
      : const <String>[];
  final q = const QuickPromptBuilder().build(
    idea: idea,
    type: type,
    asTemplate: asTemplate,
    memories: memories,
  );
  final result = ref.read(resultProvider.notifier);
  result.startBlank(idea: idea, type: q.type, isTemplate: asTemplate);
  result.setMeta(model: quickModeModel);
  result.replaceSections(q.sections, pushUndo: false);
}
