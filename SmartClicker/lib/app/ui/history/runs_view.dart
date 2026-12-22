// «История → Запуски»: the runs with filters (script, period, result, how
// started, text), order, "go to a day", and per run — open the script on the
// error line, its text at the start (compare, take back), log and report.

import '../../l10n/l10n.dart';

import 'dart:io';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../state/history_filter.dart';
import '../editor/code_editor.dart';
import '../scripts/share_dialogs.dart' show showScriptDiff;
import '../widgets/page_parts.dart';
import '../widgets/status_colors.dart';

class RunsView extends StatefulWidget {
  final AppController app;

  /// Copies the report of a run for the AI (see HistoryPage).
  final void Function(String report) onCopyReport;
  const RunsView({super.key, required this.app, required this.onCopyReport});

  @override
  State<RunsView> createState() => _RunsViewState();
}

class _RunsViewState extends State<RunsView> {
  static const _rowHeight = 58.0;
  final _f = HistoryFilter();
  final _query = TextEditingController();
  final _scroll = ScrollController();
  final Map<String, String> _logs = {}; // log file → its text (read once)
  DateTime? _marked; // the day "go to" jumped to

  AppController get app => widget.app;

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _logText(String path) => _logs.putIfAbsent(path, () {
    try {
      return File(path).readAsStringSync();
    } catch (_) {
      return '';
    }
  });

  static String _day(DateTime d) => '${twoDigits(d.day)}.${twoDigits(d.month)}.${d.year}';

  Widget _drop<T>(String hint, T? value, Map<T, String> items, void Function(T?) set) => DropdownButton<T?>(
    value: value,
    isDense: true,
    hint: Text(hint),
    items: [
      DropdownMenuItem<T?>(value: null, child: Text(hint)),
      for (final e in items.entries) DropdownMenuItem<T?>(value: e.key, child: Text(e.value)),
    ],
    onChanged: (v) => setState(() => set(v)),
  );

  /// "Go to a day": the list scrolls to the first run of it.
  void _goTo(DateTime day, List<RunRecord> shown) {
    final i = shown.indexWhere((r) => dayOf(r.started) == day);
    if (i < 0) {
      app.notify(
        tr('history_screen.history'),
        tr('runs_view.noMatchingRunsOn', {'arg0': _day(day)}),
        level: 'warn',
      );
      return;
    }
    setState(() => _marked = day);
    _scroll.animateTo(
      (i * _rowHeight).clamp(0, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = app.history;
    if (all.isEmpty) {
      return Center(
        child: Text(tr('runs_view.noRunsYet'), style: TextStyle(color: mutedText)),
      );
    }
    final shown = _f.apply(all, DateTime.now(), logText: _logText);
    final scripts = {for (final r in all) r.script}.toList()..sort();
    final days = historyDays(all);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 0),
          child: Wrap(
            spacing: 14,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 240,
                child: TextField(
                  controller: _query,
                  onChanged: (v) => setState(() => _f.query = v),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search, size: 18),
                    hintText: tr('runs_view.searchErrorsScriptsAndText'),
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(value: _f.inLogs, onChanged: (v) => setState(() => _f.inLogs = v ?? false)),
                  Text(tr('runs_view.includeLogs')),
                ],
              ),
              _drop<String>(tr('runs_view.allScripts'), _f.script, {
                for (final s in scripts) s: s,
              }, (v) => _f.script = v),
              _drop<HistoryPeriod>(
                tr('history_filter.allTime'),
                _f.period == HistoryPeriod.all ? null : _f.period,
                {
                  for (final e in historyPeriodLabels.entries)
                    if (e.key != HistoryPeriod.all) e.key: e.value,
                },
                (v) => _f.period = v ?? HistoryPeriod.all,
              ),
              if (_f.period == HistoryPeriod.days) ...[
                _drop<DateTime>(tr('runs_view.from'), _f.from, {
                  for (final (d, n) in days) d: '${_day(d)} ($n)',
                }, (v) => _f.from = v),
                _drop<DateTime>(tr('runs_view.through'), _f.to, {
                  for (final (d, n) in days) d: '${_day(d)} ($n)',
                }, (v) => _f.to = v),
              ],
              _drop<String>(tr('runs_view.anyResult'), _f.result, historyResultLabels, (v) => _f.result = v),
              _drop<String>(tr('runs_view.anyTrigger'), _f.via, historyViaLabels, (v) => _f.via = v),
              DropdownButton<HistorySort>(
                value: _f.sort,
                isDense: true,
                items: [
                  for (final e in historySortLabels.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => setState(() => _f.sort = v ?? _f.sort),
              ),
              PopupMenuButton<DateTime>(
                tooltip: tr('runs_view.jumpToDate'),
                onSelected: (d) => _goTo(d, shown),
                itemBuilder: (_) => [
                  for (final (d, n) in days)
                    PopupMenuItem(value: d, child: Text(tr('runs_view.runs', {'arg0': _day(d), 'arg1': n}))),
                ],
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Icon(Icons.event, size: 18), SizedBox(width: 4), Text(tr('runs_view.goTo'))],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 12, 0),
          child: Row(
            children: [
              Text(
                _f.active
                    ? tr('runs_view.showingOf', {'arg0': shown.length, 'arg1': all.length})
                    : tr('runs_view.total', {'arg0': all.length}),
                style: const TextStyle(color: mutedText),
              ),
              if (_f.active)
                TextButton(
                  onPressed: () => setState(() {
                    _f.reset();
                    _query.clear();
                  }),
                  child: Text(tr('runs_view.resetFilters')),
                ),
              const Spacer(),
              TextButton(onPressed: app.clearHistory, child: Text(tr('runs_view.clearHistory'))),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? Center(
                  child: Text(tr('runs_view.noMatches'), style: TextStyle(color: mutedText)),
                )
              : ListView.builder(
                  controller: _scroll,
                  itemExtent: _rowHeight,
                  itemCount: shown.length,
                  itemBuilder: (_, i) => _row(shown[i]),
                ),
        ),
      ],
    );
  }

  Widget _row(RunRecord r) {
    final color = levelColor(switch (r.status) {
      'ok' => 'ok',
      'error' => 'error',
      'stopped' => 'info',
      _ => 'warn',
    });
    final via = runViaLabels[r.via];
    final marked = _marked != null && dayOf(r.started) == _marked;
    return Container(
      color: marked ? const Color(0xFF22303F) : null,
      child: ListTile(
        dense: true,
        leading: Icon(Icons.circle, size: 12, color: color),
        title: Text(
          '${r.script} — ${statusLabels[r.status] ?? r.status}, ${formatDuration(r.durationMs)}'
          '${via == null ? '' : '   ·   $via'}${r.dry ? tr('runs_view.dryRun') : ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${timeStamp(r.started)} → ${timeStamp(r.started.add(Duration(milliseconds: r.durationMs))).split(' ').last}'
          '${r.error != null ? '   ·   ${r.error}' : ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: mutedText),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: errorLineOf(r) > 0
                  ? (errorPlaceOf(r).script == r.script
                        ? tr('runs_view.openScriptAtError')
                        : tr('runs_view.openAtError', {'arg0': errorPlaceOf(r).script}))
                  : tr('runs_view.openScript'),
              icon: const Icon(Icons.open_in_new, size: 18),
              onPressed: () => _open(r),
            ),
            if (r.source != null)
              IconButton(
                tooltip: tr('runs_view.sourceAtStartOfRun'),
                icon: const Icon(Icons.history_edu, size: 18),
                onPressed: () => _showSource(r),
              ),
            if (r.report != null) ...[
              IconButton(
                tooltip: tr('runs_view.copyReportForAnAi'),
                icon: const Icon(Icons.smart_toy_outlined, size: 18),
                onPressed: () => widget.onCopyReport(r.report!),
              ),
              IconButton(
                tooltip: tr('runs_view.showReportZipInFolder'),
                icon: const Icon(Icons.bug_report_outlined, size: 18),
                onPressed: () => app.showInFolder(r.report!),
              ),
            ],
            if (r.logFile != null)
              IconButton(
                tooltip: tr('runs_view.openLog'),
                icon: const Icon(Icons.article_outlined, size: 18),
                onPressed: () => app.openFolder(r.logFile!),
              ),
          ],
        ),
      ),
    );
  }

  void _open(RunRecord r) {
    // the error may be in a script it connected with use (or ran)
    final at = errorPlaceOf(r);
    app.showErrorAt(at.script, at.line);
  }

  Future<void> _showSource(RunRecord r) {
    final now = app.scripts.contains(r.script)
        ? (r.script == app.current ? app.editor.text : app.store.read(r.script))
        : null;
    return showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('runs_view.on', {'arg0': r.script, 'arg1': timeStamp(r.started)})),
        content: SizedBox(
          width: 640,
          height: 420,
          child: SingleChildScrollView(
            child: SelectableText(r.source!, style: codeStyle.copyWith(fontSize: 12.5, height: 1.4)),
          ),
        ),
        actions: [
          if (now != null && now != r.source)
            TextButton(
              onPressed: () =>
                  showScriptDiff(c, r.script, now, r.source!, where: tr('runs_view.duringThatRun')),
              child: Text(tr('runs_view.compareWithCurrent')),
            ),
          if (now != null && now != r.source)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                app.loadOldText(r.script, r.source!);
              },
              child: Text(tr('runs_view.restoreThisVersion')),
            ),
          if (now == r.source) Text(tr('runs_view.sameAsCurrent'), style: TextStyle(color: mutedText)),
          FilledButton(onPressed: () => Navigator.pop(c), child: Text(tr('clipboard_screen.close'))),
        ],
      ),
    );
  }
}
