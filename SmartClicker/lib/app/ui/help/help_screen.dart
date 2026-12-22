// The "Help" page: list of guides, the text viewer and the prompt for an AI chat.
// The texts themselves are in app/help/.

import '../../l10n/l10n.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../../help/help_texts.dart';
import '../../help/guides_en.dart' as en;
import '../../../core/storage/storage.dart';
import '../../../core/storage/settings_patch.dart';
import '../../../core/storage/zip.dart';
import '../editor/code_editor.dart';
import '../notes/notes_pane.dart';
import '../widgets/page_parts.dart';

/// One section of the help: a text shown in the code viewer, or (when
/// [text] is null) the user's notes.
class HelpSection {
  final String title, subtitle;
  final IconData icon;
  final String? text;
  const HelpSection(this.title, this.subtitle, this.icon, this.text);
}

/// Sections of the help, in the order they are listed. New guides go here.
List<HelpSection> get helpSections => L10n.memo(
  'helpSections',
  () => <HelpSection>[
    HelpSection(
      tr('help_screen.overview'),
      tr('help_screen.whatSmartclickerCanDo'),
      Icons.auto_awesome_outlined,
      (L10n.code == 'ru' ? featuresGuide : en.featuresGuide),
    ),
    HelpSection(
      tr('help_screen.whereToFindThings'),
      tr('help_screen.anOverviewOfTheControls'),
      Icons.map_outlined,
      (L10n.code == 'ru' ? appGuide : en.appGuide),
    ),
    HelpSection(
      tr('help_screen.gettingStarted'),
      tr('help_screen.firstStepsRecordingAndShortcuts'),
      Icons.school_outlined,
      (L10n.code == 'ru' ? beginnerGuide : en.beginnerGuide),
    ),
    HelpSection(
      tr('help_screen.blockEditor'),
      tr('help_screen.buildScriptsWithTheMouse'),
      Icons.extension_outlined,
      (L10n.code == 'ru' ? blocksGuide : en.blocksGuide),
    ),
    HelpSection(
      tr('help_screen.picturesAndText'),
      tr('help_screen.findAButtonOrRead'),
      Icons.image_search,
      (L10n.code == 'ru' ? imageGuide : en.imageGuide),
    ),
    HelpSection(
      tr('reports.textRecognition'),
      tr('help_screen.regionsCoordinatesAndTimedReads'),
      Icons.document_scanner_outlined,
      (L10n.code == 'ru' ? ocrGuide : en.ocrGuide),
    ),
    HelpSection(
      tr('help_screen.aiMessages'),
      tr('help_screen.reviewAndSendGeneratedText'),
      Icons.smart_toy_outlined,
      (L10n.code == 'ru' ? aiMessageGuide : en.aiMessageGuide),
    ),
    HelpSection(
      tr('help_screen.usageExamples'),
      tr('help_screen.filesAiAndExternalRuns'),
      Icons.lightbulb_outline,
      (L10n.code == 'ru' ? usageGuide : en.usageGuide),
    ),
    HelpSection(
      tr('help_screen.commonMistakes'),
      tr('help_screen.troubleshooting'),
      Icons.report_problem_outlined,
      (L10n.code == 'ru' ? commonMistakes : en.commonMistakes),
    ),
    HelpSection(
      tr('help_screen.languageReference'),
      tr('help_screen.syntaxAndCommands'),
      Icons.menu_book_outlined,
      (L10n.code == 'ru' ? languageReference : en.languageReference),
    ),
    HelpSection(
      tr('help_screen.myNotes'),
      tr('help_screen.includedInTheAiPrompt'),
      Icons.sticky_note_2_outlined,
      null,
    ),
  ],
);

/// Text for the AI chat: the language, typical mistakes, the guide on
/// pictures and text, and the user's notes.
String aiPrompt(AppPaths paths, {Settings? settings}) {
  final notes = notesAsText(paths);
  final keys = settings == null
      ? ''
      : tr('help_screen.applicationSettingsForSettingsFrom', {'arg0': settingsKeysText(settings)});
  return tr('help_screen.task', {
    'arg0': (L10n.code == 'ru' ? aiPromptHeader : en.aiPromptHeader),
    'arg1': (L10n.code == 'ru' ? languageReference : en.languageReference),
    'arg2': (L10n.code == 'ru' ? commonMistakes : en.commonMistakes),
    'arg3': (L10n.code == 'ru' ? imageGuide : en.imageGuide),
    'arg4': (L10n.code == 'ru' ? usageGuide : en.usageGuide),
    'arg5': (L10n.code == 'ru' ? appGuide : en.appGuide),
    'arg6': keys,
    'arg7': notes.isEmpty ? '' : tr('help_screen.userNotesScriptsFunctionsCoordinates', {'arg0': notes}),
  });
}

/// Every guide as its own .md file and the whole prompt for an AI chat —
/// for «Выгрузить всю справку в ZIP».
Map<String, List<int>> helpArchive(AppPaths paths, {Settings? settings}) {
  String two(int n) => n.toString().padLeft(2, '0');
  // A loaded translation can supply titles, but never a path inside the ZIP.
  String safeName(String name) => name.replaceAll(':', ' -').replaceAll(RegExp(r'[\\/<>"|?*\x00-\x1f]'), '_');
  var n = 0;
  return {
    for (final s in helpSections)
      if (s.text != null) '${two(++n)} ${safeName(s.title)}.md': utf8.encode(s.text!.trim()),
    safeName(tr('help_screen.aiPromptMd')): utf8.encode(aiPrompt(paths, settings: settings)),
  };
}

class HelpPage extends StatefulWidget {
  final AppController app;
  const HelpPage({super.key, required this.app});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  // The help texts are shown in the code viewer: same colours as in the
  // editor, search (Ctrl+F) and hints under the mouse. Created on first
  // view.
  final _pages = <int, CodeController>{};
  final _noLine = ValueNotifier<int>(0);
  int _current = 0;

  AppController get app => widget.app;

  @override
  void dispose() {
    for (final c in _pages.values) {
      c.dispose();
    }
    _noLine.dispose();
    super.dispose();
  }

  Widget _body(int i) {
    final text = helpSections[i].text;
    if (text == null) return NotesPane(app: app);
    final c = _pages[i] ??= CodeController();
    if (c.text != text.trim()) c.text = text.trim();
    return ListenableBuilder(
      key: ValueKey(i),
      listenable: app,
      builder: (_, _) => CodeEditor(
        controller: c,
        currentLine: _noLine,
        errorLine: _noLine,
        readOnly: true,
        viewer: true,
        wrap: app.settings.codeWrap,
        onWrap: app.toggleCodeWrap,
        hoverHints: app.settings.hintHover,
      ),
    );
  }

  void _copyPrompt() {
    Clipboard.setData(ClipboardData(text: aiPrompt(app.paths, settings: app.settings)));
    final notes = notesAsText(app.paths);
    app.notify(
      tr('help_screen.promptCopied'),
      tr('help_screen.pasteItIntoAnAi', {
        'arg0': notes.isEmpty ? '' : tr('help_screen.yourNotesAreIncluded'),
      }),
      level: 'ok',
    );
  }

  void _exportZip() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    final path = app.backend.pickFile(
      save: true,
      title: tr('help_screen.exportHelp'),
      defaultName: tr('help_screen.smartclickerHelpZip', {
        'arg0': d.year,
        'arg1': two(d.month),
        'arg2': two(d.day),
      }),
    );
    if (path == null) return;
    try {
      final files = helpArchive(app.paths, settings: app.settings);
      File(path).writeAsBytesSync(zipEncode(files));
      app.notify(
        tr('help_screen.helpExported'),
        tr('help_screen.files', {'arg0': files.length, 'arg1': path}),
        level: 'ok',
      );
    } catch (e) {
      app.notify(tr('help_screen.couldNotExportHelp'), '$e', level: 'error');
    }
  }

  void _toggleList() {
    app.settings.helpCollapsed = !app.settings.helpCollapsed;
    app.saveSettings();
    setState(() {});
  }

  /// Wide window, list folded: a strip of section icons.
  Widget _rail(ColorScheme cs) => SizedBox(
    width: 52,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      children: [
        IconButton(
          tooltip: tr('help_screen.showSections'),
          icon: const Icon(Icons.keyboard_double_arrow_right),
          onPressed: _toggleList,
        ),
        const Divider(height: 8),
        for (var i = 0; i < helpSections.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: IconButton(
              tooltip: '${helpSections[i].title} — ${helpSections[i].subtitle}',
              isSelected: i == _current,
              style: IconButton.styleFrom(
                backgroundColor: i == _current ? cs.secondaryContainer : null,
                foregroundColor: i == _current ? cs.onSecondaryContainer : null,
              ),
              icon: Icon(helpSections[i].icon),
              onPressed: () => setState(() => _current = i),
            ),
          ),
      ],
    ),
  );

  /// Wide window: the list of sections on the left.
  Widget _sideList(ColorScheme cs) => SizedBox(
    width: 250,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      children: [
        Row(
          children: [
            const SizedBox(width: 8),
            Text(tr('help_screen.sections'), style: TextStyle(color: cs.onSurfaceVariant)),
            const Spacer(),
            IconButton(
              tooltip: tr('help_screen.collapseTheListToMake'),
              icon: const Icon(Icons.keyboard_double_arrow_left),
              onPressed: _toggleList,
            ),
          ],
        ),
        for (var i = 0; i < helpSections.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: ListTile(
              dense: true,
              selected: i == _current,
              selectedTileColor: cs.secondaryContainer,
              selectedColor: cs.onSecondaryContainer,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: Icon(helpSections[i].icon),
              title: Text(helpSections[i].title),
              subtitle: Text(helpSections[i].subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => setState(() => _current = i),
            ),
          ),
      ],
    ),
  );

  /// Narrow window (phone): a drop-down with the sections at the top.
  Widget _picker() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: DropdownButtonFormField<int>(
      initialValue: _current,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: tr('help_screen.helpSection'),
        border: OutlineInputBorder(),
        isDense: true,
      ),
      items: [
        for (var i = 0; i < helpSections.length; i++)
          DropdownMenuItem(
            value: i,
            child: Row(
              children: [
                Icon(helpSections[i].icon, size: 20),
                const SizedBox(width: 10),
                Flexible(child: Text(helpSections[i].title, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _current = v);
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 720;
        final copy = wide
            ? FilledButton.icon(
                icon: const Icon(Icons.smart_toy_outlined),
                label: Text(tr('help_screen.copyAiPrompt')),
                onPressed: _copyPrompt,
              )
            : IconButton.filled(
                tooltip: tr('help_screen.copyAiPrompt'),
                icon: const Icon(Icons.smart_toy_outlined),
                onPressed: _copyPrompt,
              );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pageHeader(
              tr('help_screen.help'),
              actions: [
                Tooltip(
                  message: tr('help_screen.exportGuidesAndTheAi'),
                  child: wide
                      ? OutlinedButton.icon(
                          icon: const Icon(Icons.download_outlined),
                          label: Text(tr('help_screen.exportZip')),
                          onPressed: _exportZip,
                        )
                      : IconButton(icon: const Icon(Icons.download_outlined), onPressed: _exportZip),
                ),
                const SizedBox(width: 8),
                copy,
              ],
            ),
            if (!wide) _picker(),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        app.settings.helpCollapsed ? _rail(cs) : _sideList(cs),
                        VerticalDivider(width: 1, color: cs.outlineVariant),
                        Expanded(child: _body(_current)),
                      ],
                    )
                  : _body(_current),
            ),
          ],
        );
      },
    );
  }
}
