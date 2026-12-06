import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/labels.dart';
import '../domain/prompt_sections.dart';

/// Kartu satu bagian prompt: ikon, judul, kolom edit, tips, salin per bagian.
class SectionCard extends StatefulWidget {
  const SectionCard({
    super.key,
    required this.sectionKey,
    required this.value,
    required this.onChanged,
    this.streaming = false,
  });

  final SectionKey sectionKey;
  final String value;
  final ValueChanged<String> onChanged;
  final bool streaming;

  @override
  State<SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<SectionCard> {
  late final TextEditingController _controller;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant SectionCard old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final key = widget.sectionKey;
    final filled = widget.value.trim().isNotEmpty;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Semantics(
      container: true,
      label: key.label(l),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: key.accent, width: 4)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(key.icon, size: 18, color: key.accent),
                          const SizedBox(width: 8),
                          Text(
                            key.label(l),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (filled) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                          if (widget.streaming && !filled) ...[
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ],
                          const Spacer(),
                          IconButton(
                            tooltip: l.copySection,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: filled
                                ? () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: widget.value.trim()),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(l.copied),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                          ),
                          IconButton(
                            tooltip: _expanded ? '−' : '+',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              _expanded ? Icons.expand_less : Icons.expand_more,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _expanded = !_expanded),
                          ),
                        ],
                      ),
                      if (_expanded) ...[
                        const SizedBox(height: 4),
                        TextField(
                          controller: _controller,
                          onChanged: widget.onChanged,
                          minLines: 2,
                          maxLines: 12,
                          keyboardType: TextInputType.multiline,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: key.hint(l),
                            isDense: true,
                          ),
                        ),
                      ] else if (filled)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            widget.value.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
