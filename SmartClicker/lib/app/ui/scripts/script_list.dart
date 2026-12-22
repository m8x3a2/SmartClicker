// Tree of scripts and folders on the left: open, drag to folders, context menus.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../../core/storage/storage.dart';
import '../new_script/new_script_dialog.dart';
import '../widgets/name_dialog.dart';
import 'share_dialogs.dart';
import 'ask_dialog.dart';
import '../history/script_stats_view.dart';
import 'trash_dialog.dart';
import 'search_dialog.dart';
import 'versions_dialog.dart';

class _Folder {
  final String path;
  final Map<String, _Folder> dirs = {};
  final List<String> scripts = [];
  _Folder(this.path);

  _Folder child(String name) => dirs.putIfAbsent(name, () => _Folder(path.isEmpty ? name : '$path/$name'));

  _Folder descend(String folderPath) {
    var node = this;
    if (folderPath.isEmpty) return node;
    for (final part in folderPath.split('/')) {
      node = node.child(part);
    }
    return node;
  }
}

class ScriptList extends StatelessWidget {
  final AppController app;
  const ScriptList(this.app, {super.key});

  String get _where => app.selectedFolder.isEmpty ? '' : tr('script_list.in', {'arg0': app.selectedFolder});

  Future<void> _create(BuildContext context) => showNewScript(context, app, where: _where);

  Future<void> _createFolder(BuildContext context) async {
    await askName(context, tr('script_list.newFolder', {'arg0': _where}), validate: app.createFolder);
  }

  void _menu(BuildContext context, String action) {
    switch (action) {
      case 'root':
        app.selectFolder('');
      case 'examples':
        app.restoreExamples();
      case 'checks':
        app.addCheckScripts();
      case 'search':
        showScriptSearch(context, app);
      case 'trash':
        showTrash(context, app);
      case 'clear':
        _confirmDeleteAll(context);
      case 'export':
        app.exportScripts();
      case 'import':
        importFromZip(context, app);
      case 'open':
        app.openFolder(app.paths.scripts);
    }
  }

  Future<String?> _popup(BuildContext context, Offset at, List<PopupMenuEntry<String>> items) =>
      showMenu<String>(
        context: context,
        position: RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy),
        items: items,
      );

  Future<bool> _confirm(BuildContext context, String title, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('guard_tab.delete'))),
          ],
        ),
      ) ==
      true;

  /// "Delete all scripts": asks first, offers an export to ZIP before it.
  Future<void> _confirmDeleteAll(BuildContext context) async {
    if (app.busy || app.scripts.isEmpty) return;
    final t = Theme.of(context);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.delete_forever, color: t.colorScheme.error),
        title: Text(tr('script_list.deleteAllScripts')),
        content: SizedBox(
          width: 420,
          child: Text(
            tr('script_list.moveAllScriptsAndFolders', {
              'arg0': app.scripts.length,
              'arg1': app.unsaved.isEmpty ? '' : tr('script_list.includingUnsavedEdits'),
            }),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'export'),
            child: Text(tr('script_list.exportZipFirst')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: t.colorScheme.error,
              foregroundColor: t.colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, 'delete'),
            child: Text(tr('script_list.deleteAll')),
          ),
        ],
      ),
    );
    if (v == 'export') {
      app.exportScripts();
      if (context.mounted) await _confirmDeleteAll(context); // ask again after the export
    } else if (v == 'delete') {
      app.deleteAllScripts();
    }
  }

  /// Lets the user choose a destination folder; returns null if cancelled.
  Future<String?> _chooseFolder(BuildContext context) => showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(tr('script_list.moveToFolder')),
      children: [
        for (final f in ['', ...app.folders])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, f),
            child: Row(
              children: [
                const Icon(Icons.folder, size: 18, color: Color(0xFFE0A66A)),
                const SizedBox(width: 10),
                Flexible(child: Text(f.isEmpty ? tr('script_list.rootFolder') : f)),
              ],
            ),
          ),
      ],
    ),
  );

  Future<void> _scriptMenu(BuildContext context, Offset at, String script) async {
    if (app.busy) return;
    final base = ScriptStore.baseOf(script);
    final v = await _popup(context, at, [
      PopupMenuItem(value: 'open', child: Text(tr('script_list.open'))),
      PopupMenuItem(value: 'rename', child: Text(tr('script_list.rename'))),
      PopupMenuItem(value: 'move', child: Text(tr('script_list.moveToFolder1046'))),
      PopupMenuItem(value: 'copy', child: Text(tr('script_list.duplicate'))),
      PopupMenuItem(value: 'share', child: Text(tr('script_list.shareZipWithPictures'))),
      PopupMenuItem(value: 'answers', child: Text(tr('script_list.answersAsk'))),
      PopupMenuItem(value: 'versions', child: Text(tr('script_list.previousVersions'))),
      PopupMenuItem(value: 'stats', child: Text(tr('script_list.runStatistics'))),
      PopupMenuDivider(),
      PopupMenuItem(value: 'delete', child: Text(tr('script_list.delete'))),
    ]);
    if (v == null || !context.mounted) return;
    switch (v) {
      case 'open':
        app.open(script);
      case 'rename':
        await askName(
          context,
          tr('script_list.rename1053', {'arg0': base}),
          initial: script,
          validate: (n) => app.renameScript(script, n),
        );
      case 'move':
        final folder = await _chooseFolder(context);
        if (folder == null) return;
        final err = app.moveScript(script, folder);
        if (err != null) app.notify(tr('script_list.moveFailed'), err, level: 'warn');
      case 'copy':
        app.duplicate(script);
      case 'share':
        await shareScriptDialog(context, app, script);
      case 'answers':
        final (asks, initial) = app.answersOf(script);
        if (asks.isEmpty) {
          app.notify(tr('script_list.noQuestions'), tr('script_list.doesNotCallAsk', {'arg0': script}));
          return;
        }
        final got = await showAskDialog(context, script, asks, initial, saveOnly: true);
        if (got != null) app.saveAnswers(script, got);
      case 'versions':
        await showVersions(context, app, script);
      case 'stats':
        await showScriptStats(context, app, script);
      case 'delete':
        if (await _confirm(
          context,
          tr('script_list.deleteScript'),
          tr('script_list.moveToTrashForDays', {'arg0': script}),
        )) {
          app.deleteScript(script);
        }
    }
  }

  Future<void> _folderMenu(BuildContext context, Offset at, String path) async {
    if (app.busy) return;
    final v = await _popup(context, at, [
      PopupMenuItem(value: 'script', child: Text(tr('script_list.newScriptHere'))),
      PopupMenuItem(value: 'folder', child: Text(tr('script_list.newFolderHere'))),
      PopupMenuItem(value: 'rename', child: Text(tr('script_list.rename'))),
      const PopupMenuDivider(),
      PopupMenuItem(
        value: 'dry',
        enabled: app.scriptsIn(path).isNotEmpty,
        child: Text(
          isChecksFolder(path)
              ? tr('script_list.runAllTestsWithoutClicks')
              : tr('script_list.dryRunAllScriptsIn'),
        ),
      ),
      const PopupMenuDivider(),
      PopupMenuItem(value: 'delete', child: Text(tr('script_list.delete'))),
    ]);
    if (v == null || !context.mounted) return;
    switch (v) {
      case 'script':
        app.selectFolder(path);
        await _create(context);
      case 'folder':
        app.selectFolder(path);
        await _createFolder(context);
      case 'dry':
        app.runFolderDry(path);
      case 'rename':
        await askName(
          context,
          tr('script_list.renameFolder'),
          initial: ScriptStore.baseOf(path),
          validate: (n) => app.renameFolder(path, n),
        );
      case 'delete':
        final count = app.scriptsIn(path).length;
        if (await _confirm(
          context,
          tr('script_list.deleteFolder'),
          count == 0
              ? tr('script_list.deleteEmptyFolder', {'arg0': path})
              : tr('script_list.moveAndItsScriptsTo', {'arg0': path, 'arg1': count}),
        )) {
          app.deleteFolder(path);
        }
    }
  }

  /// Drag and drop: a script dropped on a folder (or on a script inside
  /// it) moves there.
  void _moveTo(String script, String folder) {
    if (ScriptStore.folderOf(script) == folder) return;
    final err = app.moveScript(script, folder);
    if (err != null) app.notify(tr('script_list.moveFailed'), err, level: 'warn');
  }

  Widget _dropTarget(String folder, Widget Function(bool over) build) => DragTarget<String>(
    onWillAcceptWithDetails: (_) => true,
    onAcceptWithDetails: (d) => _moveTo(d.data, folder),
    builder: (_, candidates, _) =>
        build(candidates.isNotEmpty && ScriptStore.folderOf(candidates.first ?? '') != folder),
  );

  List<Widget> _rows(BuildContext context, _Folder node, int depth) {
    final scheme = Theme.of(context).colorScheme;
    final out = <Widget>[];
    Widget row({
      required IconData icon,
      required String label,
      required bool selected,
      required VoidCallback? onTap,
      required void Function(Offset at) onMenu,
      Widget? leading,
      bool dropHover = false,
      bool bold = false,
    }) => InkWell(
      onTap: onTap,
      onSecondaryTapUp: (d) => onMenu(d.globalPosition),
      child: Container(
        color: dropHover
            ? scheme.primary.withValues(alpha: 0.32)
            : selected
            ? scheme.primary.withValues(alpha: 0.14)
            : null,
        padding: EdgeInsets.fromLTRB(8.0 + depth * 14, 6, 8, 6),
        child: Row(
          children: [
            SizedBox(width: 18, child: leading),
            Icon(icon, size: 17, color: bold ? const Color(0xFFE0A66A) : null),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
                  color: selected && !bold ? scheme.primary : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final dirNames = node.dirs.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    for (final name in dirNames) {
      final dir = node.dirs[name]!;
      final open = !app.collapsed.contains(dir.path);
      out.add(
        _dropTarget(
          dir.path,
          (over) => row(
            icon: open ? Icons.folder_open : Icons.folder,
            label: name,
            bold: true,
            dropHover: over,
            selected: app.selectedFolder == dir.path && ScriptStore.folderOf(app.current ?? '') != dir.path,
            leading: Icon(open ? Icons.expand_more : Icons.chevron_right, size: 16),
            onTap: () => app.toggleFolder(dir.path),
            onMenu: (at) => _folderMenu(context, at, dir.path),
          ),
        ),
      );
      if (open) out.addAll(_rows(context, dir, depth + 1));
    }
    for (final script in node.scripts) {
      final line = row(
        icon: Icons.description_outlined,
        label:
            ScriptStore.baseOf(script) +
            (app.settings.scriptKeys[script] == null
                ? ''
                : '  [${app.settings.scriptKeys[script]!.toUpperCase()}]') +
            (app.isUnsaved(script) ? '  ●' : ''),
        selected: script == app.current,
        onTap: app.busy ? null : () => app.open(script),
        onMenu: (at) => _scriptMenu(context, at, script),
      );
      out.add(
        _dropTarget(
          node.path,
          (_) => Draggable<String>(
            data: script,
            maxSimultaneousDrags: app.busy ? 0 : 1,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(6),
              color: const Color(0xFF2B3A55),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.description_outlined, size: 16),
                    const SizedBox(width: 6),
                    Text(ScriptStore.baseOf(script), style: const TextStyle(fontSize: 13.5)),
                  ],
                ),
              ),
            ),
            child: line,
          ),
        ),
      );
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final root = _Folder('');
    for (final f in app.folders) {
      root.descend(f);
    }
    for (final sc in app.scripts) {
      root.descend(ScriptStore.folderOf(sc)).scripts.add(sc);
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 2, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('command_palette.scripts'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: tr('script_list.newScript', {'arg0': _where}),
                icon: const Icon(Icons.note_add_outlined, size: 20),
                visualDensity: VisualDensity.compact,
                onPressed: app.busy ? null : () => _create(context),
              ),
              IconButton(
                tooltip: tr('script_list.newFolder', {'arg0': _where}),
                icon: const Icon(Icons.create_new_folder_outlined, size: 20),
                visualDensity: VisualDensity.compact,
                onPressed: app.busy ? null : () => _createFolder(context),
              ),
              PopupMenuButton<String>(
                tooltip: tr('script_list.more'),
                icon: const Icon(Icons.more_vert, size: 20),
                enabled: !app.busy,
                onSelected: (v) => _menu(context, v),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'root', child: Text(tr('script_list.createAtRoot'))),
                  PopupMenuItem(value: 'examples', child: Text(tr('command_palette.restoreExamples'))),
                  PopupMenuItem(value: 'checks', child: Text(tr('command_palette.addSettingsTestScripts'))),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'search', child: Text(tr('script_list.searchAllScriptsCtrlShift'))),
                  PopupMenuItem(value: 'trash', child: Text(tr('script_list.trashDays'))),
                  PopupMenuItem(value: 'clear', child: Text(tr('script_list.deleteAllScripts1072'))),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'export', child: Text(tr('command_palette.exportAllScriptsToZip'))),
                  PopupMenuItem(value: 'import', child: Text(tr('command_palette.importFromZip'))),
                  PopupMenuDivider(),
                  PopupMenuItem(value: 'open', child: Text(tr('script_list.openFolderOnDisk'))),
                ],
              ),
            ],
          ),
        ),
        // Dropping a script on the empty space moves it out of its folder.
        Expanded(
          child: _dropTarget(
            '',
            (over) => Container(
              foregroundDecoration: over
                  ? BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2))
                  : null,
              child: ListView(children: _rows(context, root, 0)),
            ),
          ),
        ),
      ],
    );
  }
}
