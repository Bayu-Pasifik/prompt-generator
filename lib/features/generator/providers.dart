import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/domain/app_settings.dart';
import '../settings/providers.dart';
import 'data/anthropic_provider.dart';
import 'data/openai_compat_provider.dart';
import 'domain/llm_provider.dart';

typedef LlmProviderBuilder = Future<LlmProvider?> Function();

/// Membangun penyedia sesuai pengaturan. Mengembalikan null bila API key
/// belum ada. Di-override pada pengujian dengan penyedia palsu.
final llmBuilderProvider = Provider<LlmProviderBuilder>((ref) {
  return () async {
    final settings = ref.read(settingsProvider);
    final key = await ref.read(secureKeyStoreProvider).read();
    if (key == null || key.trim().isEmpty) return null;
    return switch (settings.provider) {
      ProviderKind.anthropic => AnthropicProvider(apiKey: key.trim()),
      ProviderKind.openAiCompat => OpenAiCompatProvider(
        apiKey: key.trim(),
        baseUrl: settings.baseUrl,
      ),
    };
  };
});
