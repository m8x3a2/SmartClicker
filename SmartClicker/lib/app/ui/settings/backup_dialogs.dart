// Settings → data: the windows of "restore from a backup" and "reset
// everything" (both offer to save a backup of the current data first).

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/storage/backup.dart';
import '../../state/app_controller.dart';

String _date(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year} ${two(d.hour)}:${two(d.minute)}';
}

/// "Restore from a backup…": pick the file, show what is in it, confirm.
Future<void> restoreBackupDialog(BuildContext context, AppController app) async {
  final backup = app.openBackup();
  if (backup == null || !context.mounted) return;
  final now = countData(app.paths.base);
  final v = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(tr('backup_dialogs.restoreBackup')),
      content: SizedBox(
        width: 460,
        child: Text(
          tr('backup_dialogs.backupContainsSettingsSchedulesAutorun', {
            'arg0': backup.info.created == null
                ? ''
                : tr('backup_dialogs.from', {'arg0': _date(backup.info.created!)}),
            'arg1': backup.info.describe(),
            'arg2': now.describe(),
          }),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
        TextButton(
          onPressed: () => Navigator.pop(ctx, 'backup'),
          child: Text(tr('backup_dialogs.backUpCurrentDataFirst')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, 'restore'),
          child: Text(tr('backup_dialogs.restore')),
        ),
      ],
    ),
  );
  if (v == 'backup' && !app.saveBackup()) return;
  if (v == 'backup' || v == 'restore') app.restoreFromBackup(backup.files);
}

/// "Reset everything…": the program as just installed. The word from the
/// settings (`reset` by default) must be typed: it deletes everything at once.
Future<void> resetEverythingDialog(BuildContext context, AppController app) async {
  final now = countData(app.paths.base);
  final need = app.settings.resetWord;
  final word = TextEditingController();
  final v = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final t = Theme.of(ctx);
        final ok = word.text.trim().toLowerCase() == need.toLowerCase();
        return AlertDialog(
          icon: Icon(Icons.restart_alt, color: t.colorScheme.error),
          title: Text(tr('backup_dialogs.resetEverything')),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('backup_dialogs.resetRemovesSettingsShortcutsSchedules', {'arg0': now.describe()})),
                const SizedBox(height: 14),
                TextField(
                  controller: word,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: tr('backup_dialogs.typeToConfirm', {'arg0': need}),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            TextButton(
              onPressed: ok ? () => Navigator.pop(ctx, 'backup') : null,
              child: Text(tr('backup_dialogs.backUpAndReset')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: t.colorScheme.error,
                foregroundColor: t.colorScheme.onError,
              ),
              onPressed: ok ? () => Navigator.pop(ctx, 'reset') : null,
              child: Text(tr('backup_dialogs.resetEverything1203')),
            ),
          ],
        );
      },
    ),
  );
  if (v == 'backup' && !app.saveBackup()) return;
  if (v == 'backup' || v == 'reset') app.resetEverything();
}
