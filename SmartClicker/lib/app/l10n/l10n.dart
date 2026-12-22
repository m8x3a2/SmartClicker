// Interface texts by stable keys: tr('mini.run'), tr('toast.saved', {'name': n}).
// Russian and English are built in (catalog_*.dart); other languages come
// from JSON files (translation_file.dart). Pure Dart: no Flutter here.

import 'catalog.dart';

export 'catalog.dart' show Msg, catalog;

/// Built-in languages: code -> name in that language.
const builtinLanguages = <String, String>{'ru': 'Русский', 'en': 'English'};

/// `{name}` — a value put into the text; a translation must keep it as is.
final placeholderPattern = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)\}');

/// The placeholders of [text], in order of appearance, without repeats.
List<String> placeholdersOf(String text) => [
  ...{for (final m in placeholderPattern.allMatches(text)) m[0]!},
];

/// The language of the interface now.
class L10n {
  L10n._();

  // Rebuild derived lists and lookup tables on the next access after a switch.
  static final _cache = <String, Object>{};
  static T memo<T extends Object>(String key, T Function() build) => _cache.putIfAbsent(key, build) as T;

  static String _code = 'ru';

  /// A loaded language: key -> text (only the strings it translates).
  static Map<String, String> _custom = const {};

  /// 'ru', 'en' or the code of a loaded language (see AppController.languages).
  static String get code => _code;

  static bool get isBuiltin => builtinLanguages.containsKey(_code);

  static void useBuiltin(String code) {
    _cache.clear();
    _code = builtinLanguages.containsKey(code) ? code : 'ru';
    _custom = const {};
  }

  /// A loaded language; strings it lacks are shown in English.
  static void useCustom(String code, Map<String, String> strings) {
    _cache.clear();
    _code = code;
    _custom = Map.unmodifiable(strings);
  }

  /// The text of [key] in the current language: a loaded language falls
  /// back to English, English to Russian, an unknown key shows itself.
  static String text(String key) {
    final m = catalog[key];
    if (_code == 'ru') return m?.ru ?? key;
    if (!isBuiltin) {
      final t = _custom[key];
      if (t != null) return t;
    }
    if (m == null) return key;
    return m.en.isEmpty ? m.ru : m.en;
  }

  static bool has(String key) => catalog.containsKey(key);
}

/// The text of [key] with the values of [args] put into its `{placeholders}`.
String tr(String key, [Map<String, Object?> args = const {}]) {
  return _fill(L10n.text(key), args);
}

/// Only built-in resources may supply executable script fragments.
String builtinTr(String key, [Map<String, Object?> args = const {}]) {
  final entry = catalog[key]!;
  return _fill(L10n.code == 'ru' ? entry.ru : entry.en, args);
}

String _fill(String s, Map<String, Object?> args) {
  if (args.isEmpty) return s;
  return s.replaceAllMapped(placeholderPattern, (m) {
    final k = m[1]!;
    return args.containsKey(k) ? '${args[k]}' : m[0]!;
  });
}
