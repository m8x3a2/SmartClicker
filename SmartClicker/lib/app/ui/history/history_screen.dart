// The "History" page: past runs (with error reports), statistics of
// scripts and notifications.

import '../../l10n/l10n.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../../../core/reports/report.dart';
import '../widgets/status_colors.dart';
import '../widgets/page_parts.dart';
import '../help/help_screen.dart';
import 'runs_view.dart';
import 'script_stats_view.dart';

class HistoryPage extends StatelessWidget {
  final AppController app;
  const HistoryPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => DefaultTabController(
        length: 3,
        child: Column(
          children: [
            pageHeader(tr('history_screen.history')),
            TabBar(
              tabs: [
                Tab(text: tr('history_screen.runs', {'arg0': app.history.length})),
                Tab(text: tr('history_screen.byScript')),
                Tab(text: tr('history_screen.notifications', {'arg0': app.notifications.length})),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  RunsView(app: app, onCopyReport: _copyReport),
                  ScriptStatsList(app: app),
                  _notifications(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty(String text) => Center(
    child: Text(text, style: const TextStyle(color: mutedText)),
  );

  /// The report with the guide for the AI in front of it.
  void _copyReport(String path) {
    if (!File(path).existsSync()) {
      app.notify(
        tr('history_screen.reportUnavailable'),
        tr('history_screen.fileDeleted', {'arg0': path}),
        level: 'warn',
      );
      return;
    }
    try {
      final text = readReportText(path);
      Clipboard.setData(
        ClipboardData(
          text: tr('history_screen.theScriptInThisReport', {'arg0': aiPrompt(app.paths), 'arg1': text}),
        ),
      );
      app.notify(tr('history_screen.reportCopied'), tr('history_screen.pasteTheReportIntoAn'), level: 'ok');
    } catch (e) {
      app.notify(tr('history_screen.couldNotReadReport'), '$e', level: 'error');
    }
  }

  Widget _notifications(BuildContext context) {
    if (app.notifications.isEmpty) return _empty(tr('history_screen.noNotificationsYet'));
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: app.clearNotifications, child: Text(tr('history_screen.clear'))),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: app.notifications.length,
            itemBuilder: (_, i) {
              final n = app.notifications[i];
              return ListTile(
                dense: true,
                leading: Icon(Icons.circle, size: 12, color: levelColor(n.level)),
                title: Text(n.title),
                subtitle: SelectableText(
                  '${timeStamp(n.time)}   ·   ${n.body}',
                  style: const TextStyle(color: mutedText),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------- help
