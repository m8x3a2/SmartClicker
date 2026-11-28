// Translation of the interface: the catalog, tr(), the English sample and
// loading a translated JSON (complete, partial, broken).

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/l10n/catalog.dart' show catalogAreas;
import 'package:smart_clicker/app/l10n/l10n.dart';
import 'package:smart_clicker/app/l10n/translation_file.dart';
import 'package:smart_clicker/app/templates/script_templates.dart';
import 'package:smart_clicker/core/storage/settings.dart';

void main() {
  tearDown(() => L10n.useBuiltin('ru'));

  group('каталог', () {
    test('ключи не повторяются между разделами', () {
      final seen = <String>{};
      for (final area in catalogAreas) {
        for (final k in area.keys) {
          expect(seen.add(k), isTrue, reason: 'ключ $k дважды');
        }
      }
      expect(seen.length, catalog.length);
    });

    test('у каждой строки есть русский, английский, пояснение и одинаковые подстановки', () {
      final key = RegExp(r'^[a-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$');
      for (final e in catalog.entries) {
        expect(key.hasMatch(e.key), isTrue, reason: 'ключ ${e.key}');
        expect(e.value.ru.trim(), isNotEmpty, reason: e.key);
        expect(e.value.en.trim(), isNotEmpty, reason: e.key);
        expect(e.value.where.trim(), isNotEmpty, reason: e.key);
        expect(placeholdersOf(e.value.en).toSet(), placeholdersOf(e.value.ru).toSet(), reason: e.key);
        expect(RegExp('[А-Яа-яЁё]').hasMatch(e.value.en), isFalse, reason: 'кириллица в английском: ${e.key}');
      }
    });

    test('у каждого шаблона и поля есть тексты', () {
      for (final t in scriptTemplates) {
        for (final f in ['title', 'subtitle', 'description']) {
          expect(L10n.has('template.${t.id}.$f'), isTrue, reason: '${t.id}.$f');
        }
        for (final p in t.params) {
          expect(L10n.has('${p.textKey}.label'), isTrue, reason: '${t.id}/${p.id}');
        }
      }
    });
  });

  group('tr', () {
    test('по умолчанию русский, подстановки, незнакомый ключ', () {
      expect(L10n.code, 'ru');
      expect(tr('mini.record', {'key': 'F9'}), 'Запись действий (F9)');
      expect(tr('mini.record'), 'Запись действий ({key})');
      expect(tr('no.such.key'), 'no.such.key');
    });

    test('английский', () {
      L10n.useBuiltin('en');
      expect(tr('mini.record', {'key': 'F9'}), 'Record actions (F9)');
      expect(scriptTemplates.firstWhere((t) => t.id == 'watch_area').title, 'Watch a region');
      final clicker = scriptTemplates.firstWhere((t) => t.id == 'clicker');
      expect(clicker.validate({'pause': 'abc'})['pause'], 'A number, 0 or more');
      expect(clicker.params.first.label, 'Where to click (x, y)');
    });

    test('загруженный язык: пропущенные строки — по-английски', () {
      L10n.useCustom('lang_deutsch', {'mini.run': 'Skript starten'});
      expect(tr('mini.run'), 'Skript starten');
      expect(tr('mini.stop', {'key': 'F12'}), 'Stop (F12)');
      expect(L10n.isBuiltin, isFalse);
    });

    test('неизвестный встроенный код — русский', () {
      L10n.useBuiltin('xx');
      expect(L10n.code, 'ru');
    });
  });

  group('образец перевода', () {
    test('английский JSON: все ключи, текст, пояснение, защищённые подстановки', () {
      final j = jsonDecode(exportTranslationSample()) as Map<String, dynamic>;
      expect(j['_language'], 'English');
      expect(j.length, catalog.length + 1);
      final saved = j['newScript.name'] as Map;
      expect(saved['text'], 'Script name{where}');
      expect(saved['where'], isNotEmpty);
      expect(saved['keep'], ['{where}']);
      expect((j['newScript.title'] as Map).containsKey('keep'), isFalse);
    });

    test('переведённый целиком образец загружается без пропусков', () {
      final j = jsonDecode(exportTranslationSample()) as Map<String, dynamic>;
      j['_language'] = 'Deutsch';
      for (final k in j.keys.where((k) => !k.startsWith('_'))) {
        final m = j[k] as Map;
        m['text'] = 'DE ${m['text']}';
      }
      final t = parseTranslation(jsonEncode(j));
      expect(t.language, 'Deutsch');
      expect(t.code, 'lang_deutsch');
      expect(t.missing, 0);
      expect(t.broken, isEmpty);
      expect(t.unknown, 0);
      expect(t.strings['newScript.title'], 'DE New script');
      // the stored copy reads back the same
      final again = parseTranslation(t.toStoredJson());
      expect(again.strings, t.strings);
      expect(again.language, 'Deutsch');
    });
  });

  group('загрузка перевода', () {
    test('неполный: число пропущенных, строки строкой и объектом, пустые', () {
      final t = parseTranslation(jsonEncode({
        '_language': 'Español',
        '_comment': 'hecho a mano',
        'mini.run': {'text': 'Ejecutar el script', 'where': 'x'},
        'mini.stop': 'Parar ({key})',
        'mini.pause': {'text': '   '},
        'mini.step': null,
        'old.key.from.another.version': {'text': 'algo'},
      }));
      expect(t.strings, {'mini.run': 'Ejecutar el script', 'mini.stop': 'Parar ({key})'});
      expect(t.missing, catalog.length - 2);
      expect(t.unknown, 1);
      expect(t.broken, isEmpty);
    });

    test('испорченные подстановки: строка не берётся, причина видна', () {
      final t = parseTranslation(jsonEncode({
        '_language': 'Français',
        'mini.run': 'Lancer le script',
        'mini.record': 'Enregistrer ({touche})', // {key} translated by mistake
        'mini.stop': 'Arrêt', // {key} lost
        'newScript.name': 'Nom {where} {where}', // repeat is fine
      }));
      expect(t.strings.keys, unorderedEquals(['mini.run', 'newScript.name']));
      expect(t.broken['mini.record'], '-{key} +{touche}');
      expect(t.broken['mini.stop'], '-{key}');
    });

    test('BOM в начале файла не мешает', () {
      final t = parseTranslation('﻿${jsonEncode({'_language': 'Polski', 'mini.run': 'Uruchom'})}');
      expect(t.strings['mini.run'], 'Uruchom');
    });

    void bad(String text, Matcher message) => expect(
        () => parseTranslation(text),
        throwsA(isA<TranslationError>().having((e) => e.message, 'message', message)));

    test('понятные ошибки для некорректного файла', () {
      bad('{"_language": "X", "mini.run": "a",}', startsWith('Это не JSON'));
      bad('{"_language": "X", "mini.run": "a",}', contains('1:'));
      bad('["mini.run"]', contains('объект JSON'));
      bad(jsonEncode({'mini.run': 'x'}), contains('_language'));
      bad(jsonEncode({'_language': '  ', 'mini.run': 'x'}), contains('_language'));
      bad(jsonEncode({'_language': 'a/b', 'mini.run': 'x'}), contains('до 40 символов'));
      bad(jsonEncode({'_language': 'English', 'mini.run': 'x'}), contains('уже есть'));
      bad(jsonEncode({'_language': 'русский', 'mini.run': 'x'}), contains('уже есть'));
      bad(jsonEncode({'_language': 'Deutsch', 'mini.run': 5}), contains('mini.run'));
      bad(jsonEncode({'_language': 'Deutsch', 'mini.run': {'text': 5}}), contains('mini.run'));
      bad(jsonEncode({'_language': 'Deutsch', 'mini.run': ''}), contains('ни одной'));
      bad(jsonEncode({'_language': 'Deutsch', 'mini.stop': 'Stopp'}), contains('ни одной'));
    });

    test('ошибки тоже переводятся', () {
      L10n.useBuiltin('en');
      bad('nope', startsWith('This is not JSON'));
    });

    test('имя файла языка безопасно для Windows', () {
      expect(languageCode('Deutsch'), 'lang_deutsch');
      expect(languageCode('Español (México)'), 'lang_español_méxico');
      expect(languageCode('中文'), 'lang_中文');
      expect(languageCode('***'), 'lang_language');
      expect(isCustomLanguageCode('lang_español_méxico'), isTrue);
      expect(isCustomLanguageCode('lang_中文'), isTrue);
      expect(isCustomLanguageCode('lang_../deutsch'), isFalse);
      expect(isCustomLanguageCode(r'lang_deutsch\other'), isFalse);
    });
  });

  group('настройка языка', () {
    test('старые настройки без языка — русский; выбор сохраняется', () {
      expect(Settings.fromJson({'stopKey': 'f12'}).language, 'ru');
      expect(Settings.fromJson({'language': ''}).language, 'ru');
      final s = Settings()..language = 'lang_deutsch';
      final back = Settings.fromJson(jsonDecode(jsonEncode(s.toJson())));
      expect(back.language, 'lang_deutsch');
    });

    test('сброс настроек язык не трогает', () {
      final all = settingsGroups.values.expand((k) => k);
      expect(all, isNot(contains('language')));
      final s = Settings()..language = 'en';
      expect(s.withDefaults(all).language, 'en');
    });
  });
}
