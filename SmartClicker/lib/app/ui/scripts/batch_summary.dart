// Window with the summary of "run every script of a folder without clicks".

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';

Future<void> showBatchSummary(BuildContext context, AppController app, BatchSummary s) {
  final good = s.results.where((r) => r.fine).length;
  final checks = s.results.any((r) => r.expected != null);
  return showDialog<void>(
    context: context,
    builder: (ctx) {
      final t = Theme.of(ctx);
      return AlertDialog(
        title: Text(
          tr('batch_summary.ofPassed', {
            'arg0': s.folder,
            'arg1': s.cancelled ? tr('batch.interrupted') : '',
            'arg2': good,
            'arg3': s.results.length,
          }),
        ),
        content: SizedBox(
          width: 620,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checks
                      ? tr('batch_summary.dryRunsUpToS', {'arg0': AppControllerBatch.batchLimitSec})
                      : tr('batch_summary.dryRunForUpTo', {'arg0': AppControllerBatch.batchLimitSec}),
                  style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                for (final r in s.results)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          r.fine ? Icons.check_circle_outline : Icons.error_outline,
                          size: 20,
                          color: r.fine ? const Color(0xFF3FB950) : t.colorScheme.error,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.script, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text(
                                tr('batch_summary.s', {
                                  'arg0': r.statusLabel,
                                  'arg1': r.expected != null && r.fine ? tr('batch_summary.expected') : '',
                                  'arg2': (r.ms / 1000).toStringAsFixed(1),
                                  'arg3': r.actions > 0
                                      ? tr('batch_summary.actions', {'arg0': r.actions})
                                      : '',
                                  'arg4': r.warnings > 0
                                      ? tr('batch_summary.warnings', {'arg0': r.warnings})
                                      : '',
                                }),
                                style: TextStyle(fontSize: 12.5, color: t.colorScheme.onSurfaceVariant),
                              ),
                              if (r.error != null)
                                Text(
                                  tr('batch_summary.error', {
                                    'arg0': r.line > 0 ? tr('batch.line', {'arg0': r.line}) : '',
                                    'arg1': r.error,
                                  }),
                                  style: TextStyle(fontSize: 12.5, color: t.colorScheme.error),
                                ),
                              if (r.lastLog.isNotEmpty)
                                Text(
                                  tr('batch_summary.log', {'arg0': r.lastLog}),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12.5, color: t.colorScheme.onSurfaceVariant),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: s.asText()));
              app.notify(tr('block_actions.copied'), tr('batch_summary.summaryCopied'), level: 'ok');
            },
            child: Text(tr('batch_summary.copySummary')),
          ),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('clipboard_screen.close'))),
        ],
      );
    },
  );
}
