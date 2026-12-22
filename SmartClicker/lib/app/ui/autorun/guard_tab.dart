// Автозапуск → «Сторож»: a program (a game) crashed or hung while its script
// works — it is started again, then the script; and the window of a rule.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/automation/game_guard.dart';
import '../../state/app_controller.dart';
import '../widgets/page_parts.dart';

class GuardTab extends StatelessWidget {
  final AppController app;
  const GuardTab({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          child: FilledButton.icon(
            onPressed: app.scripts.isEmpty ? null : () => _edit(context),
            icon: const Icon(Icons.add),
            label: Text(tr('guard_tab.addWatchdog')),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 10),
          child: Text(
            tr('guard_tab.restartAnApplicationAndIts'),
            style: TextStyle(color: mutedText, fontSize: 12.5),
          ),
        ),
        Expanded(
          child: app.guardRules.isEmpty
              ? Center(
                  child: Text(tr('guard_tab.noWatchdogsYet'), style: TextStyle(color: mutedText)),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final r in app.guardRules)
                      ListTile(
                        leading: Switch(
                          value: r.enabled,
                          onChanged: (v) {
                            r.enabled = v;
                            app.saveGuardRules();
                          },
                        ),
                        title: Text('${r.process}  →  ${r.script}'),
                        subtitle: Text(
                          tr('guard_tab.restartsInThePastHour', {
                            'arg0': app.scripts.contains(r.script) ? '' : tr('autorun_screen.scriptNotFound'),
                            'arg1': r.describe(),
                            'arg2': !r.enabled
                                ? tr('guard_tab.disabled')
                                : app.guardWatching(r)
                                ? tr('guard_tab.monitoring')
                                : tr('guard_tab.startupScript'),
                            'arg3': r.restarts.where((t) => now.difference(t).inHours < 1).length,
                            'arg4': r.restarts.isEmpty
                                ? ''
                                : tr('guard_tab.last', {'arg0': timeStamp(r.restarts.last)}),
                          }),
                          style: const TextStyle(color: mutedText),
                        ),
                        isThreeLine: true,
                        onTap: () => _edit(context, r),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: tr('guard_tab.edit'),
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => _edit(context, r),
                            ),
                            IconButton(
                              tooltip: tr('guard_tab.delete'),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => app.removeGuardRule(r),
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
  Future<void> _edit(BuildContext context, [GuardRule? old]) async {
    var script = old?.script ?? app.current ?? app.scripts.first;
    if (!app.scripts.contains(script)) script = app.scripts.first;
    final process = TextEditingController(text: old?.process ?? '');
    final launch = TextEditingController(text: old?.launch ?? '');
    final hang = TextEditingController(text: '${old?.hangSec ?? 30}');
    final load = TextEditingController(text: '${old?.loadSec ?? 30}');
    final max = TextEditingController(text: '${old?.maxPerHour ?? 3}');
    // running programs with windows, to pick from
    final running = <String>{
      for (final w in app.backend.windows())
        if (w.process.isNotEmpty) w.process.toLowerCase(),
    }.toList()..sort();
    String? error;
    Widget num(TextEditingController c, String label, String help) => SizedBox(
      width: 150,
      child: TextField(
        controller: c,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 2),
      ),
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(old == null ? tr('guard_tab.applicationWatchdog') : tr('guard_tab.editWatchdog')),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('guard_tab.monitorWhileThisScriptRuns'),
                    style: TextStyle(color: mutedText, fontSize: 12),
                  ),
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
                    controller: process,
                    decoration: InputDecoration(
                      labelText: tr('guard_tab.programProcess'),
                      helperText: tr('guard_tab.enterANameFromTask'),
                      errorText: error,
                      suffixIcon: PopupMenuButton<String>(
                        tooltip: tr('guard_tab.chooseARunningProgram'),
                        icon: const Icon(Icons.arrow_drop_down),
                        itemBuilder: (_) => [
                          for (final p in running) PopupMenuItem(value: p, child: Text(p)),
                        ],
                        onSelected: (p) => setState(() => process.text = p),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: launch,
                    decoration: InputDecoration(
                      labelText: tr('guard_tab.restartCommand'),
                      helperText: tr('guard_tab.pathToAnExecutableShortcut'),
                      helperMaxLines: 2,
                      suffixIcon: IconButton(
                        tooltip: tr('file_rules_tab.chooseFile'),
                        icon: const Icon(Icons.folder_open),
                        onPressed: () {
                          final p = app.pickGuardProgram();
                          if (p == null) return;
                          setState(() {
                            launch.text = p;
                            if (process.text.trim().isEmpty && p.toLowerCase().endsWith('.exe')) {
                              process.text = GuardRule.processName(p);
                            }
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      num(hang, tr('guard_tab.unresponsiveForS'), tr('guard_tab.disablesHangDetection')),
                      num(load, tr('guard_tab.loadingTimeS'), tr('guard_tab.delayBetweenTheWindowOpening')),
                      num(
                        max,
                        tr('guard_tab.maximumRestartsPerHour'),
                        tr('guard_tab.theWatchdogStopsAndNotifies'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(
              onPressed: () {
                if (process.text.trim().isEmpty) {
                  setState(() => error = tr('autorun_screen.specifyAProgram'));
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
    int n(TextEditingController c, int def, int lo, int hi) =>
        (int.tryParse(c.text.trim()) ?? def).clamp(lo, hi);
    final r = old ?? GuardRule(process: '', script: script);
    r
      ..script = script
      ..process = GuardRule.processName(process.text)
      ..launch = launch.text.trim()
      ..hangSec = n(hang, 30, 0, 3600)
      ..loadSec = n(load, 30, 0, 3600)
      ..maxPerHour = n(max, 3, 1, 60);
    if (old == null) {
      app.addGuardRule(r);
    } else {
      app.saveGuardRules();
    }
  }
}
