// The «Буфер» page: history of the clipboard — search, pin, copy back, paste
// into the window the hotkey was pressed in, several at once or one by one.

import '../../l10n/l10n.dart';

import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/storage/clip_history.dart';
import '../../state/app_controller.dart';
import '../editor/code_editor.dart' show codeStyle;
import '../widgets/hotkey_dialog.dart';
import '../widgets/page_parts.dart';

class ClipboardPage extends StatefulWidget {
  final AppController app;
  const ClipboardPage({super.key, required this.app});

  @override
  State<ClipboardPage> createState() => _ClipboardPageState();
}

class _ClipboardPageState extends State<ClipboardPage> {
  final _search = TextEditingController();
  final Set<String> _picked = {}; // ids, in the order of picking
  final List<String> _order = [];

  AppController get app => widget.app;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ClipItem> _visible() {
    final q = _search.text.trim().toLowerCase();
    final all = app.clips.items;
    if (q.isEmpty) return all;
    return [
      for (final i in all)
        if (i.title.toLowerCase().contains(q) || (i.text ?? '').toLowerCase().contains(q)) i,
    ];
  }

  List<ClipItem> _pickedItems() {
    final byId = {for (final i in app.clips.items) i.id: i};
    return [for (final id in _order) ?byId[id]];
  }

  void _toggle(ClipItem i) => setState(() {
    if (_picked.remove(i.id)) {
      _order.remove(i.id);
    } else {
      _picked.add(i.id);
      _order.add(i.id);
    }
  });

  String _size(int b) => b < 1024
      ? tr('clipboard_screen.b', {'arg0': b})
      : b < 1048576
      ? tr('clipboard_screen.kb', {'arg0': (b / 1024).toStringAsFixed(1)})
      : tr('clipboard_screen.mb', {'arg0': (b / 1048576).toStringAsFixed(1)});

  Future<void> _limits() async {
    final items = TextEditingController(text: '${app.settings.clipMaxItems}');
    final mb = TextEditingController(text: '${app.settings.clipMaxMb}');
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('clipboard_screen.historyLimits')),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: items,
                decoration: InputDecoration(labelText: tr('clipboard_screen.maximumEntries')),
              ),
              TextField(
                controller: mb,
                decoration: InputDecoration(labelText: tr('clipboard_screen.maximumMegabytes')),
              ),
              const SizedBox(height: 10),
              Text(
                tr('clipboard_screen.olderEntriesAreRemovedAutomatically'),
                style: TextStyle(color: mutedText, fontSize: 12.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('autorun_screen.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('autorun_screen.save'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final n = int.tryParse(items.text.trim()) ?? app.settings.clipMaxItems;
    final m = int.tryParse(mb.text.trim()) ?? app.settings.clipMaxMb;
    if (n > 1000 || m > 200) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(tr('clipboard_screen.largeHistory')),
          content: Text(tr('clipboard_screen.moreThanEntriesOrMb')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('clipboard_screen.no'))),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(tr('clipboard_screen.yesApply')),
            ),
          ],
        ),
      );
      if (sure != true) return;
    }
    app.setClipLimits(items: n, mb: m);
  }

  /// What was pasted in the "one by one" mode: put back or throw away.
  Future<void> _trash() => showDialog<void>(
    context: context,
    builder: (c) => ListenableBuilder(
      listenable: app.clipVersion,
      builder: (c, _) {
        final trash = app.clips.trash;
        return AlertDialog(
          title: Text(tr('clipboard_screen.clipboardQueue', {'arg0': trash.length})),
          content: SizedBox(
            width: 520,
            height: 380,
            child: trash.isEmpty
                ? Center(
                    child: Text(
                      tr('clipboard_screen.emptyAddItemsForSequential'),
                      style: TextStyle(color: mutedText),
                    ),
                  )
                : ListView(
                    children: [
                      for (final i in trash)
                        ListTile(
                          dense: true,
                          title: Text(i.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(timeStamp(i.at), style: const TextStyle(color: mutedText)),
                          trailing: TextButton(
                            onPressed: () => app.restoreClip(i),
                            child: Text(tr('clipboard_screen.restore')),
                          ),
                        ),
                    ],
                  ),
          ),
          actions: [
            TextButton(
              onPressed: trash.isEmpty ? null : app.emptyClipTrash,
              child: Text(tr('clipboard_screen.clearQueue')),
            ),
            FilledButton(onPressed: () => Navigator.pop(c), child: Text(tr('clipboard_screen.close'))),
          ],
        );
      },
    ),
  );

  Future<void> _assignKey() async {
    final combo = await captureHotkey(context, app);
    if (combo == null) return;
    if (app.hotkeyTaken(combo, app.settings.clipKey)) {
      app.notify(
        tr('clipboard_screen.shortcutInUse'),
        tr('clipboard_screen.isAlreadyAssignedToAn', {'arg0': combo.toUpperCase()}),
        level: 'warn',
      );
      return;
    }
    app.settings.clipKey = combo;
    app.saveSettings();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, app.clipVersion]),
      builder: (context, _) {
        final on = app.settings.clipHistory;
        final items = _visible();
        final picked = _pickedItems();
        final target = app.clipTarget;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pageHeader(
              tr('clipboard.clipboard'),
              actions: [
                Text(
                  tr('clipboard_screen.rememberWhatICopy'),
                  style: TextStyle(color: on ? null : mutedText),
                ),
                const SizedBox(width: 8),
                Switch(value: on, onChanged: app.setClipHistory),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
              child: Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    tr('clipboard_screen.showHistory'),
                    style: const TextStyle(color: mutedText, fontSize: 12.5),
                  ),
                  OutlinedButton(onPressed: _assignKey, child: Text(app.settings.clipKey.toUpperCase())),
                  TextButton.icon(
                    onPressed: _limits,
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text(
                      tr('clipboard_screen.keepItemsMbUsedItems', {
                        'arg0': app.settings.clipMaxItems,
                        'arg1': app.settings.clipMaxMb,
                        'arg2': app.clips.items.length,
                        'arg3': _size(app.clips.totalBytes),
                      }),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: app.clips.items.isEmpty ? null : app.clearClips,
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: Text(tr('clipboard_screen.clearUnpinned')),
                  ),
                  TextButton.icon(
                    onPressed: _trash,
                    icon: const Icon(Icons.restore_from_trash_outlined, size: 18),
                    label: Text(tr('clipboard_screen.queue', {'arg0': app.clips.trash.length})),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 20, 4),
              child: Row(
                children: [
                  Switch(value: app.settings.clipOneByOne, onChanged: on ? app.setClipOneByOne : null),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      app.settings.clipOneByOne
                          ? tr('clipboard_screen.pressToPasteInOrder', {
                              'arg0': app.settings.clipKey.toUpperCase(),
                              'arg1': app.clips.nextInLine == null
                                  ? tr('clipboard_screen.historyIsEmpty')
                                  : '«${app.clips.nextInLine!.title}»',
                            })
                          : tr('clipboard_screen.disableSequentialPasteOpensThis', {
                              'arg0': app.settings.clipKey.toUpperCase(),
                            }),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            if (!on)
              Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  tr('clipboard_screen.enableToSaveClipboardContents'),
                  style: TextStyle(color: mutedText, fontSize: 12.5),
                ),
              ),
            if (target != null)
              Container(
                color: const Color(0xFF24405F),
                padding: const EdgeInsets.fromLTRB(20, 6, 12, 6),
                child: Row(
                  children: [
                    const Icon(Icons.input, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('clipboard_screen.clickPasteBesideAnEntry', {
                          'arg0': target.title.isEmpty ? target.process : target.title,
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            if (app.clipQueue.isNotEmpty)
              Container(
                color: const Color(0xFF1F4A3A),
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr('clipboard_screen.queueOfLeftPressIn', {
                          'arg0': app.clipQueue.length,
                          'arg1': app.clipQueueTotal,
                          'arg2': app.settings.clipKey.toUpperCase(),
                        }),
                      ),
                    ),
                    TextButton(onPressed: app.stopClipQueue, child: Text(tr('clipboard_screen.stop'))),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  isDense: true,
                  prefixIcon: Icon(Icons.search, size: 18),
                  hintText: tr('clipboard_screen.search'),
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        on
                            ? tr('clipboard_screen.copySomethingToStart')
                            : tr('clipboard_screen.historyDisabled'),
                        style: const TextStyle(color: mutedText),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      itemCount: items.length,
                      itemBuilder: (_, n) => _tile(items[n], target != null),
                    ),
            ),
            // Below the list: appearing above it would move the rows under the mouse.
            if (picked.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
                child: Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      tr('clipboard_screen.selected', {'arg0': picked.length}),
                      style: const TextStyle(color: mutedText),
                    ),
                    FilledButton.tonal(
                      onPressed: () => app.pasteClipsAtOnce(picked),
                      child: Text(
                        target == null ? tr('clipboard_screen.copyAll') : tr('clipboard_screen.pasteAll'),
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () {
                        app.startClipQueue(picked);
                        setState(() {
                          _picked.clear();
                          _order.clear();
                        });
                      },
                      child: Text(tr('clipboard_screen.pasteInOrder')),
                    ),
                    TextButton(
                      onPressed: () {
                        app.removeClips(picked);
                        setState(() {
                          _picked.clear();
                          _order.clear();
                        });
                      },
                      child: Text(tr('guard_tab.delete')),
                    ),
                    TextButton(
                      onPressed: () => setState(() {
                        _picked.clear();
                        _order.clear();
                      }),
                      child: Text(tr('clipboard_screen.clearSelection')),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _tile(ClipItem i, bool hasTarget) {
    final picked = _picked.contains(i.id);
    final order = picked ? _order.indexOf(i.id) + 1 : 0;
    final leading = switch (i.kind) {
      'image' => SizedBox(
        width: 56,
        height: 40,
        child: Image.file(
          File(app.clips.imagePath(i)),
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported),
        ),
      ),
      'files' => const SizedBox(width: 56, child: Icon(Icons.insert_drive_file_outlined)),
      _ => const SizedBox(width: 56, child: Icon(Icons.notes)),
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      color: picked ? const Color(0xFF2A3550) : null,
      child: InkWell(
        onTap: () => _toggle(i),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
          child: Row(
            children: [
              SizedBox(
                width: 26,
                child: picked
                    ? CircleAvatar(radius: 11, child: Text('$order', style: const TextStyle(fontSize: 11)))
                    : const Icon(Icons.radio_button_unchecked, size: 18, color: mutedText),
              ),
              leading,
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: i.kind == 'text' ? codeStyle.copyWith(fontSize: 12.5) : null,
                    ),
                    Text(
                      '${timeStamp(i.at)}${i.bytes > 0 ? ' · ${_size(i.bytes)}' : ''}'
                      '${i.kind == 'files' ? tr('clipboard_screen.fileS', {'arg0': i.files!.length}) : ''}',
                      style: const TextStyle(color: mutedText, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: i.pinned ? tr('clipboard_screen.unpin') : tr('clipboard_screen.pinToKeep'),
                icon: Icon(i.pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
                onPressed: () => app.togglePinClip(i),
              ),
              IconButton(
                tooltip: tr('clipboard_screen.copyToClipboard'),
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  if (app.copyClip(i)) {
                    app.notify(
                      tr('clipboard.clipboard'),
                      tr('clipboard_screen.copiedPressCtrlVTo'),
                      level: 'ok',
                    );
                  }
                },
              ),
              if (hasTarget)
                FilledButton.tonal(
                  onPressed: () => app.pasteClip(i),
                  child: Text(tr('clipboard_screen.paste')),
                ),
              IconButton(
                tooltip: tr('guard_tab.delete'),
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => app.removeClips([i]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
