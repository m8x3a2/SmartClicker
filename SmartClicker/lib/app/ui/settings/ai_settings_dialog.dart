// «Настройки от ИИ»: paste the JSON a neural network wrote, see what will
// change (risky ones in red), apply only after confirming.

import '../../l10n/l10n.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../../../core/storage/settings.dart';
import '../../../core/storage/settings_patch.dart';
import '../widgets/page_parts.dart';

Future<void> showAiSettingsDialog(BuildContext context, AppController app) =>
    showDialog<void>(context: context, builder: (_) => _AiSettingsDialog(app));

class _AiSettingsDialog extends StatefulWidget {
  final AppController app;
  const _AiSettingsDialog(this.app);

  @override
  State<_AiSettingsDialog> createState() => _AiSettingsDialogState();
}

class _AiSettingsDialogState extends State<_AiSettingsDialog> {
  final _text = TextEditingController();
  ({Settings? result, List<SettingChange> changes, Map<String, String> skipped, String? error})? _plan;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _check() => setState(() => _plan = settingsPatch(widget.app.settings, _text.text));

  Future<void> _paste() async {
    final d = await Clipboard.getData(Clipboard.kTextPlain);
    if (d?.text == null) return;
    _text.text = d!.text!;
    _check();
  }

  void _apply() {
    final r = _plan?.result;
    if (r == null) return;
    widget.app.applySettingsFromAi(r, _plan!.changes.length);
    Navigator.pop(context);
  }

  String _v(Object? v) => v is String ? v : jsonEncode(v);

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final changes = plan?.changes ?? const <SettingChange>[];
    return AlertDialog(
      title: Text(tr('ai_settings_dialog.settingsFromAi')),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('ai_settings_dialog.pasteAJsonObjectAnd'),
                style: TextStyle(color: mutedText, fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _text,
                minLines: 4,
                maxLines: 10,
                style: const TextStyle(fontFamily: 'Consolas', fontSize: 13),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: '{"runDelaySec": 5}',
                ),
                onChanged: (_) => setState(() => _plan = null),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.content_paste),
                    label: Text(tr('ai_settings_dialog.pasteFromClipboard')),
                    onPressed: _paste,
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(onPressed: _check, child: Text(tr('ai_settings_dialog.previewChanges'))),
                ],
              ),
              if (plan != null) ...[
                const SizedBox(height: 12),
                if (plan.error != null)
                  Text(plan.error!, style: const TextStyle(color: Color(0xFFE5484D)))
                else if (changes.isEmpty)
                  Text(tr('ai_settings_dialog.allValuesAlreadyMatch'))
                else ...[
                  Text(
                    tr('ai_settings_dialog.changes', {'arg0': changes.length}),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  for (final c in changes)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${c.risky ? '⚠ ' : '• '}${c.label}: ${_v(c.before)} → ${_v(c.after)}',
                        style: TextStyle(color: c.risky ? const Color(0xFFE5484D) : null),
                      ),
                    ),
                  if (changes.any((c) => c.risky))
                    Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        tr('ai_settings_dialog.redIndicatesSettingsThatAffect'),
                        style: TextStyle(color: mutedText, fontSize: 12),
                      ),
                    ),
                ],
                if (plan.skipped.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(tr('ai_settings_dialog.skipped'), style: TextStyle(fontWeight: FontWeight.w600)),
                  for (final e in plan.skipped.entries)
                    Text('• ${e.key}: ${e.value}', style: const TextStyle(color: mutedText)),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('autorun_screen.cancel'))),
        FilledButton(
          onPressed: changes.isEmpty ? null : _apply,
          child: Text(
            changes.isEmpty
                ? tr('block_menus.apply')
                : tr('ai_settings_dialog.apply', {'arg0': changes.length}),
          ),
        ),
      ],
    );
  }
}
