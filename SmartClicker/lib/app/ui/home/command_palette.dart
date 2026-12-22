// Command palette (Ctrl+K): a search over the actions, pages and settings of
// the program and the scripts — type a few letters, Enter does it.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../new_script/new_script_dialog.dart';
import '../scripts/profile_dialog.dart';
import '../scripts/search_dialog.dart';
import '../scripts/share_dialogs.dart' show importFromZip;
import '../scripts/trash_dialog.dart';
import '../scripts/versions_dialog.dart';
import '../settings/quick_settings.dart';
import '../widgets/page_parts.dart';

class PaletteCommand {
  final String title;

  /// Other words it is found by ("тест" for «Тест без кликов»…).
  final String keywords;
  final IconData icon;
  final VoidCallback action;
  const PaletteCommand(this.title, this.icon, this.action, {this.keywords = ''});
}

/// How well [query] fits a command: every word of the query must be in the
/// title or keywords; a title starting with the query is the best. 0 — no.
int paletteScore(String title, String keywords, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return 1;
  final t = title.toLowerCase(), all = '$t ${keywords.toLowerCase()}';
  final words = q.split(RegExp(r'\s+'));
  if (!words.every(all.contains)) return 0;
  if (t.startsWith(q)) return 4;
  if (t.contains(q)) return 3;
  return words.every(t.contains) ? 2 : 1;
}

/// The commands; [goPage] switches the page on the left.
List<PaletteCommand> paletteCommands(BuildContext context, AppController app, void Function(int) goPage) {
  final s = app.settings;
  void toggle(void Function() change, String what, bool on) {
    change();
    app.saveSettings();
    app.notify(
      tr('command_palette.settings'),
      '$what: ${on ? tr('command_palette.on') : tr('command_palette.off')}',
      level: 'ok',
    );
  }

  return [
    // Pages
    PaletteCommand(
      tr('command_palette.scripts'),
      Icons.code,
      () => goPage(0),
      keywords: tr('command_palette.pageEditorList'),
    ),
    PaletteCommand(
      tr('command_palette.tools'),
      Icons.my_location,
      () => goPage(1),
      keywords: tr('command_palette.pageCoordinatesColor'),
    ),
    PaletteCommand(
      tr('autorun.autorun'),
      Icons.schedule,
      () => goPage(2),
      keywords: tr('command_palette.pageScheduleProgramFile'),
    ),
    PaletteCommand(
      tr('command_palette.runHistory'),
      Icons.history,
      () => goPage(3),
      keywords: tr('command_palette.pageFiltersErrors'),
    ),
    PaletteCommand(
      tr('help_screen.help'),
      Icons.menu_book,
      () => goPage(4),
      keywords: tr('command_palette.pageGuideManualLanguage'),
    ),
    PaletteCommand(
      tr('command_palette.pictures'),
      Icons.image_search,
      () => goPage(5),
      keywords: tr('command_palette.pageRecognitionTextOcr'),
    ),
    PaletteCommand(
      tr('clipboard.clipboard'),
      Icons.content_paste,
      () => goPage(6),
      keywords: tr('command_palette.pageClipboardHistory'),
    ),
    PaletteCommand(
      tr('command_palette.settings'),
      Icons.settings,
      () => goPage(7),
      keywords: tr('command_palette.pagePreferences'),
    ),
    // Run
    PaletteCommand(tr('command_palette.runCurrentScript'), Icons.play_arrow, () {
      goPage(0);
      app.run();
    }, keywords: tr('command_palette.runStartLaunch')),
    PaletteCommand(tr('command_palette.runStepByStep'), Icons.skip_next, () {
      goPage(0);
      app.run(step: true);
    }, keywords: tr('command_palette.debugStep')),
    PaletteCommand(tr('command_palette.runSlowly'), Icons.slow_motion_video, () {
      goPage(0);
      app.run(slow: true);
    }, keywords: tr('command_palette.debugSlow')),
    PaletteCommand(
      tr('command_palette.stopScriptOrRecording'),
      Icons.stop,
      app.stop,
      keywords: tr('command_palette.stop'),
    ),
    PaletteCommand(tr('command_palette.pauseResume'), Icons.pause, app.togglePause),
    PaletteCommand(
      tr('command_palette.recordActions'),
      Icons.fiber_manual_record,
      app.toggleRecording,
      keywords: tr('command_palette.record'),
    ),
    PaletteCommand(
      s.dryRun ? tr('command_palette.disableDryRun') : tr('command_palette.enableDryRun'),
      Icons.science_outlined,
      () => toggle(() => s.dryRun = !s.dryRun, tr('command_palette.dryRun'), !s.dryRun),
      keywords: tr('command_palette.testSimulationNoClicks'),
    ),
    PaletteCommand(
      tr('command_palette.checkScriptForErrors'),
      Icons.rule,
      app.checkNow,
      keywords: tr('command_palette.check'),
    ),
    PaletteCommand(
      tr('command_palette.lastRunProfile'),
      Icons.speed,
      () => showProfile(context, app),
      keywords: tr('command_palette.slowTimingPerformanceProfiler'),
    ),
    // Scripts
    PaletteCommand(
      tr('command_palette.newScript'),
      Icons.note_add_outlined,
      () => showNewScript(context, app),
      keywords: tr('command_palette.createTemplate'),
    ),
    PaletteCommand(tr('autorun_screen.save'), Icons.save_outlined, app.save, keywords: 'ctrl+s'),
    PaletteCommand(tr('command_palette.saveAllScripts'), Icons.save, app.saveAll),
    PaletteCommand(
      tr('command_palette.searchAllScripts'),
      Icons.manage_search,
      () => showScriptSearch(context, app),
      keywords: tr('command_palette.findCtrlShiftF'),
    ),
    PaletteCommand(
      tr('command_palette.trash'),
      Icons.restore_from_trash_outlined,
      () => showTrash(context, app),
      keywords: tr('command_palette.deletedRestoreRecover'),
    ),
    if (app.current != null)
      PaletteCommand(
        tr('command_palette.scriptVersions'),
        Icons.history_edu_outlined,
        () => showVersions(context, app, app.current!),
        keywords: tr('command_palette.historyRestorePreviousVersion'),
      ),
    PaletteCommand(tr('command_palette.exportAllScriptsToZip'), Icons.archive_outlined, app.exportScripts),
    PaletteCommand(
      tr('command_palette.importFromZip'),
      Icons.unarchive_outlined,
      () => importFromZip(context, app),
    ),
    PaletteCommand(tr('command_palette.restoreExamples'), Icons.auto_awesome_outlined, app.restoreExamples),
    PaletteCommand(
      tr('command_palette.addSettingsTestScripts'),
      Icons.fact_check_outlined,
      app.addCheckScripts,
    ),
    // Tools
    PaletteCommand(
      tr('command_palette.pickCoordinates'),
      Icons.ads_click,
      () => app.startPick('point'),
      keywords: tr('command_palette.pointCoordinatesF'),
    ),
    PaletteCommand(
      tr('command_palette.pickColor'),
      Icons.colorize_outlined,
      () => app.startPick('color'),
      keywords: tr('command_palette.colorEyedropperPixelPoint'),
    ),
    PaletteCommand(
      tr('command_palette.selectRegion'),
      Icons.crop,
      () => app.startPick('region'),
      keywords: tr('command_palette.areaImageCapture'),
    ),
    PaletteCommand(
      tr('command_palette.clearAllMarkers'),
      Icons.location_off_outlined,
      app.clearLandmarks,
      keywords: tr('command_palette.fMarkers'),
    ),
    PaletteCommand(
      tr('command_palette.alwaysOnTopMiniPanel'),
      Icons.picture_in_picture_alt,
      () => app.setCompact(true),
      keywords: tr('command_palette.compact'),
    ),
    PaletteCommand(
      tr('command_palette.minimizeToTray'),
      Icons.minimize,
      app.hideToTray,
      keywords: tr('command_palette.hide'),
    ),
    PaletteCommand(tr('command_palette.quickSettings'), Icons.tune, () => showQuickSettings(context, app)),
    // Data and settings
    PaletteCommand(
      tr('command_palette.backUpEverything'),
      Icons.backup_outlined,
      app.saveBackup,
      keywords: tr('command_palette.backupSave'),
    ),
    PaletteCommand(
      tr('command_palette.openDataFolder'),
      Icons.folder_open,
      () => app.openFolder(app.paths.base),
      keywords: tr('command_palette.appdataFiles'),
    ),
    PaletteCommand(
      tr('command_palette.openFilesFolderPicturesJson'),
      Icons.folder_outlined,
      () => app.openFolder(app.paths.files),
    ),
    PaletteCommand(
      s.showClicks ? tr('command_palette.hideClickLocation') : tr('command_palette.showClickLocation'),
      Icons.radio_button_checked,
      () => toggle(() => s.showClicks = !s.showClicks, tr('command_palette.clickLocation'), !s.showClicks),
      keywords: tr('command_palette.markerRing'),
    ),
    PaletteCommand(
      s.clipHistory
          ? tr('command_palette.disableClipboardHistory')
          : tr('command_palette.enableClipboardHistory'),
      Icons.content_paste_go,
      () => app.setClipHistory(!s.clipHistory),
      keywords: tr('command_palette.clipboardCopy'),
    ),
    if (app.safeMode || app.automationOff || app.automationWaitSec > 0)
      PaletteCommand(
        tr('command_palette.enableAutomationExitSafeMode'),
        Icons.shield_outlined,
        app.enableAutomationNow,
        keywords: tr('command_palette.safeModeSchedule'),
      ),
    // Scripts by name
    for (final name in app.scripts)
      PaletteCommand(tr('command_palette.openScript', {'arg0': name}), Icons.description_outlined, () {
        app.open(name);
        goPage(0);
      }),
  ];
}

Future<void> showCommandPalette(BuildContext context, AppController app, void Function(int) goPage) =>
    showDialog<void>(context: context, builder: (c) => _Palette(paletteCommands(context, app, goPage)));

class _Palette extends StatefulWidget {
  final List<PaletteCommand> commands;
  const _Palette(this.commands);

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  final _query = TextEditingController();
  int _sel = 0;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  List<PaletteCommand> _found() {
    final scored = [
      for (final c in widget.commands)
        if (paletteScore(c.title, c.keywords, _query.text) case final s when s > 0) (c, s),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (c, _) in scored.take(60)) c];
  }

  void _do(PaletteCommand c) {
    Navigator.pop(context);
    c.action();
  }

  @override
  Widget build(BuildContext context) {
    final found = _found();
    if (_sel >= found.length) _sel = found.isEmpty ? 0 : found.length - 1;
    return Dialog(
      alignment: const Alignment(0, -0.6),
      child: SizedBox(
        width: 560,
        height: 420,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                setState(() => _sel = (_sel + 1).clamp(0, found.length - 1)),
            const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                setState(() => _sel = (_sel - 1).clamp(0, found.length - 1)),
            const SingleActivator(LogicalKeyboardKey.enter): () {
              if (found.isNotEmpty) _do(found[_sel]);
            },
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  onChanged: (_) => setState(() => _sel = 0),
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.bolt, size: 18),
                    hintText: tr('command_palette.searchCommandsOrScripts'),
                  ),
                ),
              ),
              Expanded(
                child: found.isEmpty
                    ? Center(
                        child: Text(tr('command_palette.noResults'), style: TextStyle(color: mutedText)),
                      )
                    : ListView.builder(
                        itemCount: found.length,
                        itemBuilder: (_, i) => ListTile(
                          dense: true,
                          selected: i == _sel,
                          selectedTileColor: const Color(0xFF2A2F3A),
                          leading: Icon(found[i].icon, size: 18),
                          title: Text(found[i].title, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () => _do(found[i]),
                        ),
                      ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Text(
                  tr('command_palette.selectEnterConfirmEscClose'),
                  style: TextStyle(color: mutedText, fontSize: 11.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
