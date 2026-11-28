// Language of the interface: choosing it, loading a translation from JSON,
// saving the English sample (Settings → Language, app/l10n/).
part of 'app_controller.dart';

/// A language in the list of the settings.
class LanguageOption {
  final String code, name;
  bool get builtin => builtinLanguages.containsKey(code);
  const LanguageOption(this.code, this.name);
}

extension AppControllerLanguage on AppController {
  String _languageFile(String code) =>
      '${paths.languages}${Platform.pathSeparator}$code.json';

  /// Built-in languages and the ones loaded before (languages/lang_*.json).
  /// Read once; loading or removing a translation reads the folder again.
  List<LanguageOption> languages() => _languages ??= _readLanguages();

  List<LanguageOption> _readLanguages() {
    final out = [for (final e in builtinLanguages.entries) LanguageOption(e.key, e.value)];
    final dir = Directory(paths.languages);
    final loaded = <LanguageOption>[];
    if (dir.existsSync()) {
      for (final f in dir.listSync().whereType<File>()) {
        final base = f.uri.pathSegments.last;
        if (!base.endsWith('.json')) continue;
        final code = base.substring(0, base.length - 5);
        if (!isCustomLanguageCode(code)) continue;
        final j = readJson(f.path);
        final name = j is Map && j['_language'] is String ? (j['_language'] as String).trim() : '';
        if (name.isNotEmpty) loaded.add(LanguageOption(code, name));
      }
    }
    loaded.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return [...out, ...loaded];
  }

  /// Name of the language chosen in the settings.
  String get languageName {
    final code = settings.language;
    return builtinLanguages[code] ?? languageFile?.language ?? code;
  }

  /// Puts the language of the settings into effect. A loaded language that
  /// cannot be read leaves the interface in English (the choice stays: the
  /// file may be fixed); [quiet] — no notification.
  void applyLanguage({bool quiet = false}) {
    final code = settings.language;
    languageFile = null;
    if (builtinLanguages.containsKey(code)) {
      L10n.useBuiltin(code);
      return;
    }
    if (!isCustomLanguageCode(code)) {
      settings.language = 'ru';
      L10n.useBuiltin('ru');
      return;
    }
    try {
      final f = File(_languageFile(code));
      if (!f.existsSync()) throw TranslationError(tr('language.error.read', {'detail': f.path}));
      final t = parseTranslation(f.readAsStringSync());
      languageFile = t;
      L10n.useCustom(code, t.strings);
    } catch (e) {
      L10n.useBuiltin('en');
      if (!quiet) {
        notify(tr('language.load.failed', {'language': code}), tr('language.load.failed.body', {'error': '$e'}),
            level: 'warn');
      }
    }
  }

  /// Switches the interface to [code] and remembers it.
  void setLanguage(String code) {
    if (code == settings.language && L10n.code == code) return;
    settings.language = code;
    applyLanguage();
    saveSettings();
    _rebuildAllWidgets();
  }

  /// "Export translation": the English sample with notes for translators.
  void exportTranslation() {
    final path = backend.pickFile(
        save: true,
        title: tr('language.export.dialog'),
        defaultName: 'SmartClicker-translation.json',
        ext: 'json');
    if (path == null) return;
    try {
      File(path).writeAsStringSync(exportTranslationSample());
      notify(tr('language.export.done'), tr('language.export.done.body', {'count': catalog.length, 'path': path}),
          level: 'ok');
    } catch (e) {
      notify(tr('language.export.failed'), '$e', level: 'error');
    }
  }

  /// "Load translation": checks the file; a good one is kept in the data
  /// folder and chosen. A bad one changes nothing: the language stays.
  void importTranslation() {
    final path = backend.pickFile(save: false, title: tr('language.import.dialog'), ext: 'json');
    if (path == null) return;
    importTranslationFile(path);
  }

  /// [importTranslation] for a file already chosen. Returns the error, or
  /// null when the language was loaded.
  String? importTranslationFile(String path) {
    final TranslationFile t;
    try {
      final f = File(path);
      if (f.lengthSync() > maxTranslationBytes) throw TranslationError(tr('language.error.tooBig'));
      final String text;
      try {
        text = utf8.decode(f.readAsBytesSync());
      } on FormatException catch (e) {
        throw TranslationError(tr('language.error.read', {'detail': e.message}));
      }
      t = parseTranslation(text);
    } catch (e) {
      final error = e is TranslationError ? e.message : tr('language.error.read', {'detail': '$e'});
      notify(tr('language.import.failed'),
          tr('language.import.failed.body', {'error': error, 'language': languageName}),
          level: 'error');
      return error;
    }
    try {
      Directory(paths.languages).createSync(recursive: true);
      File(_languageFile(t.code)).writeAsStringSync(t.toStoredJson());
      _languages = null;
    } catch (e) {
      final error = tr('language.error.read', {'detail': '$e'});
      notify(tr('language.import.failed'),
          tr('language.import.failed.body', {'error': error, 'language': languageName}),
          level: 'error');
      return error;
    }
    settings.language = t.code;
    applyLanguage();
    saveSettings();
    _rebuildAllWidgets();
    final keys = t.broken.keys.take(5).join(', ') + (t.broken.length > 5 ? ' …' : '');
    notify(
        tr('language.import.done', {'language': t.language}),
        tr('language.import.done.body', {'done': t.strings.length, 'total': t.total, 'missing': t.missing}) +
            (t.broken.isEmpty ? '' : tr('language.import.broken', {'count': t.broken.length, 'keys': keys})) +
            (t.unknown == 0 ? '' : tr('language.import.unknown', {'count': t.unknown})),
        level: t.broken.isEmpty ? 'ok' : 'warn');
    return null;
  }

  /// Deletes a loaded language; the interface becomes English if it was
  /// the chosen one.
  void removeTranslation(String code) {
    if (!isCustomLanguageCode(code)) return;
    try {
      final f = File(_languageFile(code));
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
    _languages = null;
    if (settings.language == code) {
      setLanguage('en');
    } else {
      _changed();
    }
  }

  /// Texts are read while building: after a language change every widget
  /// builds again (also the ones that do not listen to the controller).
  void _rebuildAllWidgets() {
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }

    WidgetsBinding.instance.rootElement?.visitChildren(mark);
    _changed();
  }
}
