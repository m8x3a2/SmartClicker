// Statistics of scripts from the run history: a card per script, the
// "By script" tab of the History page and a dialog for one script.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../state/script_stats.dart';
import '../widgets/page_parts.dart';
import '../widgets/status_colors.dart';

/// "5 запусков", "1 запуск", "2 запуска".
String runsWord(int n) {
  final d = n % 10, h = n % 100;
  final w = d == 1 && h != 11
      ? tr('script_stats_view.run')
      : d >= 2 && d <= 4 && (h < 12 || h > 14)
      ? tr('script_stats_view.runs')
      : tr('script_stats_view.runs810');
  return '$n $w';
}

class ScriptStatsCard extends StatelessWidget {
  final ScriptStats s;
  final bool showName;
  const ScriptStatsCard(this.s, {super.key, this.showName = true});

  @override
  Widget build(BuildContext context) {
    final last = s.last;
    final lastColor = levelColor(switch (last.status) {
      'ok' => 'ok',
      'error' => 'error',
      'stopped' => 'info',
      _ => 'warn',
    });
    final parts = [
      runsWord(s.runs),
      if (s.ok > 0) tr('script_stats_view.succeeded', {'arg0': s.ok}),
      if (s.errors > 0) tr('script_stats_view.failed', {'arg0': s.errors}),
      if (s.stopped > 0) tr('script_stats_view.stopped', {'arg0': s.stopped}),
    ];
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showName) Text(s.script, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(parts.join(' · ')),
            Text(
              tr('script_stats_view.averageTotalLongest', {
                'arg0': formatDuration(s.averageMs),
                'arg1': formatDuration(s.totalMs),
                'arg2': formatDuration(s.longestMs),
              }),
              style: const TextStyle(color: mutedText),
            ),
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: lastColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    tr('script_stats_view.last', {
                      'arg0': timeStamp(last.started),
                      'arg1': statusLabels[last.status] ?? last.status,
                    }),
                    style: const TextStyle(color: mutedText),
                  ),
                ),
              ],
            ),
            if (s.topError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SelectableText(
                  tr('script_stats_view.frequentError', {
                    'arg0': s.topErrorCount > 1 ? ' (×${s.topErrorCount})' : '',
                    'arg1': s.topError,
                  }),
                  style: TextStyle(color: levelColor('error')),
                  maxLines: 3,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The "By script" tab: every script of the history.
class ScriptStatsList extends StatelessWidget {
  final AppController app;
  const ScriptStatsList({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    final all = scriptStats(app.history);
    if (all.isEmpty) {
      return Center(
        child: Text(tr('runs_view.noRunsYet'), style: TextStyle(color: mutedText)),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      children: [_note(app), for (final s in all) ScriptStatsCard(s)],
    );
  }
}

Widget _note(AppController app) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
  child: Text(
    tr('script_stats_view.basedOnSavedRunsHistory', {
      'arg0': app.history.length,
      'arg1': app.settings.historySize,
    }),
    style: const TextStyle(color: mutedText, fontSize: 12),
  ),
);

/// Statistics of one script (the script menu).
Future<void> showScriptStats(BuildContext context, AppController app, String script) {
  final s = scriptStats(app.history).where((x) => x.script == script).firstOrNull;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(tr('script_stats_view.statisticsFor', {'arg0': script})),
      content: SizedBox(
        width: 480,
        child: s == null
            ? Text(tr('script_stats_view.noRunsFoundForThis'))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ScriptStatsCard(s, showName: false), _note(app)],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('clipboard_screen.close'))),
      ],
    ),
  );
}
