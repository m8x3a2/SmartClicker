// Автозапуск → «По файлу»: scripts that start when a file changes (a neural
// network or another program wrote a task), and the window of a rule.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/automation/file_watch.dart';
import '../../state/app_controller.dart';
import '../widgets/page_parts.dart';

Map<FileRunMode, String> get fileRunModeLabels => {
  FileRunMode.ask: tr('file_rules_tab.askBeforeRunning'),
  FileRunMode.test: tr('file_rules_tab.dryRunNoClicks'),
  FileRunMode.run: tr('file_rules_tab.runImmediately'),
};

class FileRulesTab extends StatelessWidget {
  final AppController app;
  const FileRulesTab({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: FilledButton.icon(
            onPressed: app.scripts.isEmpty ? null : () => _edit(context),
            icon: const Icon(Icons.add),
            label: Text(tr('autorun_screen.addRule')),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 10),
          child: Text(
            tr('file_rules_tab.startAScriptWhenA'),
            style: TextStyle(color: mutedText, fontSize: 12.5),
          ),
        ),
        Expanded(
          child: app.fileRules.isEmpty
              ? Center(
                  child: Text(tr('autorun_screen.noRulesYet'), style: TextStyle(color: mutedText)),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final r in app.fileRules)
                      ListTile(
                        leading: Switch(
                          value: r.enabled,
                          onChanged: (v) {
                            r.enabled = v;
                            app.saveFileRules();
                          },
                        ),
                        title: Text(r.script),
                        subtitle: Text(
                          tr('autorun_screen.run437', {
                            'arg0': app.scripts.contains(r.script) ? '' : tr('autorun_screen.scriptNotFound'),
                            'arg1': r.describe(),
                            'arg2': r.lastRun == null
                                ? tr('autorun_screen.neverRun')
                                : tr('autorun_screen.lastRun', {'arg0': timeStamp(r.lastRun!)}),
                          }),
                          style: const TextStyle(color: mutedText),
                        ),
                        onTap: () => _edit(context, r),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: tr('file_rules_tab.editRule'),
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(context, r),
                            ),
                            IconButton(
                              tooltip: tr('autorun_screen.deleteRule'),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => app.removeFileRule(r),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// New rule, or [old] changed.
  Future<void> _edit(BuildContext context, [FileRule? old]) async {
    var script = old?.script ?? app.current ?? app.scripts.first;
    if (!app.scripts.contains(script)) script = app.scripts.first;
    var mode = old?.mode ?? FileRunMode.ask;
    final path = TextEditingController(text: old?.path ?? '');
    final key = TextEditingController(text: old?.key ?? '');
    final gap = TextEditingController(text: '${old?.minGapSec ?? 30}');
    String? error;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(old == null ? tr('file_rules_tab.runWhenAFileChanges') : tr('file_rules_tab.editRule')),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('autorun_screen.script'), style: TextStyle(color: mutedText, fontSize: 12)),
                DropdownButton<String>(
                  isExpanded: true,
                  value: script,
                  items: [
                    for (final n in app.scripts)
                      DropdownMenuItem(
                        value: n,
                        child: Text(n, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => script = v ?? script),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: path,
                  decoration: InputDecoration(
                    labelText: tr('file_rules_tab.file'),
                    helperText: tr('file_rules_tab.nameInTheFilesFolder'),
                    errorText: error,
                    suffixIcon: IconButton(
                      tooltip: tr('file_rules_tab.chooseFile'),
                      icon: const Icon(Icons.folder_open),
                      onPressed: () {
                        final p = app.pickWatchedFile();
                        if (p != null) setState(() => path.text = p);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: key,
                  decoration: InputDecoration(
                    labelText: tr('file_rules_tab.jsonKeyOptional'),
                    helperText: tr('file_rules_tab.leaveBlankForAnyChange'),
                    helperMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(tr('file_rules_tab.runMode'), style: TextStyle(color: mutedText, fontSize: 12)),
                DropdownButton<FileRunMode>(
                  isExpanded: true,
                  value: mode,
                  items: [
                    for (final e in fileRunModeLabels.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => mode = v ?? mode),
                ),
                Text(switch (mode) {
                  FileRunMode.ask => tr('file_rules_tab.aConfirmationAppearsAtThe'),
                  FileRunMode.test => tr('file_rules_tab.logClicksAndKeystrokesWithout'),
                  FileRunMode.run => tr('file_rules_tab.startAutomaticallyOnlyEnableThis'),
                }, style: const TextStyle(color: mutedText, fontSize: 12)),
                const SizedBox(height: 12),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: gap,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: tr('file_rules_tab.minimumInterval')),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(
              onPressed: () {
                if (path.text.trim().isEmpty) {
                  setState(() => error = tr('file_rules_tab.specifyAFile'));
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(old == null ? tr('autorun_screen.add') : tr('autorun_screen.save')),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final seconds = (int.tryParse(gap.text.trim()) ?? 30).clamp(0, 86400);
    if (old == null) {
      app.addFileRule(
        FileRule(
          script: script,
          path: path.text.trim(),
          key: key.text.trim(),
          mode: mode,
          minGapSec: seconds,
        ),
      );
    } else {
      old
        ..script = script
        ..path = path.text.trim()
        ..key = key.text.trim()
        ..mode = mode
        ..minGapSec = seconds;
      app.saveFileRules();
    }
  }
}
