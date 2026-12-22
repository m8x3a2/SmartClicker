// The "My notes" tab of the help: .md notes that also go into the AI prompt.

import '../../l10n/l10n.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../../core/storage/storage.dart';
import '../editor/code_editor.dart';
import '../widgets/name_dialog.dart';

/// All notes as one text (appended to the prompt for a neural network).
String notesAsText(AppPaths paths) {
  final dir = Directory(paths.notes);
  if (!dir.existsSync()) return '';
  final files = dir.listSync().whereType<File>().where(_isNote).toList()
    ..sort((a, b) => a.path.toLowerCase().compareTo(b.path.toLowerCase()));
  final out = StringBuffer();
  for (final f in files) {
    final body = f.readAsStringSync().trim();
    if (body.isNotEmpty) out.write('\n### ${_title(f)}\n$body\n');
  }
  return out.toString();
}

bool _isNote(File f) => f.path.toLowerCase().endsWith('.md');
String _title(File f) {
  final name = f.path.replaceAll('\\', '/').split('/').last;
  return name.replaceAll(RegExp(r'\.md$', caseSensitive: false), '');
}

/// "My notes" tab of the help: the user's own descriptions of scripts and
/// modules, kept as .md files; can be imported and exported.
class NotesPane extends StatefulWidget {
  final AppController app;
  const NotesPane({super.key, required this.app});

  @override
  State<NotesPane> createState() => _NotesPaneState();
}

class _NotesPaneState extends State<NotesPane> {
  final _text = CodeController();
  final _noLine = ValueNotifier<int>(0);
  List<String> _names = [];
  String? _current;
  Timer? _saveTimer;
  bool _loading = false;
  int _epoch = 0;

  AppController get app => widget.app;
  String get _dir => app.paths.notes;
  File _file(String name) => File('$_dir${Platform.pathSeparator}$name.md');

  @override
  void initState() {
    super.initState();
    _text.addListener(_changed);
    _reload();
    if (_names.isNotEmpty) _open(_names.first);
  }

  @override
  void dispose() {
    _flush();
    _text.dispose();
    _noLine.dispose();
    super.dispose();
  }

  void _reload() {
    final dir = Directory(_dir)..createSync(recursive: true);
    _names = dir.listSync().whereType<File>().where(_isNote).map(_title).toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  void _changed() {
    if (_loading || _current == null) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), _flush);
  }

  void _flush() {
    _saveTimer?.cancel();
    _saveTimer = null;
    final name = _current;
    if (name == null) return;
    try {
      _file(name).writeAsStringSync(_text.text);
    } catch (_) {}
  }

  void _open(String? name) {
    _flush();
    _loading = true;
    _current = name;
    _text.text = name == null ? '' : _file(name).readAsStringSync();
    _loading = false;
    _epoch++; // new editor = clean undo history
    if (mounted) setState(() {});
  }

  String? _validate(String raw, {String? except}) {
    final err = ScriptStore.validateName(raw, allowPath: false);
    if (err != null) return err;
    final name = raw.trim().toLowerCase();
    if (_names.any((n) => n.toLowerCase() == name && n != except)) {
      return tr('notes_pane.aNoteWithThatName');
    }
    return null;
  }

  String _freeName(String base) {
    var name = base, n = 2;
    while (_validate(name) != null && n < 1000) {
      name = '$base $n';
      n++;
    }
    return name;
  }

  Future<void> _create() async {
    final name = await askName(
      context,
      tr('notes_pane.newNote'),
      initial: _freeName(tr('notes_pane.note')),
      validate: _validate,
    );
    if (name == null) return;
    final n = name.trim();
    _file(n).writeAsStringSync('# $n\n\n');
    _reload();
    _open(n);
  }

  Future<void> _rename(String old) async {
    final name = await askName(
      context,
      tr('notes_pane.renameNote'),
      initial: old,
      validate: (s) => _validate(s, except: old),
    );
    if (name == null || name.trim() == old) return;
    _flush();
    _file(old).renameSync(_file(name.trim()).path);
    _reload();
    _open(name.trim());
  }

  Future<void> _delete(String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('notes_pane.delete', {'arg0': name})),
        content: Text(tr('notes_pane.thisCannotBeUndone')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('autorun_screen.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('guard_tab.delete'))),
        ],
      ),
    );
    if (ok != true) return;
    if (_current == name) {
      _saveTimer?.cancel();
      _current = null;
    }
    _file(name).deleteSync();
    _reload();
    _open(_current ?? (_names.isEmpty ? null : _names.first));
  }

  void _import() {
    final path = app.backend.pickFile(save: false, title: tr('notes_pane.importNoteMd'), ext: 'md');
    if (path == null) return;
    try {
      final src = File(path);
      final base = _title(src);
      final safe = base.replaceAll(RegExp(r'[<>:"/\\|?*]'), ' ').trim();
      final name = _freeName(safe.isEmpty ? tr('notes_pane.note') : safe);
      _file(name).writeAsStringSync(src.readAsStringSync());
      _reload();
      _open(name);
      app.notify(tr('notes_pane.noteAdded'), name, level: 'ok');
    } catch (e) {
      app.notify(tr('notes_pane.couldNotReadFile'), '$e', level: 'error');
    }
  }

  void _export(String name) {
    _flush();
    final path = app.backend.pickFile(
      save: true,
      title: tr('notes_pane.exportNote'),
      defaultName: '$name.md',
      ext: 'md',
    );
    if (path == null) return;
    try {
      _file(name).copySync(path);
      app.notify(tr('notes_pane.noteSaved'), path, level: 'ok');
    } catch (e) {
      app.notify(tr('notes_pane.couldNotSaveFile'), '$e', level: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    const muted = Color(0xFF8B92A1);
    final cur = _current;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _create,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(tr('notes_pane.new')),
                    ),
                    OutlinedButton.icon(
                      onPressed: _import,
                      icon: const Icon(Icons.file_open_outlined, size: 18),
                      label: Text(tr('notes_pane.importMd')),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _names.isEmpty
                    ? Padding(
                        padding: EdgeInsets.all(14),
                        child: Text(
                          tr('notes_pane.useNotesForScriptDetails'),
                          style: TextStyle(color: muted, fontSize: 12.5, height: 1.4),
                        ),
                      )
                    : ListView(
                        children: [
                          for (final n in _names)
                            ListTile(
                              dense: true,
                              selected: n == cur,
                              leading: const Icon(Icons.description_outlined, size: 18),
                              title: Text(n, overflow: TextOverflow.ellipsis),
                              onTap: () => _open(n),
                              trailing: PopupMenuButton<String>(
                                tooltip: tr('notes_pane.actions'),
                                icon: const Icon(Icons.more_vert, size: 18),
                                onSelected: (a) => switch (a) {
                                  'rename' => _rename(n),
                                  'export' => _export(n),
                                  _ => _delete(n),
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(value: 'rename', child: Text(tr('notes_pane.rename'))),
                                  PopupMenuItem(value: 'export', child: Text(tr('notes_pane.exportMd'))),
                                  PopupMenuItem(value: 'delete', child: Text(tr('guard_tab.delete'))),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: TextButton.icon(
                  onPressed: () => app.openFolder(_dir),
                  icon: const Icon(Icons.folder_open, size: 18),
                  label: Text(tr('notes_pane.notesFolder')),
                ),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: cur == null
              ? Center(
                  child: Text(tr('notes_pane.createANoteOrImport'), style: TextStyle(color: muted)),
                )
              : CodeEditor(
                  key: ValueKey('note$_epoch'),
                  controller: _text,
                  currentLine: _noLine,
                  errorLine: _noLine,
                  suggestions: false,
                  wrap: app.settings.codeWrap,
                  onWrap: app.toggleCodeWrap,
                  hoverHints: app.settings.hintHover,
                ),
        ),
      ],
    );
  }
}
