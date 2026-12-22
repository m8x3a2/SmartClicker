// Strip under the toolbar while a script runs, is paused or recording.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';

class RunStatusBar extends StatelessWidget {
  final AppController app;
  const RunStatusBar(this.app, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = app.settings;
    final (Color color, Widget child) = switch (app.state) {
      RunState.recording => (
        const Color(0xFFE5484D),
        ValueListenableBuilder<int>(
          valueListenable: app.recordMs,
          builder: (_, ms, _) => ValueListenableBuilder<CursorInfo?>(
            valueListenable: app.cursor,
            builder: (_, c, _) => Text(
              tr('run_status_bar.recordingSStop', {
                'arg0': (ms / 1000).toStringAsFixed(1),
                'arg1': c == null
                    ? ''
                    : tr('run_status_bar.cursor', {
                        'arg0': c.x,
                        'arg1': c.y,
                        'arg2': c.px.toStringAsFixed(1),
                        'arg3': c.py.toStringAsFixed(1),
                        'arg4': c.hex,
                      }),
                'arg2': s.recordKey.toUpperCase(),
              }),
            ),
          ),
        ) as Widget,
      ),
      RunState.recCountdown => (
        const Color(0xFFE3A008),
        Text(tr('run_status_bar.recordingInSSwitchTo', {'arg0': app.countdown})),
      ),
      RunState.countdown => (
        const Color(0xFFE3A008),
        Text(
          tr('run_status_bar.startingInSSwitchWindows', {
            'arg0': app.countdown,
            'arg1': s.stopKey.toUpperCase(),
          }),
        ),
      ),
      RunState.paused => (
        const Color(0xFFE3A008),
        Text(
          tr('run_status_bar.pausedResumeStop', {'arg0': s.pauseKey.toUpperCase(), 'arg1': s.stopKeysLabel}),
        ),
      ),
      _ => (
        const Color(0xFF3FB950),
        ValueListenableBuilder<Map<String, String>>(
          valueListenable: app.shown,
          builder: (_, shown, _) => Text(
            tr('run_status_bar.runningPauseStop', {
              'arg0': s.dryRun ? tr('file_rules.dryRun') : '',
              'arg1': app.runGhost ? tr('run_status_bar.clicksSuppressed') : '',
              'arg2': s.pauseKey.toUpperCase(),
              'arg3': s.stopKeysLabel,
              'arg4': shown.isEmpty
                  ? ''
                  : '      ${shown.entries.map((e) => '${e.key}: ${e.value}').join('  ·  ')}',
            }),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ) as Widget,
      ),
    };
    final recording = app.state == RunState.recording;
    final canGhost = recording || app.isRunning;
    final ghostOn = recording ? app.ghost : app.runGhost || app.runGhostOnce;
    final key = s.ghostKey.isEmpty ? '' : ' (${s.ghostKey.toUpperCase()})';
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.16),
      padding: EdgeInsets.fromLTRB(14, canGhost ? 0 : 6, canGhost ? 6 : 14, canGhost ? 0 : 6),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
        child: Row(
          children: [
            Expanded(child: child),
            if (canGhost)
              if (!recording && !ghostOn)
                Tooltip(
                  message: tr('run_status_bar.skipTheNextClickOr', {
                    'arg0': s.ghostKey.isEmpty
                        ? ''
                        : tr('run_status_bar.shortcutShift', {'arg0': s.ghostKey.toUpperCase()}),
                  }),
                  child: TextButton(
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    onPressed: app.setRunGhostOnce,
                    child: Text(tr('run_status_bar.skipOnce')),
                  ),
                ),
            if (canGhost)
              Tooltip(
                message: recording
                    ? tr('run_status_bar.ghostModeRecordsClicksAnd')
                    : tr('run_status_bar.ghostModePreviewsClicksAnd'),
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: ghostOn ? const Color(0xFFE5484D) : null,
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => recording ? app.setGhost(!app.ghost) : app.setRunGhost(!app.runGhost),
                  icon: Text(
                    '👻',
                    style: TextStyle(fontSize: 15, color: ghostOn ? null : const Color(0x99FFFFFF)),
                  ),
                  label: Text(
                    app.runGhostOnce && !recording
                        ? tr('run_status_bar.waitingForNextAction')
                        : ghostOn
                        ? tr('run_status_bar.ghostModeOn', {'arg0': key})
                        : tr('run_status_bar.ghostMode', {'arg0': key}),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
