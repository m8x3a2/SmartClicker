// The window «Корзина»: deleted scripts, folders and pictures — put back,
// delete for good, empty. Kept 30 days.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/storage/trash.dart';
import '../../state/app_controller.dart';
import '../widgets/page_parts.dart';

Future<void> showTrash(BuildContext context, AppController app) => showDialog<void>(
  context: context,
  builder: (c) => ListenableBuilder(
    listenable: app,
    builder: (c, _) {
      final items = app.trash.entries;
      final now = DateTime.now();
      return AlertDialog(
        title: Text(tr('clipboard_screen.queue', {'arg0': items.length})),
        content: SizedBox(
          width: 560,
          height: 400,
          child: items.isEmpty
              ? Center(
                  child: Text(
                    tr('trash_dialog.deletedScriptsFoldersAndImages', {'arg0': trashDays}),
                    style: TextStyle(color: mutedText),
                  ),
                )
              : ListView(
                  children: [
                    for (final e in items)
                      ListTile(
                        dense: true,
                        leading: Icon(switch (e.kind) {
                          'folder' => Icons.folder_outlined,
                          'picture' => Icons.image_outlined,
                          _ => Icons.description_outlined,
                        }),
                        title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          tr('trash_dialog.deletedExpiresInDays', {
                            'arg0': timeStamp(e.deletedAt),
                            'arg1': e.daysLeft(now),
                          }),
                          style: const TextStyle(color: mutedText),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  app.notify(tr('trash_dialog.trash'), app.restoreFromTrash(e), level: 'ok'),
                              child: Text(tr('clipboard_screen.restore')),
                            ),
                            IconButton(
                              tooltip: tr('trash_dialog.deletePermanently'),
                              icon: const Icon(Icons.delete_forever_outlined, size: 18),
                              onPressed: () => app.deleteForever(e),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: items.isEmpty
                ? null
                : () async {
                    final ok = await showDialog<bool>(
                      context: c,
                      builder: (d) => AlertDialog(
                        title: Text(tr('trash_dialog.emptyTrash')),
                        content: Text(
                          tr('trash_dialog.permanentlyDeleteItemsThisCannot', {'arg0': items.length}),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(d, false),
                            child: Text(tr('autorun_screen.cancel')),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(d, true),
                            child: Text(tr('history_screen.clear')),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) app.emptyTrash();
                  },
            child: Text(tr('clipboard_screen.clearQueue')),
          ),
          FilledButton(onPressed: () => Navigator.pop(c), child: Text(tr('clipboard_screen.close'))),
        ],
      );
    },
  ),
);
