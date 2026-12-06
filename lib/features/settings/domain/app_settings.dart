import 'package:material_ui/material_ui.dart' show ThemeMode;

enum ProviderKind {
  anthropic,
  openAiCompat;

  String get id => name;

  static ProviderKind fromId(String? id) => ProviderKind.values.firstWhere(
    (p) => p.name == id,
    orElse: () => ProviderKind.anthropic,
  );
}

class AppSettings {
  final ThemeMode themeMode;
  final ProviderKind provider;
  final String model;
  final String baseUrl;
  final bool privacyAccepted;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.provider = ProviderKind.anthropic,
    this.model = defaultAnthropicModel,
    this.baseUrl = defaultOpenAiBaseUrl,
    this.privacyAccepted = false,
  });

  static const defaultAnthropicModel = 'claude-sonnet-5-5';
  static const defaultOpenAiBaseUrl = 'https://api.openai.com/v1';

  AppSettings copyWith({
    ThemeMode? themeMode,
    ProviderKind? provider,
    String? model,
    String? baseUrl,
    bool? privacyAccepted,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    provider: provider ?? this.provider,
    model: model ?? this.model,
    baseUrl: baseUrl ?? this.baseUrl,
    privacyAccepted: privacyAccepted ?? this.privacyAccepted,
  );
}
