// A translation as a JSON file: the English sample to translate ("Export
// translation") and the check of a translated file ("Load translation").
// Format: {"_language": "Deutsch", "key": {"text": "…", "where": "…", "keep": ["{name}"]}}.

import 'dart:convert';

import 'l10n.dart';

/// Larger files are not translations of this program.
const maxTranslationBytes = 5 * 1024 * 1024;

/// A loaded language is stored as languages/<code>.json in the data folder.
const customLanguagePrefix = 'lang_';

final _customLanguageCode = RegExp(
    r'^lang_[\p{L}\p{N}]+(?:_[\p{L}\p{N}]+)*$', unicode: true);

/// Saved language codes are also filenames inside the language directory.
bool isCustomLanguageCode(String code) =>
    code.length <= customLanguagePrefix.length + 40 &&
    _customLanguageCode.hasMatch(code);

/// The English sample: every key with its text, where it is shown and the
/// placeholders the translation must keep.
String exportTranslationSample() {
  final out = <String, Object?>{'_language': 'English'};
  for (final e in catalog.entries) {
    final keep = placeholdersOf(e.value.en);
    out[e.key] = {
      'text': e.value.en,
      'where': e.value.where,
      if (keep.isNotEmpty) 'keep': keep,
    };
  }
  return '${const JsonEncoder.withIndent('  ').convert(out)}\n';
}

/// A file that cannot be used as a translation; [message] is for the user.
class TranslationError implements Exception {
  final String message;
  const TranslationError(this.message);
  @override
  String toString() => message;
}

/// A checked translation.
class TranslationFile {
  /// The name of the language as the user wrote it ("Deutsch").
  final String language;

  /// The usable strings: key -> text, placeholders as in English.
  final Map<String, String> strings;

  /// Strings whose placeholders were lost or added: key -> "-{name} +{x}".
  final Map<String, String> broken;

  /// Keys the program does not know (from another version, typos).
  final int unknown;

  const TranslationFile(this.language, this.strings, this.broken, this.unknown);

  /// Strings of the program shown in English with this translation.
  int get missing => catalog.length - strings.length;

  int get total => catalog.length;

  /// File name (without .json) and the code in the settings.
  String get code => languageCode(language);

  /// What is stored in the data folder: only the usable strings.
  String toStoredJson() => '${const JsonEncoder.withIndent('  ').convert({
        '_language': language,
        for (final e in strings.entries) e.key: {'text': e.value},
      })}\n';
}

/// "Deutsch" -> "lang_deutsch": safe as a file name on Windows.
String languageCode(String name) {
  final slug = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return '$customLanguagePrefix${slug.isEmpty ? 'language' : slug}';
}

final _badName = RegExp(r'["\\/<>:|?*\u0000-\u001F]');

/// Checks a translated file. Strings with damaged placeholders and empty
/// ones are left out (English is shown for them); a file that is not a
/// translation at all throws a [TranslationError].
TranslationFile parseTranslation(String text) {
  if (text.length > maxTranslationBytes) throw TranslationError(tr('language.error.tooBig'));
  if (text.startsWith('﻿')) text = text.substring(1);
  Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    final where = e.offset == null ? '' : ' (${_position(e.source, e.offset!)})';
    throw TranslationError(tr('language.error.notJson', {'detail': '${e.message}$where'}));
  }
  if (json is! Map) throw TranslationError(tr('language.error.notObject'));
  final rawName = json['_language'];
  final name = rawName is String ? rawName.trim() : '';
  if (name.isEmpty) throw TranslationError(tr('language.error.noName'));
  if (name.length > 40 || _badName.hasMatch(name)) throw TranslationError(tr('language.error.badName'));
  if (builtinLanguages.values.any((b) => b.toLowerCase() == name.toLowerCase())) {
    throw TranslationError(tr('language.error.builtinName', {'language': name}));
  }

  final strings = <String, String>{};
  final broken = <String, String>{};
  var unknown = 0;
  for (final e in json.entries) {
    final key = '${e.key}';
    if (key.startsWith('_')) continue; // _language, _comment …
    final v = e.value;
    final String? value;
    if (v == null) {
      value = null;
    } else if (v is String) {
      value = v;
    } else if (v is Map && (v['text'] is String || v['text'] == null)) {
      value = v['text'] as String?;
    } else {
      throw TranslationError(tr('language.error.badValue', {'key': key}));
    }
    final m = catalog[key];
    if (m == null) {
      unknown++;
      continue;
    }
    if (value == null || value.trim().isEmpty) continue;
    final need = placeholdersOf(m.en).toSet(), got = placeholdersOf(value).toSet();
    if (need.length != got.length || !need.containsAll(got)) {
      broken[key] = [
        for (final p in need.difference(got)) '-$p',
        for (final p in got.difference(need)) '+$p',
      ].join(' ');
      continue;
    }
    strings[key] = value;
  }
  if (strings.isEmpty) throw TranslationError(tr('language.error.empty'));
  return TranslationFile(name, strings, broken, unknown);
}

/// "line 3, column 7" for an offset in [source].
String _position(Object? source, int offset) {
  if (source is! String) return '$offset';
  final before = source.substring(0, offset.clamp(0, source.length));
  final line = '\n'.allMatches(before).length + 1;
  final col = offset - (before.lastIndexOf('\n') + 1) + 1;
  return '$line:$col';
}
