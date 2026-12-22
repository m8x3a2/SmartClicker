// The same language switch is used by pages, script templates and help.
// Never translate text supplied by a user or accept code from a language pack.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/l10n/l10n.dart';
import 'package:smart_clicker/app/state/app_controller.dart';
import 'package:smart_clicker/app/templates/script_templates.dart';
import 'package:smart_clicker/app/ui/help/help_screen.dart';
import 'package:smart_clicker/core/blocks/catalog.dart';
import 'package:smart_clicker/core/lang/checker.dart';
import 'package:smart_clicker/core/lang/completions.dart';
import 'package:smart_clicker/core/lang/parser.dart';
import 'package:smart_clicker/core/storage/storage.dart';
import 'package:smart_clicker/core/vision/area_watch.dart';

void main() {
  final cyrillic = RegExp('[А-Яа-яЁё]');
  tearDown(() => L10n.useBuiltin('ru'));

  test('English blocks, suggestions and help switch back without restarting', () {
    final original = specFor('click')!.label;
    expect(original, contains('кликнуть'));
    expect(helpSections.first.title, 'Возможности');
    L10n.useBuiltin('en');
    expect(specFor('click')!.label, 'click {x} {y}');
    expect(completionFor('click')!.hint, startsWith('Left-click'));
    expect(helpSections.first.title, 'Overview');
    for (final cat in blockCats) {
      expect(cat.title, isNot(matches(cyrillic)));
      for (final item in paletteFor(cat.id)) {
        expect(item.code, isNot(matches(cyrillic)));
      }
    }
    for (final spec in functionSpecs) {
      parseProgram(spec.example);
      expect(spec.example, isNot(matches(cyrillic)));
      expect(spec.label, isNot(matches(cyrillic)));
    }
    L10n.useBuiltin('ru');
    expect(specFor('click')!.label, original);
    expect(helpSections.first.title, 'Возможности');
  });

  test('All English templates, examples and checks are valid ClickScript', () {
    L10n.useBuiltin('en');
    expect(checkExpectations.keys.toSet(), checkScripts.keys.toSet());
    final context = CheckContext(
      builtins: AppController.builtinNames,
      scriptSource: (_) => null,
      imageExists: (_) => true,
    );
    for (final source in [
      ...exampleScripts.values,
      ...checkScripts.values,
      for (final template in scriptTemplates) template.build(const {}),
    ]) {
      expect(source, isNot(matches(cyrillic)), reason: source);
      expect(source, isNot(contains(RegExp(r'\{arg\d+\}'))));
      expect(checkScript(source, context).where((issue) => issue.error), isEmpty, reason: source);
    }
    expect(parseWatchRule('изменилась')?.kind, 'changed');
    expect(parseWatchRule('changed')?.kind, 'changed');
    expect(checkScript('clik(1,2)', context).first.message, contains('unknown function'));
  });

  test('English help ZIP and AI prompt include every guide and preserve user notes', () {
    final dir = Directory.systemTemp.createTempSync('help_en_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final paths = AppPaths(dir.path)..ensure();
    L10n.useBuiltin('en');
    final archive = helpArchive(paths, settings: Settings());
    expect(archive.length, 11);
    for (final entry in archive.entries) {
      expect(entry.key, isNot(matches(cyrillic)));
      expect(utf8.decode(entry.value), isNot(matches(cyrillic)), reason: entry.key);
    }
    expect(utf8.decode(archive['AI prompt.md']!), contains('click(x, y)'));
    File('${paths.notes}/sample.md').writeAsStringSync('Моя заметка');
    expect(aiPrompt(paths), contains('Моя заметка'));
  });

  test('Imported translations cannot replace generated script source', () {
    L10n.useCustom('lang_test', {
      'script_templates.newScriptWaitSClick': 'log("unexpected")',
      'catalog.typeHello': 'log("unexpected")',
      'script_toolbar.run': 'Go',
    });
    expect(tr('script_toolbar.run'), 'Go');
    expect(scriptTemplates.firstWhere((t) => t.id == 'empty').build({}), contains('click(50%, 50%)'));
    expect(specFor('type')!.example, 'type("Hello")');
  });
}
