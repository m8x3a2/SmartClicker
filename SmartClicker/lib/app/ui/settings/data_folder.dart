// Settings → "Data folder": where scripts, pictures and settings are kept,
// and the questions asked when they move to another folder.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/storage/storage.dart';
import '../../state/app_controller.dart';
import '../widgets/page_parts.dart';

/// "12 КБ", "3.4 МБ", "1.2 ГБ".
String sizeText(int bytes) {
  if (bytes < 1024 * 1024) return tr('clipboard_screen.kb', {'arg0': (bytes / 1024).ceil()});
  if (bytes < 1024 * 1024 * 1024) {
    return tr('clipboard_screen.mb', {'arg0': (bytes / 1048576).toStringAsFixed(1)});
  }
  return tr('data_folder.gb', {'arg0': (bytes / 1073741824).toStringAsFixed(1)});
}

/// Text under the current data folder: where it is and why.
String dataFolderHint(AppController app) {
  final loc = app.paths.location;
  final where = switch (loc.kind) {
    DataKind.standard => tr('data_folder.windowsDefault'),
    DataKind.chosen => tr('data_folder.customFolder'),
    DataKind.portable => tr('data_folder.portableFolderBesideTheApp'),
  };
  final lost = loc.unreachable == null
      ? ''
      : tr('data_folder.cannotAccessRightNow', {'arg0': loc.unreachable});
  return '${app.paths.base}  ($where)$lost';
}

/// Asks for a folder (or takes [target]) and what to do with the data,
/// then moves it; the program restarts after that.
Future<void> chooseDataFolder(BuildContext context, AppController app, {String? target}) async {
  if (app.busy) {
    app.notify(tr('data_folder.dataFolder'), tr('data.stopTheScriptOrRecording'), level: 'warn');
    return;
  }
  String? to = target;
  if (to == null) {
    final picked = app.backend.pickFolder(
      title: tr('data_folder.smartclickerDataFolder'),
      start: app.paths.base,
    );
    if (picked == null) return;
    to = dataDirFor(picked);
  }
  if (samePath(to, app.paths.base)) {
    app.notify(tr('data_folder.dataFolder'), tr('data_folder.alreadyUsingThisFolder'));
    return;
  }
  if (!context.mounted) return;
  final mode = await showDialog<DataMove>(
    context: context,
    builder: (c) => _MoveDialog(from: app.paths.base, to: to!),
  );
  if (mode == null || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: Row(
        children: [
          SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
          SizedBox(width: 16),
          Text(tr('data_folder.movingData')),
        ],
      ),
    ),
  );
  final err = await app.changeDataFolderTo(to, mode);
  if (!context.mounted) return;
  Navigator.of(context).pop(); // the progress
  if (err != null) {
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(tr('data_folder.dataFolderUnchanged')),
        content: Text(err),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
  }
}

class _MoveDialog extends StatelessWidget {
  final String from, to;
  const _MoveDialog({required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    final existing = looksLikeData(to);
    final size = measureData(from);
    return AlertDialog(
      title: Text(tr('data_folder.changeDataFolder')),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('data_folder.currentNew', {'arg0': from, 'arg1': to})),
            const SizedBox(height: 12),
            if (existing)
              Text(tr('data_folder.theNewFolderAlreadyHas', {'arg0': scriptCount(to)}))
            else ...[
              Text(
                tr('data_folder.scriptsPicturesNotesSettingsHistory', {
                  'arg0': size.files,
                  'arg1': sizeText(size.bytes),
                }),
              ),
              const SizedBox(height: 8),
              Text(tr('data_folder.moveVerifiesTheCopyBefore')),
            ],
            const SizedBox(height: 8),
            Text(
              tr('data_folder.unsavedScriptsWillBeSaved'),
              style: TextStyle(color: mutedText, fontSize: 12.5),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('autorun_screen.cancel'))),
        if (existing)
          FilledButton(
            onPressed: () => Navigator.pop(context, DataMove.use),
            child: Text(tr('data_folder.useExistingData')),
          )
        else ...[
          TextButton(
            onPressed: () => Navigator.pop(context, DataMove.fresh),
            child: Text(tr('data_folder.startFresh')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, DataMove.copy),
            child: Text(tr('data_folder.copy')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, DataMove.move),
            child: Text(tr('data_folder.move')),
          ),
        ],
      ],
    );
  }
}
