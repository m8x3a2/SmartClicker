// The "Autorun" page: tasks by schedule, rules "start when a program opens"
// and "start when a file changes" (file_rules_tab.dart).

import '../../l10n/l10n.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/automation/autorun.dart';
import '../../state/app_controller.dart';
import '../../../core/storage/storage.dart';
import '../widgets/page_parts.dart';
import 'file_rules_tab.dart';
import 'guard_tab.dart';

class SchedulePage extends StatelessWidget {
  final AppController app;
  const SchedulePage({super.key, required this.app});

  /// New task, or changes [task] if given (the same window).
  Future<void> _editTask(BuildContext context, [ScheduleTask? task]) async {
    if (app.scripts.isEmpty) return;
    String two(int n) => n.toString().padLeft(2, '0');
    // A one-time task starts in 10 minutes unless told otherwise.
    final soon = DateTime.now().add(const Duration(minutes: 10));
    var script = task?.script ?? app.current ?? app.scripts.first;
    if (!app.scripts.contains(script)) script = app.scripts.first;
    var mode = task?.mode ?? 'daily';
    final time = TextEditingController(
      text: task?.time ?? (mode == 'once' ? '${soon.hour}:${two(soon.minute)}' : '12:00'),
    );
    final date = TextEditingController(
      text: task != null && task.date.isNotEmpty
          ? task.dateLabel
          : '${two(soon.day)}.${two(soon.month)}.${soon.year}',
    );
    final every = TextEditingController(text: '${task?.everyMin ?? 60}');
    String? error, dateError;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(task == null ? tr('autorun_screen.newTask') : tr('autorun_screen.editTask')),
          content: SizedBox(
            width: 380,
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
                Text(tr('autorun_screen.run'), style: TextStyle(color: mutedText, fontSize: 12)),
                DropdownButton<String>(
                  isExpanded: true,
                  value: mode,
                  items: [
                    DropdownMenuItem(value: 'once', child: Text(tr('autorun_screen.onceAtASpecificDate'))),
                    DropdownMenuItem(value: 'daily', child: Text(tr('autorun_screen.dailyAtASpecificTime'))),
                    DropdownMenuItem(value: 'interval', child: Text(tr('autorun_screen.everyNMinutes'))),
                  ],
                  onChanged: (v) => setState(() {
                    mode = v ?? mode;
                    error = dateError = null;
                  }),
                ),
                const SizedBox(height: 8),
                if (mode == 'once')
                  TextField(
                    controller: date,
                    decoration: InputDecoration(
                      labelText: tr('autorun_screen.dateEG', {
                        'arg0': two(soon.day),
                        'arg1': two(soon.month),
                        'arg2': soon.year,
                      }),
                      errorText: dateError,
                    ),
                  ),
                if (mode != 'interval')
                  TextField(
                    controller: time,
                    decoration: InputDecoration(labelText: tr('autorun_screen.timeEG'), errorText: error),
                  )
                else
                  TextField(
                    controller: every,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: tr('autorun_screen.intervalInMinutes'),
                      errorText: error,
                    ),
                  ),
                if (mode == 'once')
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: Text(
                      tr('autorun_screen.afterRunningOnceTheTask'),
                      style: TextStyle(color: mutedText, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(
              onPressed: () {
                error = dateError = null;
                final n = int.tryParse(every.text) ?? 0;
                if (mode != 'interval' && ScheduleTask.parseTime(time.text) == null) {
                  error = tr('autorun_screen.useHhMm');
                }
                if (mode == 'once') {
                  final d = ScheduleTask.parseDate(date.text);
                  if (d == null) {
                    dateError = tr('autorun_screen.useDdMmYyyy');
                  } else if (error == null &&
                      ScheduleTask(
                        script: script,
                        mode: 'once',
                        time: time.text.trim(),
                        date: d,
                      ).onceAt!.isBefore(DateTime.now())) {
                    error = tr('autorun_screen.thisTimeHasAlreadyPassed');
                  }
                }
                if (mode == 'interval' && n < 1) error = tr('autorun_screen.atLeastMinute');
                if (error != null || dateError != null) {
                  setState(() {});
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: Text(task == null ? tr('autorun_screen.add') : tr('autorun_screen.save')),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final n = int.tryParse(every.text) ?? 60;
    final t = task ?? ScheduleTask(script: script);
    final changedWhen =
        task == null ||
        task.mode != mode ||
        task.time != time.text.trim() ||
        task.date != (ScheduleTask.parseDate(date.text) ?? '') ||
        task.everyMin != n;
    t
      ..script = script
      ..mode = mode
      ..time = time.text.trim()
      ..date = mode == 'once' ? (ScheduleTask.parseDate(date.text) ?? '') : ''
      ..everyMin = n < 1 ? 60 : n;
    if (task == null) {
      app.addTask(t);
    } else {
      // A new time of a one-time task makes it wait again.
      if (changedWhen && mode == 'once') {
        t
          ..lastRun = null
          ..enabled = true;
      }
      app.saveSchedule();
    }
  }

  /// New rule: a script tied to a program.
  Future<void> _addRule(BuildContext context) async {
    if (app.scripts.isEmpty) return;
    var script = app.current ?? app.scripts.first;
    var trigger = 'start';
    var leave = 'stop';
    final target = TextEditingController();
    final windows = app.otherWindows();
    String? error;
    final rule = await showDialog<AutoRule>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(tr('autorun_screen.runWhenAProgramOpens')),
          content: SizedBox(
            width: 460,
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
                  controller: target,
                  decoration: InputDecoration(
                    labelText: tr('reports.program'),
                    helperText: tr('autorun_screen.processNameGameExePart'),
                    helperMaxLines: 2,
                    errorText: error,
                    suffixIcon: windows.isEmpty
                        ? null
                        : PopupMenuButton<String>(
                            tooltip: tr('autorun_screen.chooseAnOpenWindow'),
                            icon: const Icon(Icons.arrow_drop_down),
                            onSelected: (v) => setState(() {
                              target.text = v;
                              error = null;
                            }),
                            itemBuilder: (_) => [
                              for (final w in windows)
                                PopupMenuItem(
                                  value: w.process,
                                  child: Text(
                                    '${w.process} — ${w.title}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(tr('autorun_screen.run'), style: TextStyle(color: mutedText, fontSize: 12)),
                DropdownButton<String>(
                  isExpanded: true,
                  value: trigger,
                  items: [
                    DropdownMenuItem(value: 'start', child: Text(tr('autorun_screen.whenTheProgramOpens'))),
                    DropdownMenuItem(
                      value: 'focus',
                      child: Text(tr('autorun_screen.whenTheWindowGainsFocus')),
                    ),
                  ],
                  onChanged: (v) => setState(() {
                    trigger = v ?? trigger;
                    if (trigger == 'start' && leave == 'pause') leave = 'stop';
                  }),
                ),
                const SizedBox(height: 8),
                Text(
                  trigger == 'focus'
                      ? tr('autorun_screen.whenTheWindowLosesFocus')
                      : tr('autorun_screen.whenTheProgramCloses'),
                  style: const TextStyle(color: mutedText, fontSize: 12),
                ),
                DropdownButton<String>(
                  isExpanded: true,
                  value: leave,
                  items: [
                    DropdownMenuItem(value: 'stop', child: Text(tr('autorun_screen.stopTheScript'))),
                    if (trigger == 'focus')
                      DropdownMenuItem(
                        value: 'pause',
                        child: Text(tr('autorun_screen.pauseUntilFocusReturns')),
                      ),
                    DropdownMenuItem(value: 'none', child: Text(tr('autorun_screen.doNothing'))),
                  ],
                  onChanged: (v) => setState(() => leave = v ?? leave),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(
              onPressed: () {
                if (target.text.trim().isEmpty) {
                  setState(() => error = tr('autorun_screen.specifyAProgram'));
                  return;
                }
                Navigator.pop(
                  ctx,
                  AutoRule(script: script, target: target.text.trim(), trigger: trigger, leave: leave),
                );
              },
              child: Text(tr('autorun_screen.add')),
            ),
          ],
        ),
      ),
    );
    if (rule != null) app.addAutoRule(rule);
  }

  Widget _note(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 10),
    child: Text(text, style: const TextStyle(color: mutedText, fontSize: 12.5)),
  );

  Widget _addButton(String label, VoidCallback? onPressed) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
    child: Align(
      alignment: Alignment.centerLeft,
      child: FilledButton.icon(onPressed: onPressed, icon: const Icon(Icons.add), label: Text(label)),
    ),
  );

  Widget _timeTab(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _addButton(tr('autorun_screen.addTask'), app.scripts.isEmpty ? null : () => _editTask(context)),
      _note(tr('autorun_screen.scheduledScriptsRunWhileSmartclicker')),
      Expanded(
        child: app.schedule.isEmpty
            ? Center(
                child: Text(tr('autorun_screen.noScheduledTasks'), style: TextStyle(color: mutedText)),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final t in app.schedule)
                    ListTile(
                      leading: Switch(
                        value: t.enabled,
                        onChanged: (v) {
                          t.enabled = v;
                          app.saveSchedule();
                        },
                      ),
                      title: Text('${t.script} — ${t.describe()}'),
                      subtitle: Text(
                        (app.scripts.contains(t.script) ? '' : tr('autorun_screen.scriptNotFound')) +
                            (t.lastRun == null
                                ? tr('autorun_screen.neverRun')
                                : tr('autorun_screen.lastRun', {'arg0': timeStamp(t.lastRun!)})),
                        style: const TextStyle(color: mutedText),
                      ),
                      onTap: () => _editTask(context, t),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: tr('autorun_screen.editTask'),
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _editTask(context, t),
                          ),
                          IconButton(
                            tooltip: tr('autorun_screen.deleteTask'),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => app.removeTask(t),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
    ],
  );

  Widget _programTab(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _addButton(tr('autorun_screen.addRule'), app.scripts.isEmpty ? null : () => _addRule(context)),
      _note(tr('autorun_screen.startAScriptWhenA')),
      Expanded(
        child: app.autoRules.isEmpty
            ? Center(
                child: Text(tr('autorun_screen.noRulesYet'), style: TextStyle(color: mutedText)),
              )
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final r in app.autoRules)
                    ListTile(
                      leading: Switch(
                        value: r.enabled,
                        onChanged: (v) {
                          r.enabled = v;
                          app.saveAutoRules();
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
                      trailing: IconButton(
                        tooltip: tr('autorun_screen.deleteRule'),
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => app.removeAutoRule(r),
                      ),
                    ),
                ],
              ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => DefaultTabController(
        length: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pageHeader(tr('autorun.autorun')),
            TabBar(
              tabs: [
                Tab(text: tr('autorun_screen.schedule', {'arg0': app.schedule.length})),
                Tab(text: tr('autorun_screen.program', {'arg0': app.autoRules.length})),
                Tab(text: tr('autorun_screen.file', {'arg0': app.fileRules.length})),
                Tab(text: tr('autorun_screen.watchdog', {'arg0': app.guardRules.length})),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _timeTab(context),
                  _programTab(context),
                  FileRulesTab(app: app),
                  GuardTab(app: app),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------- history
