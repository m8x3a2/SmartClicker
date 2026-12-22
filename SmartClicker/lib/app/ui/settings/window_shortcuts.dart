// Keys that work inside the program window (not changeable): the list shown
// on the settings page, so they are all written in one place.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

/// Sections of window keys: title → (keys, what they do). Keys of one entry
/// are separated by " / " (alternatives).
List<(String, List<(String, String)>)> get windowShortcuts => <(String, List<(String, String)>)>[
  (
    tr('window_shortcuts.everywhere'),
    [
      ('Ctrl+S', tr('window_shortcuts.saveScript')),
      ('Ctrl+K', tr('window_shortcuts.findACommandOrPage')),
      ('Ctrl+Shift+F', tr('window_shortcuts.searchAllScripts')),
      ('Ctrl+B', tr('window_shortcuts.cycleCodeBlocksAndSplit')),
    ],
  ),
  (
    tr('window_shortcuts.codeEditor'),
    [
      ('Ctrl+Z / Ctrl+Y', tr('window_shortcuts.undoRedoAlsoCtrlShift')),
      ('Ctrl+F / Ctrl+H', tr('window_shortcuts.findReplace')),
      ('F3 / Shift+F3', tr('window_shortcuts.nextPreviousMatch')),
      ('Alt+Z', tr('window_shortcuts.toggleLineWrapping')),
      ('Tab / Enter', tr('window_shortcuts.acceptSuggestionOrInsertIndentation')),
      ('Esc', tr('window_shortcuts.closeSuggestionsOrSearch')),
      (tr('window_shortcuts.shiftWheel'), tr('window_shortcuts.scrollHorizontallyWhenWrappingIs')),
    ],
  ),
  (
    tr('help_screen.blockEditor'),
    [
      ('↑ / ↓', tr('window_shortcuts.selectAdjacentBlock')),
      ('Alt+↑ / Alt+↓', tr('window_shortcuts.moveSelectedBlockUpOr')),
      ('Ctrl+C / Ctrl+X / Ctrl+V', tr('window_shortcuts.copyCutPasteBlock')),
      ('Ctrl+D', tr('window_shortcuts.duplicateBlock')),
      ('Delete', tr('window_shortcuts.deleteBlock')),
      ('Ctrl+Z / Ctrl+Y', tr('window_shortcuts.undoRedo')),
      ('Esc', tr('window_shortcuts.clearSelection')),
    ],
  ),
  (
    tr('window_shortcuts.pointColorAndRegionSelection'),
    [
      (tr('window_shortcuts.click'), tr('window_shortcuts.pickAPointOrColor')),
      ('Ctrl', tr('window_shortcuts.markARegionCornerWithout')),
      (tr('window_shortcuts.escRightClick'), tr('window_shortcuts.cancelSelection')),
    ],
  ),
];

/// One key entry: keys as small chips, then the explanation.
class ShortcutLine extends StatelessWidget {
  final String keys;
  final String what;
  const ShortcutLine(this.keys, this.what, {super.key});

  @override
  Widget build(BuildContext context) {
    final parts = keys.split(' / ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 230,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < parts.length; i++) ...[
                  if (i > 0) const Text('/', style: TextStyle(color: Color(0xFF8B92A1))),
                  _chip(parts[i]),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(what)),
          ),
        ],
      ),
    );
  }

  static Widget _chip(String k) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: const Color(0xFF1E2128),
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: const Color(0xFF454B58)),
    ),
    child: Text(k, style: const TextStyle(fontFamily: 'Consolas', fontSize: 12.5)),
  );
}

/// The rows of the card: a small heading for every section.
List<Widget> windowShortcutRows() => [
  for (final (title, items) in windowShortcuts) ...[
    Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
      child: Text(
        title,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF8B92A1)),
      ),
    ),
    for (final (keys, what) in items) ShortcutLine(keys, what),
  ],
];
