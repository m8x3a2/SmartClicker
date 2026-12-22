// Buttons above the editor: run, record, test mode, save, hotkey, menu, view.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../widgets/hotkey_dialog.dart';
import '../settings/quick_settings.dart';
import '../widgets/name_dialog.dart';
import 'share_dialogs.dart';
import 'versions_dialog.dart';

class ScriptToolbar extends StatelessWidget {
  final AppController app;
  const ScriptToolbar(this.app, {super.key});

  Future<void> _revert(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('script_toolbar.discardChanges')),
        content: Text(tr('script_toolbar.restoreTheLastSavedVersion', {'arg0': app.current})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('autorun_screen.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('script_toolbar.reset'))),
        ],
      ),
    );
    if (ok == true) app.revert();
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('script_list.deleteScript')),
        content: Text(tr('script_toolbar.moveToTrashForDays', {'arg0': app.current})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('autorun_screen.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('guard_tab.delete'))),
        ],
      ),
    );
    if (ok == true) app.deleteCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    final idle = app.state == RunState.idle;
    final has = app.current != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Wrap(
        spacing: 2,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (!app.isRunning && app.state != RunState.countdown)
            FilledButton.icon(
              onPressed: idle && has ? app.run : null,
              icon: const Icon(Icons.play_arrow),
              label: Text(tr('script_toolbar.run')),
            ),
          if (app.state == RunState.countdown)
            FilledButton.tonalIcon(
              onPressed: app.stop,
              icon: const Icon(Icons.close),
              label: Text(tr('script_toolbar.startingInCancel', {'arg0': app.countdown})),
            ),
          if (app.isRunning) ...[
            FilledButton.tonalIcon(
              onPressed: app.togglePause,
              icon: Icon(app.state == RunState.paused ? Icons.play_arrow : Icons.pause),
              label: Text(
                '${app.state == RunState.paused ? tr('app_controller.resume') : tr('app_controller.pause')} (${s.pauseKey.toUpperCase()})',
              ),
            ),
            if (app.state == RunState.paused)
              FilledButton.tonalIcon(
                onPressed: app.step,
                icon: const Icon(Icons.skip_next),
                label: Text(tr('script_toolbar.step')),
              ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFE5484D),
                foregroundColor: Colors.white,
              ),
              onPressed: app.stop,
              icon: const Icon(Icons.stop),
              label: Text(tr('script_toolbar.stop', {'arg0': s.stopKey.toUpperCase()})),
            ),
          ],
          if (!app.isRunning && app.state != RunState.countdown)
            OutlinedButton.icon(
              onPressed: has ? app.toggleRecording : null,
              icon: Icon(
                app.state == RunState.recording ? Icons.stop : Icons.fiber_manual_record,
                color: const Color(0xFFE5484D),
              ),
              label: Text(switch (app.state) {
                RunState.recording => tr('script_toolbar.stopRecording', {'arg0': s.recordKey.toUpperCase()}),
                RunState.recCountdown => tr('script_toolbar.recordingInCancel', {'arg0': app.countdown}),
                _ => tr('script_toolbar.record', {'arg0': s.recordKey.toUpperCase()}),
              }),
            ),
          if (!app.isRunning && app.state != RunState.countdown)
            Tooltip(
              message: tr('script_toolbar.recordingAndRunSettings'),
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => showQuickSettings(context, app),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.tune, size: 16, color: Color(0xFF8B92A1)),
                      const SizedBox(width: 4),
                      Text(
                        switch (s.recMode) {
                              'hover' => tr('script_toolbar.clicksStops'),
                              'full' => tr('script_toolbar.fullPath'),
                              _ => tr('script_toolbar.clicksOnly'),
                            } +
                            (s.recWindow ? tr('script_toolbar.byWindow') : ''),
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF8B92A1)),
                      ),
                      const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF8B92A1)),
                    ],
                  ),
                ),
              ),
            ),
          FilterChip(
            // Without the tick the chip keeps its width: the row does not
            // wrap when the test mode is on.
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            label: Text(tr('command_palette.dryRun')),
            tooltip: tr('script_toolbar.logClicksAndKeystrokesWithout'),
            selected: s.dryRun,
            onSelected: idle
                ? (v) {
                    s.dryRun = v;
                    app.saveSettings();
                  }
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: tr('script_toolbar.saveCtrlS'),
            icon: const Icon(Icons.save_outlined),
            onPressed: app.dirty ? app.save : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: tr('script_toolbar.revertToLastSave'),
            icon: const Icon(Icons.settings_backup_restore),
            onPressed: app.dirty && idle ? () => _revert(context) : null,
          ),
          PopupMenuButton<String>(
            tooltip: has && s.scriptKeys[app.current] != null
                ? tr('script_toolbar.runShortcut', {'arg0': s.scriptKeys[app.current]!.toUpperCase()})
                : tr('script_toolbar.assignARunShortcut'),
            enabled: idle && has,
            icon: Icon(
              Icons.keyboard,
              color: has && s.scriptKeys[app.current] != null ? Theme.of(context).colorScheme.primary : null,
            ),
            onSelected: (v) async {
              final name = app.current!;
              if (v == 'clear') {
                app.setScriptKey(name, '');
                return;
              }
              final combo = await captureHotkey(context, app);
              if (combo == null) return;
              if (app.hotkeyTaken(combo, s.scriptKeys[name] ?? '')) {
                app.notify(
                  tr('clipboard_screen.shortcutInUse'),
                  tr('clipboard_screen.isAlreadyAssignedToAn', {'arg0': combo.toUpperCase()}),
                  level: 'warn',
                );
                return;
              }
              app.setScriptKey(name, combo);
              app.notify(
                tr('script_toolbar.shortcutAssigned'),
                tr('script_toolbar.startsFromAnyProgramWithout', {'arg0': combo.toUpperCase(), 'arg1': name}),
                level: 'ok',
              );
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'set', child: Text(tr('script_toolbar.assignShortcut'))),
              if (has && s.scriptKeys[app.current] != null)
                PopupMenuItem(
                  value: 'clear',
                  child: Text(
                    tr('script_toolbar.removeShortcut', {'arg0': s.scriptKeys[app.current]!.toUpperCase()}),
                  ),
                ),
            ],
          ),
          PopupMenuButton<String>(
            tooltip: tr('script_toolbar.scriptActions'),
            enabled: has,
            icon: const Icon(Icons.more_vert),
            onSelected: (v) {
              switch (v) {
                case 'step':
                  app.run(step: true);
                case 'slow':
                  app.run(slow: true);
                case 'check':
                  app.checkNow();
                case 'unbreak':
                  app.clearBreakpoints();
                case 'find':
                  if (app.settings.editorView == 'blocks') {
                    // The search lives in the code: show it next to the blocks.
                    app.setEditorView('split');
                    WidgetsBinding.instance.addPostFrameCallback((_) => app.findRequest.value++);
                  } else {
                    app.findRequest.value++;
                  }
                case 'wrap':
                  app.toggleCodeWrap();
                case 'rename':
                  askName(
                    context,
                    tr('script_toolbar.renameOrMoveFolderName'),
                    initial: app.current!,
                    validate: app.rename,
                  );
                case 'copy':
                  Clipboard.setData(ClipboardData(text: app.editor.text));
                  app.notify(
                    tr('block_actions.copied'),
                    tr('script_toolbar.codeCopiedToClipboard'),
                    level: 'ok',
                  );
                case 'share':
                  shareScriptDialog(context, app, app.current!);
                case 'versions':
                  showVersions(context, app, app.current!);
                case 'delete':
                  _delete(context);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'step', enabled: idle, child: Text(tr('script_toolbar.runStepByStep'))),
              PopupMenuItem(
                value: 'slow',
                enabled: idle,
                child: Text(
                  tr('script_toolbar.runSlowlyPerLine', {'arg0': formatPause(app.settings.slowRunMs)}),
                ),
              ),
              PopupMenuItem(
                value: 'check',
                enabled: idle,
                child: Text(tr('script_toolbar.checkScriptWithoutRunning')),
              ),
              if (app.breaks.value.isNotEmpty)
                PopupMenuItem(
                  value: 'unbreak',
                  child: Text(tr('script_toolbar.clearBreakpoints', {'arg0': app.breaks.value.length})),
                ),
              PopupMenuItem(value: 'find', child: Text(tr('script_toolbar.findAndReplaceCtrlF'))),
              CheckedPopupMenuItem(
                value: 'wrap',
                checked: app.settings.codeWrap,
                child: Text(tr('script_toolbar.wrapLinesAltZ')),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(value: 'rename', enabled: idle, child: Text(tr('script_toolbar.renameOrMove'))),
              PopupMenuItem(value: 'copy', child: Text(tr('script_toolbar.copyCode'))),
              PopupMenuItem(value: 'share', child: Text(tr('script_list.shareZipWithPictures'))),
              PopupMenuItem(value: 'versions', child: Text(tr('script_toolbar.previousVersions'))),
              PopupMenuItem(value: 'delete', enabled: idle, child: Text(tr('script_toolbar.deleteScript'))),
            ],
          ),
          if (has) _ViewSwitch(app),
        ],
      ),
    );
  }
}

/// Code / blocks / both side by side: one small button with a menu (the
/// toolbar has no room for more).
class _ViewSwitch extends StatelessWidget {
  final AppController app;
  const _ViewSwitch(this.app);

  @override
  Widget build(BuildContext context) {
    final v = app.settings.editorView;
    PopupMenuItem<String> item(String id, IconData icon, String title, String sub) => PopupMenuItem(
      value: id,
      child: Row(
        children: [
          Icon(icon, size: 20, color: v == id ? const Color(0xFF6CB6FF) : null),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14)),
              Text(sub, style: const TextStyle(fontSize: 12, color: Color(0xFF8B92A1))),
            ],
          ),
        ],
      ),
    );
    final on = v != 'code';
    return PopupMenuButton<String>(
      tooltip: tr('script_toolbar.blockEditorAndSplitView'),
      onSelected: app.setEditorView,
      itemBuilder: (_) => [
        item('code', Icons.code, tr('script_toolbar.code'), tr('script_toolbar.textEditor')),
        item(
          'blocks',
          Icons.extension_outlined,
          tr('script_toolbar.blocks'),
          tr('script_toolbar.buildAScriptWithThe'),
        ),
        item(
          'split',
          Icons.vertical_split_outlined,
          tr('script_toolbar.blocksAndCode'),
          tr('script_toolbar.seeEditsInBothViews'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: on ? const Color(0xFF33466B) : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          v == 'split' ? Icons.vertical_split_outlined : Icons.extension_outlined,
          size: 20,
          color: on ? Colors.white : null,
        ),
      ),
    );
  }
}
