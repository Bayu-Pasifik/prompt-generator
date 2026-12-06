import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../../generator/domain/llm_provider.dart';
import '../../generator/providers.dart';
import '../../library/providers.dart';
import '../../memories/providers.dart';
import '../../result/providers.dart';
import '../domain/app_settings.dart';
import '../providers.dart';

const appVersion = '1.0.0';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late final TextEditingController _model;
  late final TextEditingController _baseUrl;
  final _key = TextEditingController();
  bool _showKey = false;
  bool _testing = false;
  String? _testResult;
  bool? _testOk;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _model = TextEditingController(text: s.model);
    _baseUrl = TextEditingController(text: s.baseUrl);
  }

  @override
  void dispose() {
    _model.dispose();
    _baseUrl.dispose();
    _key.dispose();
    super.dispose();
  }

  void _toast(String m) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m)));

  Future<void> _saveKey() async {
    final l = AppLocalizations.of(context);
    await ref.read(apiKeyProvider.notifier).save(_key.text);
    _key.clear();
    setState(() => _testResult = null);
    if (mounted) _toast(l.settingsApiKeySaved);
  }

  Future<void> _test() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _testing = true;
      _testResult = null;
    });
    String message;
    bool ok = false;
    try {
      final provider = await ref.read(llmBuilderProvider)();
      if (provider == null) {
        message = l.settingsTestFail(l.settingsApiKeyNone);
      } else {
        await provider.testConnection(ref.read(settingsProvider).model);
        message = l.settingsTestOk;
        ok = true;
      }
    } on LlmException catch (e) {
      message = l.settingsTestFail(e.kind.message(l));
    } catch (_) {
      message = l.settingsTestFail(l.errGeneric);
    }
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testResult = message;
      _testOk = ok;
    });
  }

  Future<void> _deleteAll() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.settingsDeleteAll),
        content: Text(l.settingsDeleteAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(libraryProvider.notifier).clearAll();
    await ref.read(memoriesProvider.notifier).clearAll();
    await ref.read(apiKeyProvider.notifier).save('');
    await ref.read(settingsProvider.notifier).reset();
    ref.invalidate(resultProvider);
    _model.text = ref.read(settingsProvider).model;
    _baseUrl.text = ref.read(settingsProvider).baseUrl;
    if (mounted) _toast(l.settingsDeleteAllDone);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final hasKey = ref.watch(apiKeyProvider).value ?? false;
    final notifier = ref.read(settingsProvider.notifier);

    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            section(l.settingsProvider, [
              SegmentedButton<ProviderKind>(
                segments: [
                  ButtonSegment(
                    value: ProviderKind.anthropic,
                    label: Text(l.providerAnthropic),
                  ),
                  ButtonSegment(
                    value: ProviderKind.openAiCompat,
                    label: Text(l.providerOpenAi),
                  ),
                ],
                selected: {settings.provider},
                onSelectionChanged: (v) {
                  final p = v.first;
                  final model = p == ProviderKind.anthropic
                      ? AppSettings.defaultAnthropicModel
                      : 'gpt-4o-mini';
                  _model.text = model;
                  notifier.update((s) => s.copyWith(provider: p, model: model));
                  setState(() => _testResult = null);
                },
              ),
              if (settings.provider == ProviderKind.openAiCompat) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _baseUrl,
                  decoration: InputDecoration(labelText: l.settingsBaseUrl),
                  onChanged: (v) =>
                      notifier.update((s) => s.copyWith(baseUrl: v.trim())),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _key,
                obscureText: !_showKey,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: l.settingsApiKey,
                  helperText: hasKey
                      ? l.settingsApiKeySaved
                      : '${l.settingsApiKeyNone}. ${l.settingsApiKeyHint}',
                  suffixIcon: IconButton(
                    tooltip: l.settingsApiKeyShow,
                    icon: Icon(
                      _showKey ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _showKey = !_showKey),
                  ),
                ),
                onSubmitted: (_) => _saveKey(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(onPressed: _saveKey, child: Text(l.save)),
                  if (hasKey)
                    OutlinedButton(
                      onPressed: () async {
                        await ref.read(apiKeyProvider.notifier).save('');
                        setState(() => _testResult = null);
                      },
                      child: Text(l.settingsApiKeyRemove),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _model,
                decoration: InputDecoration(
                  labelText: l.settingsModel,
                  hintText: l.settingsModelHint,
                ),
                onChanged: (v) =>
                    notifier.update((s) => s.copyWith(model: v.trim())),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _testing ? null : _test,
                    icon: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering),
                    label: Text(_testing ? l.settingsTesting : l.settingsTest),
                  ),
                  const SizedBox(width: 12),
                  if (_testResult != null)
                    Expanded(
                      child: Text(
                        _testResult!,
                        style: TextStyle(
                          color: _testOk == true
                              ? Colors.green
                              : theme.colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ]),
            section(l.settingsPrivacy, [Text(l.settingsPrivacyBody)]),
            section(l.settingsTheme, [
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l.themeDark),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (v) =>
                    notifier.update((s) => s.copyWith(themeMode: v.first)),
              ),
            ]),
            section(l.settingsAbout, [
              Text(l.appName, style: theme.textTheme.titleMedium),
              Text(l.settingsVersion(appVersion)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: _deleteAll,
                icon: const Icon(Icons.delete_forever),
                label: Text(l.settingsDeleteAll),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
