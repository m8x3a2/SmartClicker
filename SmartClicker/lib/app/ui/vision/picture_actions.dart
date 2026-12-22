// Dialogs of the "Pictures" page for a saved picture: where scripts use it,
// renaming with the scripts fixed (after confirmation), deleting.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../../core/lang/picture_refs.dart';
import '../../state/app_controller.dart';
import '../editor/code_editor.dart';
import '../widgets/page_parts.dart';

/// The lines that mention the picture, grouped by script; a click on a line
/// (when [onOpen] is given) opens the script there. With [rename] each line
/// is shown as it will be after renaming.
Widget _usesList(
  List<PictureUse> uses, {
  ({String from, String to})? rename,
  void Function(String, int)? onOpen,
}) {
  String after(String line) => renamePictureRefs(line, findPictureRefs(line, rename!.from), rename.to);
  return ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 320),
    child: ListView(
      shrinkWrap: true,
      children: [
        for (final u in uses) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 2),
            child: Text(
              '${u.script}${u.unsaved ? tr('picture_actions.unsavedChanges') : ''}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          for (final r in u.refs)
            InkWell(
              onTap: onOpen == null ? null : () => onOpen(u.script, r.line),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 6),
                child: Text(
                  tr('picture_actions.line', {
                    'arg0': r.line,
                    'arg1': r.lineText,
                    'arg2': rename == null ? '' : '\n        →  ${after(r.lineText)}',
                    'arg3': r.direct ? '' : tr('picture_actions.sameName'),
                  }),
                  style: codeStyle.copyWith(fontSize: 12.5),
                ),
              ),
            ),
        ],
      ],
    ),
  );
}

/// "Where used": scripts and lines; a click opens the script on that line.
Future<void> showPictureUses(BuildContext context, AppController app, String name) {
  final uses = app.pictureUses(name);
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr('picture_actions.referencesTo', {'arg0': name})),
      content: SizedBox(
        width: 620,
        child: uses.isEmpty
            ? Text(tr('picture_actions.noScriptsReferToThis'))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('picture_actions.clickALineToOpen'),
                    style: TextStyle(color: mutedText, fontSize: 12.5),
                  ),
                  _usesList(
                    uses,
                    onOpen: (script, line) {
                      Navigator.pop(c);
                      app.openScriptAt(script, line);
                    },
                  ),
                ],
              ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('clipboard_screen.close')))],
    ),
  );
}

/// Renames a saved picture. If scripts use it, asks whether to fix them
/// (showing every line that changes). Returns true when renamed.
Future<bool> renamePictureWithScripts(
  BuildContext context,
  AppController app,
  String old,
  String name,
) async {
  final uses = app.pictureUses(old);
  var fix = false;
  if (uses.isNotEmpty) {
    final count = uses.length;
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('«$old» → «$name»'),
        content: SizedBox(
          width: 640,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('picture_actions.usedByTheseReferencesCan', {'arg0': count, 'arg1': _scripts(count)})),
              _usesList(uses, rename: (from: old, to: name)),
              const SizedBox(height: 10),
              Text(
                tr('picture_actions.renamingOnlyTheFileWill'),
                style: TextStyle(color: mutedText, fontSize: 12.5),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(tr('autorun_screen.cancel'))),
          TextButton(
            onPressed: () => Navigator.pop(c, 'file'),
            child: Text(tr('picture_actions.renameFileOnly')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, 'fix'),
            child: Text(tr('picture_actions.renameAndUpdate', {'arg0': count, 'arg1': _scripts(count)})),
          ),
        ],
      ),
    );
    if (choice == null) return false;
    fix = choice == 'fix';
  }
  final err = app.renamePicture(old, name, fix: fix);
  if (err != null) {
    app.notify(tr('picture_actions.renameCanceled'), err, level: 'warn');
    return false;
  }
  app.notify(
    tr('picture_actions.pictureRenamed'),
    fix
        ? tr('picture_actions.scriptsUpdated', {'arg0': old, 'arg1': name, 'arg2': uses.length})
        : uses.isEmpty
        ? '«$old» → «$name»'
        : tr('picture_actions.noScriptsChanged', {'arg0': old, 'arg1': name}),
    level: fix || uses.isEmpty ? 'ok' : 'warn',
  );
  return true;
}

/// Deletes a saved picture after confirmation; warns where it is used.
Future<bool> deletePictureAsk(BuildContext context, AppController app, String name) async {
  final uses = app.pictureUses(name);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr('picture_actions.deletePicture', {'arg0': name})),
      content: SizedBox(
        width: 620,
        child: uses.isEmpty
            ? Text(tr('picture_actions.noScriptsUseItIt'))
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('picture_actions.usedByTheseReferencesWill', {
                      'arg0': uses.length,
                      'arg1': _scripts(uses.length),
                    }),
                  ),
                  _usesList(uses),
                ],
              ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('autorun_screen.cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('guard_tab.delete'))),
      ],
    ),
  );
  if (ok != true) return false;
  final err = app.deletePicture(name);
  if (err != null) app.notify(tr('picture_actions.notDeleted'), err, level: 'warn');
  return err == null;
}

String _scripts(int n) {
  final m10 = n % 10, m100 = n % 100;
  if (m10 == 1 && m100 != 11) return tr('picture_actions.script');
  if (m10 >= 2 && m10 <= 4 && (m100 < 12 || m100 > 14)) return tr('picture_actions.scripts');
  return tr('picture_actions.scripts1467');
}
