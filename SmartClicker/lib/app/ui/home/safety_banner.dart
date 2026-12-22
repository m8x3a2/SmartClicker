// Strip above the pages: safe mode is on, or automation waits after a start
// together with Windows — with the buttons to turn it on.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';

class SafetyBanner extends StatelessWidget {
  final AppController app;
  const SafetyBanner({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final wait = app.automationWaitSec;
        final safe = app.safeMode;
        final off = !safe && app.automationOff;
        if (!safe && !off && wait == 0) return const SizedBox.shrink();
        final color = safe ? const Color(0xFF6B4A12) : const Color(0xFF24405F);
        final text = safe
            ? tr('safety_banner.safeModeSchedulesAutorunAnd', {'arg0': app.safeReason})
            : off
            ? tr('safety_banner.schedulesAutorunAndAutomaticRestarts')
            : tr('safety_banner.windowsStartupSchedulesAndAutorun', {
                'arg0': wait ~/ 60,
                'arg1': (wait % 60).toString().padLeft(2, '0'),
              });
        return Material(
          color: color,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
            child: Row(
              children: [
                Icon(
                  safe
                      ? Icons.shield
                      : off
                      ? Icons.pause_circle_outline
                      : Icons.timer_outlined,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
                const SizedBox(width: 8),
                if (!safe && !off)
                  TextButton(
                    onPressed: app.keepAutomationOff,
                    child: Text(tr('safety_banner.keepOffUntilRestart')),
                  ),
                FilledButton.tonal(
                  onPressed: app.enableAutomationNow,
                  child: Text(
                    safe
                        ? tr('safety_banner.exitSafeMode')
                        : off
                        ? tr('safety_banner.enable')
                        : tr('safety_banner.enableNow'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
