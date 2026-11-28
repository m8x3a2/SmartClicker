// Settings → "Language": the list of languages and the buttons to export the
// English sample and load a translation (controller_language.dart).

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../state/app_controller.dart';

/// The drop-down list of languages (built-in and loaded ones).
class LanguagePicker extends StatelessWidget {
  final AppController app;
  const LanguagePicker({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final options = app.languages();
    final current = app.settings.language;
    // A chosen language whose file disappeared still shows as chosen.
    final shown = options.any((o) => o.code == current)
        ? options
        : [...options, LanguageOption(current, app.languageName)];
    return DropdownButton<String>(
      key: const ValueKey('language-picker'),
      value: current,
      onChanged: (v) {
        if (v != null) app.setLanguage(v);
      },
      items: [
        for (final o in shown) DropdownMenuItem(value: o.code, child: Text(o.name)),
      ],
    );
  }
}

/// "Export translation…", "Load translation…" and, for a loaded language,
/// "Remove this translation".
class TranslationButtons extends StatelessWidget {
  final AppController app;
  const TranslationButtons({super.key, required this.app});

  Future<void> _remove(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(tr('language.remove.ask', {'language': app.languageName})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('common.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('common.delete'))),
        ],
      ),
    );
    if (ok == true) app.removeTranslation(app.settings.language);
  }

  @override
  Widget build(BuildContext context) {
    final custom = !builtinLanguages.containsKey(app.settings.language);
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.end,
      children: [
        OutlinedButton(onPressed: app.exportTranslation, child: Text(tr('language.export'))),
        OutlinedButton(onPressed: app.importTranslation, child: Text(tr('language.import'))),
        if (custom)
          TextButton(onPressed: () => _remove(context), child: Text(tr('language.remove'))),
      ],
    );
  }
}

/// The hint under the language: for a loaded one, how many strings are
/// shown in English.
String languageHint(AppController app) {
  final f = app.languageFile;
  final base = tr('language.row.hint');
  if (f == null || f.missing == 0) return base;
  return '$base\n${tr('language.missing', {'count': f.missing})}';
}
