// Quick settings next to the "Record" button and controls shared with the settings page.

import '../../l10n/l10n.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../../../core/vision/ocr.dart';
import '../widgets/page_parts.dart';

Map<String, String> get recordModeLabels => {
  'clicks': tr('quick_settings.clicksAndKeysOnly'),
  'hover': tr('quick_settings.clicksCursorStops'),
  'full': tr('quick_settings.fullMousePath'),
};

/// "Percent / pixels" switch, used in the settings and in quick settings.
Widget coordFormatControl(AppController app) => SegmentedButton<bool>(
  showSelectedIcon: false,
  style: const ButtonStyle(visualDensity: VisualDensity.compact),
  segments: [
    ButtonSegment(value: true, label: Text(tr('quick_settings.percentages'))),
    ButtonSegment(value: false, label: Text(tr('quick_settings.pixels'))),
  ],
  selected: {app.settings.recPercent},
  onSelectionChanged: (v) {
    app.settings.recPercent = v.first;
    app.saveSettings();
  },
);

/// The settings needed most often, one click away from the editor.
Future<void> showQuickSettings(BuildContext context, AppController app) => showDialog<void>(
  context: context,
  builder: (ctx) => Dialog(
    alignment: Alignment.topCenter,
    insetPadding: const EdgeInsets.fromLTRB(24, 64, 24, 24),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: ListenableBuilder(
        listenable: app,
        builder: (_, _) {
          final s = app.settings;
          Widget title(String t) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
            child: Text(
              t,
              style: const TextStyle(fontSize: 12.5, color: mutedText, fontWeight: FontWeight.w600),
            ),
          );
          Widget toggle(String label, String hint, bool value, void Function(bool) set) => SwitchListTile(
            dense: true,
            title: Text(label),
            subtitle: Text(hint, style: const TextStyle(color: mutedText, fontSize: 12)),
            value: value,
            onChanged: (v) {
              set(v);
              app.saveSettings();
            },
          );
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr('quick_settings.quickSettings'),
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                        ),
                      ),
                      IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                ),
                title(tr('quick_settings.mouseRecording')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in recordModeLabels.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: s.recMode == e.key,
                          onSelected: (_) {
                            s.recMode = e.key;
                            app.saveSettings();
                          },
                        ),
                    ],
                  ),
                ),
                title(tr('quick_settings.screenTextAndImages')),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final e in ocrEngineLabels.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: s.ocrEngine == e.key,
                          onSelected: (_) {
                            s.ocrEngine = e.key;
                            s.ocrChosen = true;
                            app.saveSettings();
                          },
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.crop_free, size: 16),
                        label: Text(tr('command_palette.selectRegion')),
                        onPressed: () {
                          Navigator.pop(ctx);
                          app.startPick('region');
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.image_search, size: 16),
                        label: Text(tr('quick_settings.picturesAndText')),
                        onPressed: () {
                          Navigator.pop(ctx);
                          app.openPage('vision');
                        },
                      ),
                    ],
                  ),
                ),
                title(tr('quick_settings.recording')),
                toggle(
                  tr('quick_settings.linkToWindows'),
                  tr('quick_settings.useFocusWindowInsteadOf'),
                  s.recWindow,
                  (v) => s.recWindow = v,
                ),
                if (s.recWindow)
                  toggle(
                    tr('quick_settings.clickOnlyInTheTarget'),
                    tr('quick_settings.bringTheRequiredWindowTo'),
                    s.recRequireWindow,
                    (v) => s.recRequireWindow = v,
                  ),
                toggle(
                  tr('quick_settings.recordTypingAsType'),
                  tr('quick_settings.onRecordsLettersOffRecords'),
                  s.recText,
                  (v) => s.recText = v,
                ),
                toggle(
                  tr('quick_settings.systemShortcuts'),
                  tr('quick_settings.includeWinShiftSAlt'),
                  s.recSystemKeys,
                  (v) => s.recSystemKeys = v,
                ),
                toggle(
                  tr('quick_settings.smartDelays'),
                  tr('quick_settings.roundDelaysAndRemoveTiny'),
                  s.recSmart,
                  (v) => s.recSmart = v,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: Row(
                    children: [
                      Expanded(child: Text(tr('quick_settings.coordinateFormat'))),
                      coordFormatControl(app),
                    ],
                  ),
                ),
                const Divider(height: 14),
                title(tr('quick_settings.run')),
                toggle(
                  tr('command_palette.dryRun'),
                  tr('quick_settings.logActionsWithoutSendingClicks'),
                  s.dryRun,
                  (v) => s.dryRun = v,
                ),
                toggle(
                  tr('quick_settings.showClickLocation'),
                  tr('quick_settings.displayAMarkerBeforeEach'),
                  s.showClicks,
                  (v) => s.showClicks = v,
                ),
                toggle(
                  tr('quick_settings.smoothMouseMovement'),
                  tr('quick_settings.curvedPathsAndNaturalDelays'),
                  s.human,
                  (v) => s.human = v,
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    tr('quick_settings.forMoreOptionsOpenSettings'),
                    style: TextStyle(color: mutedText, fontSize: 12),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  ),
);

// ------------------------------------------------------------------ settings
