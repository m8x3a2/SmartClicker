// The "Settings" page: blocks of settings, each with a reset button, and "reset all".

import 'ai_settings_dialog.dart';
import 'click_mark_control.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import '../../../core/storage/storage.dart';
import '../editor/code_editor.dart' show wrapMark;
import '../widgets/page_parts.dart';
import '../widgets/hotkey_dialog.dart';
import 'quick_settings.dart';
import 'window_shortcuts.dart';
import 'access_card.dart';
import 'data_folder.dart';
import 'backup_dialogs.dart';
import 'language_card.dart';
import '../../l10n/l10n.dart';

class SettingsPage extends StatelessWidget {
  final AppController app;
  const SettingsPage({super.key, required this.app});

  /// Asks and puts the settings of [keys] back to their defaults.
  Future<void> _reset(BuildContext context, String what, Iterable<String> keys) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(what),
        content: Text(tr('settings_screen.restoreDefaultsScriptsScriptShortcuts')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('autorun_screen.cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('script_toolbar.reset'))),
        ],
      ),
    );
    if (ok == true) app.resetSettings(keys);
  }

  /// A titled block of settings with thin lines between the rows and a
  /// button that resets the settings of [group].
  Widget _card(BuildContext context, String title, String group, List<Widget> rows) {
    // A card without settings of its own (the data folder) has no reset.
    final keys = settingsGroups[group] ?? const <String>[];
    final changed = !app.settings.isDefault(keys);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: const Color(0xFF272B34),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFF363B47)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 6),
                    child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ),
                if (keys.isNotEmpty)
                  Tooltip(
                    message: changed
                        ? tr('settings_screen.restoreDefaultsInThisSection')
                        : tr('settings_screen.alreadyUsingDefaults'),
                    child: TextButton.icon(
                      style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                      icon: const Icon(Icons.settings_backup_restore, size: 16),
                      label: Text(tr('script_toolbar.reset')),
                      onPressed: changed
                          ? () => _reset(context, tr('settings_screen.reset', {'arg0': title}), keys)
                          : null,
                    ),
                  ),
              ],
            ),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 9, color: Color(0xFF343944)),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, Widget control, {String? hint}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              if (hint != null) Text(hint, style: const TextStyle(color: mutedText, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(width: 16),
        control,
      ],
    ),
  );

  Widget _key(BuildContext context, String value, void Function(String) set, {bool optional = false}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      OutlinedButton(
        onPressed: app.busy
            ? null
            : () async {
                final combo = await captureHotkey(context, app);
                if (combo == null) return;
                if (app.hotkeyTaken(combo, value)) {
                  app.notify(
                    tr('clipboard_screen.shortcutInUse'),
                    tr('clipboard_screen.isAlreadyAssignedToAn', {'arg0': combo.toUpperCase()}),
                    level: 'warn',
                  );
                  return;
                }
                set(combo);
                app.saveSettings();
              },
        child: Text(value.isEmpty ? tr('settings_screen.notSet') : value.toUpperCase()),
      ),
      if (optional && value.isNotEmpty)
        IconButton(
          tooltip: tr('settings_screen.remove'),
          icon: const Icon(Icons.close, size: 16),
          onPressed: () {
            set('');
            app.saveSettings();
          },
        ),
    ],
  );

  Widget _int(int value, void Function(int) set, {int min = 0, int max = 1000000}) => SizedBox(
    width: 110,
    child: TextFormField(
      initialValue: '$value',
      textAlign: TextAlign.right,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(isDense: true),
      onFieldSubmitted: (t) {
        set((int.tryParse(t) ?? value).clamp(min, max));
        app.saveSettings();
      },
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      onChanged: (t) {
        final v = int.tryParse(t);
        if (v != null && v >= min && v <= max) {
          set(v);
          writeLater();
        }
      },
    ),
  );

  void writeLater() => app.saveSettingsQuiet();

  Widget _dataCard(BuildContext context) {
    final kind = app.paths.location.kind;
    final portable = portableDir(exeDir());
    return _card(context, tr('data_folder.dataFolder'), 'data', [
      _row(
        tr('settings_screen.locationOfScriptsPicturesNotes'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(onPressed: () => app.openFolder(app.paths.base), child: Text(tr('script_list.open'))),
            OutlinedButton(
              onPressed: app.busy ? null : () => chooseDataFolder(context, app),
              child: Text(tr('settings_screen.change')),
            ),
          ],
        ),
        hint: dataFolderHint(app),
      ),
      if (kind != DataKind.portable)
        _row(
          tr('settings_screen.portableFolderBesideApp'),
          OutlinedButton(
            onPressed: app.busy ? null : () => chooseDataFolder(context, app, target: portable),
            child: Text(tr('settings_screen.moveHere')),
          ),
          hint: tr('settings_screen.copyTheProgramAndScripts', {'arg0': portable}),
        ),
      if (kind != DataKind.standard)
        _row(
          tr('settings_screen.defaultFolder'),
          OutlinedButton(
            onPressed: app.busy ? null : () => chooseDataFolder(context, app, target: standardDataDir()),
            child: Text(tr('clipboard_screen.restore')),
          ),
          hint: standardDataDir(),
        ),
      _row(
        tr('settings_screen.fullBackup'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(onPressed: app.saveBackup, child: Text(tr('settings_screen.save'))),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: app.busy ? null : () => restoreBackupDialog(context, app),
              child: Text(tr('settings_screen.restore')),
            ),
          ],
        ),
        hint: tr('settings_screen.oneZipWithScriptsIncluding'),
      ),
      _row(
        tr('settings_screen.backUpDaily'),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _bool(app.settings.autoBackup, (v) => app.settings.autoBackup = v),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: () => app.openFolder(app.paths.autoBackups),
              child: Text(tr('settings_screen.backups', {'arg0': app.autoBackupFiles().length})),
            ),
          ],
        ),
        hint: tr('settings_screen.saveADailyZipSeconds'),
      ),
      _row(
        tr('settings_screen.dailyBackupsToKeep'),
        _int(app.settings.autoBackupKeep, (v) => app.settings.autoBackupKeep = v, min: 1, max: 60),
      ),
      _row(
        tr('settings_screen.versionsPerScript'),
        _int(app.settings.versionsKeep, (v) => app.settings.versionsKeep = v, min: 0, max: 200),
        hint: tr('settings_screen.eachSaveKeepsACopy'),
      ),
      _row(
        tr('settings_screen.factoryReset'),
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: app.busy ? null : () => resetEverythingDialog(context, app),
          child: Text(tr('settings_screen.resetEverything')),
        ),
        hint: tr('settings_screen.removeScriptsPicturesNotesAnd'),
      ),
      _row(
        tr('settings_screen.resetConfirmationWord'),
        SizedBox(
          width: 160,
          child: TextFormField(
            initialValue: app.settings.resetWord,
            maxLength: 30,
            decoration: const InputDecoration(isDense: true, counterText: ''),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: (t) {
              if (t.trim().isEmpty) return;
              app.settings.resetWord = t.trim();
              writeLater();
            },
          ),
        ),
        hint: tr('settings_screen.typeThisWordInThe'),
      ),
    ]);
  }

  /// Start with Windows: the switch shows the real entry in the system's
  /// logon list, not a saved setting.
  Widget _startupCard(BuildContext context) {
    final info = app.startupInfo();
    final String hint;
    if (info.disabled) {
      hint = tr('settings_screen.disabledInTaskManagerStartup');
    } else if (info.on && !info.ours) {
      hint = tr('settings_screen.anotherCopyNowStartsWith', {'arg0': info.otherPath});
    } else {
      hint = tr('settings_screen.keepSchedulesAndTriggersWorking');
    }
    return _card(context, tr('startup.startWithWindows'), 'startup', [
      _row(
        tr('settings_screen.startSmartclickerAtSignIn'),
        Switch(value: info.active, onChanged: app.setStartWithWindows),
        hint: hint,
      ),
      _row(
        tr('settings_screen.startInSystemTray'),
        _bool(app.settings.autostartTray, (v) => app.settings.autostartTray = v),
        hint: tr('settings_screen.whenLaunchedWithWindowsShow'),
      ),
      _row(
        tr('settings_screen.delayAutomationAfterSignIn'),
        _int(app.settings.autostartDelaySec, (v) => app.settings.autostartDelaySec = v, max: 3600),
        hint: tr('settings_screen.setToForImmediateStartup'),
      ),
    ]);
  }

  /// Settings → Language: not in any reset group (a reset keeps the
  /// language the user reads).
  Widget _languageCard(BuildContext context) => _card(context, tr('language.card'), 'language', [
    _row(tr('language.row'), LanguagePicker(app: app), hint: languageHint(app)),
    _row(
      tr('language.file'),
      Flexible(child: TranslationButtons(app: app)),
      hint: tr('language.file.hint'),
    ),
  ]);

  Widget _bool(bool value, void Function(bool) set) => Switch(
    value: value,
    onChanged: (v) {
      set(v);
      app.saveSettings();
    },
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.settings;
        return Column(
          children: [
            pageHeader(
              tr('command_palette.settings'),
              actions: [
                Tooltip(
                  message: tr('settings_screen.pasteAJsonSettingsPatch'),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.smart_toy_outlined),
                    label: Text(tr('settings_screen.fromAi')),
                    onPressed: () => showAiSettingsDialog(context, app),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.folder_open),
                  label: Text(tr('data_folder.dataFolder')),
                  onPressed: () => app.openFolder(app.paths.base),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                // After a reset the fields are created anew with new values.
                key: ValueKey(app.settingsEpoch),
                padding: const EdgeInsets.fromLTRB(20, 0, 28, 24),
                children: [
                  AccessCard(app: app),
                  _languageCard(context),
                  _card(context, tr('settings_screen.general'), 'general', [
                    _row(
                      tr('quick_settings.coordinateFormat'),
                      coordFormatControl(app),
                      hint: tr('settings_screen.coordinateFormatUsedWhenRecording'),
                    ),
                    _row(
                      tr('settings_screen.showClickLocation'),
                      _bool(s.showClicks, (v) => s.showClicks = v),
                      hint: tr('settings_screen.aMarkerAppearsForSeconds'),
                    ),
                    _row(
                      tr('settings_screen.clickMarkerStyle'),
                      ClickMarkControl(app),
                      hint: tr('settings_screen.aDotShowsTheExact'),
                    ),
                  ]),
                  _card(context, tr('settings_screen.editor'), 'editor', [
                    _row(
                      tr('settings_screen.suggestCommandsAsIType'),
                      _bool(s.hintTyping, (v) => s.hintTyping = v),
                      hint: tr('settings_screen.afterTwoLettersUseTab'),
                    ),
                    _row(
                      tr('settings_screen.showHintsOnHover'),
                      _bool(s.hintHover, (v) => s.hintHover = v),
                      hint: tr('settings_screen.hoverOverACommandOr'),
                    ),
                    _row(
                      tr('settings_screen.wrapLongLines'),
                      _bool(s.codeWrap, (v) => s.codeWrap = v),
                      hint: tr('settings_screen.wrappedLinesHaveAMarker', {'arg0': wrapMark}),
                    ),
                  ]),
                  _card(context, tr('command_palette.alwaysOnTopMiniPanel'), 'mini', [
                    _row(
                      tr('settings_screen.switchToMiniPanel'),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.picture_in_picture_alt, size: 18),
                        label: Text(tr('access_card.collapse')),
                        onPressed: () => app.setCompact(true),
                      ),
                      hint: tr('settings_screen.aFloatingPanelWithCursor'),
                    ),
                    _row(
                      tr('settings_screen.toggleMiniPanelShortcut'),
                      _key(context, s.miniKey, (v) => s.miniKey = v, optional: true),
                      hint: tr('settings_screen.optionalWorksInAnyProgram'),
                    ),
                    _row(
                      tr('settings_screen.useMiniPanelDuringRuns'),
                      _bool(s.miniOnRun, (v) => s.miniOnRun = v),
                      hint: tr('settings_screen.keepTheTargetVisibleWhile'),
                    ),
                  ]),
                  _card(context, tr('settings_screen.systemTray'), 'tray', [
                    _row(
                      tr('settings_screen.minimizeToTray'),
                      _bool(s.trayOnMinimize, (v) => s.trayOnMinimize = v),
                      hint: tr('settings_screen.minimizingHidesTheTaskbarButton'),
                    ),
                    _row(
                      tr('settings_screen.closeToTray'),
                      _bool(s.trayOnClose, (v) => s.trayOnClose = v),
                      hint: tr('settings_screen.theCloseButtonHidesThe'),
                    ),
                  ]),
                  _startupCard(context),
                  _dataCard(context),
                  _card(context, tr('settings_screen.globalShortcuts'), 'hotkeys', [
                    _row(
                      tr('settings_screen.emergencyStop'),
                      _key(context, s.stopKey, (v) => s.stopKey = v),
                      hint: tr('settings_screen.stopImmediatelyAndReleaseHeld'),
                    ),
                    _row(
                      tr('settings_screen.alternateStopKey'),
                      _key(context, s.stopKey2, (v) => s.stopKey2 = v, optional: true),
                      hint: tr('settings_screen.defaultsToEscOnlyStops'),
                    ),
                    _row(
                      tr('settings_screen.moveMouseToACorner'),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton(onPressed: app.startCornerTest, child: Text(tr('settings_screen.test'))),
                          _bool(s.cornerStop, (v) => s.cornerStop = v),
                        ],
                      ),
                      hint: tr('settings_screen.ifAGameCapturesThe'),
                    ),
                    _row(tr('command_palette.pauseResume'), _key(context, s.pauseKey, (v) => s.pauseKey = v)),
                    _row(
                      tr('settings_screen.startOrStopRecording'),
                      _key(context, s.recordKey, (v) => s.recordKey = v),
                    ),
                    _row(
                      tr('settings_screen.insertPointUnderCursor'),
                      _key(context, s.pickKey, (v) => s.pickKey = v),
                    ),
                    _row(
                      tr('settings_screen.toggleMarkerAtCursor'),
                      _key(context, s.markKey, (v) => s.markKey = v, optional: true),
                      hint: tr('settings_screen.placeAVisualMarkerAbove'),
                    ),
                    _row(
                      tr('settings_screen.ghostModeDuringRecordingAnd'),
                      _key(context, s.ghostKey, (v) => s.ghostKey = v, optional: true),
                      hint: tr('settings_screen.recordOrPreviewClicksAnd'),
                    ),
                    _row(
                      tr('command_palette.runCurrentScript'),
                      _key(context, s.runKey, (v) => s.runKey = v, optional: true),
                      hint: tr('settings_screen.optionalRunFromAnyWindow'),
                    ),
                    _row(
                      tr('settings_screen.blockTheseShortcutsInOther'),
                      _bool(s.holdBackHotkeys, (v) => s.holdBackHotkeys = v),
                      hint: tr('settings_screen.forExampleFStopsThe'),
                    ),
                  ]),
                  _card(
                    context,
                    tr('settings_screen.inAppShortcutsFixed'),
                    'windowKeys',
                    windowShortcutRows(),
                  ),
                  _card(context, tr('script_toolbar.run'), 'run', [
                    _row(
                      tr('settings_screen.countdownBeforeRunS'),
                      _int(s.runDelaySec, (v) => s.runDelaySec = v, max: 600),
                      hint: tr('settings_screen.timeToSwitchToThe'),
                    ),
                    _row(
                      tr('settings_screen.stopAfterMin'),
                      _int(s.maxRuntimeMin, (v) => s.maxRuntimeMin = v),
                      hint: tr('settings_screen.forUnlimited'),
                    ),
                    _row(
                      tr('settings_screen.stopAfterNLoopIterations'),
                      _int(s.maxLoops, (v) => s.maxLoops = v, max: 2000000000),
                      hint: tr('settings_screen.forUnlimitedHelpsPreventRunaway'),
                    ),
                    _row(
                      tr('settings_screen.checkScriptBeforeRunning'),
                      _bool(s.checkBeforeRun, (v) => s.checkBeforeRun = v),
                      hint: tr('settings_screen.findTyposUnknownNamesMissing'),
                    ),
                    _row(
                      tr('settings_screen.consecutiveRetriesAfterErrors'),
                      _int(s.restartOnError, (v) => s.restartOnError = v, max: 1000),
                      hint: tr('settings_screen.disablesRetriesRestartFailedScripts'),
                    ),
                    _row(
                      tr('settings_screen.delayBeforeRetryS'),
                      _int(s.restartDelaySec, (v) => s.restartDelaySec = v, min: 1, max: 3600),
                    ),
                    _row(
                      tr('settings_screen.watchdogTimeoutMin'),
                      _int(s.watchdogMin, (v) => s.watchdogMin = v, max: 1440),
                      hint: tr('settings_screen.disablesTheWatchdogStopThe'),
                    ),
                    _row(
                      tr('settings_screen.delayAfterEveryActionMs'),
                      _int(s.actionDelayMs, (v) => s.actionDelayMs = v, max: 60000),
                      hint: tr('settings_screen.forNoDelayAppliesAfter'),
                    ),
                    _row(
                      tr('settings_screen.slowRunDelayPerLine'),
                      _int(s.slowRunMs, (v) => s.slowRunMs = v, min: 50, max: 10000),
                      hint: tr('settings_screen.selectRunSlowlyFromThe'),
                    ),
                    _row(
                      tr('settings_screen.allowScriptsToShutDown'),
                      _bool(s.allowPower, (v) => s.allowPower = v),
                      hint: tr('settings_screen.requiredForSystemPowerShutdown'),
                    ),
                    _row(
                      tr('settings_screen.systemSafeguards'),
                      _bool(s.selfProtect, (v) => s.selfProtect = v),
                      hint: tr('settings_screen.blockShutdownsAndRestartsDuring'),
                    ),
                    _row(
                      tr('settings_screen.allowExternalScriptRuns'),
                      _bool(s.allowExternalRun, (v) => s.allowExternalRun = v),
                      hint: tr('settings_screen.otherProgramsCanUseSmart'),
                    ),
                    _row(
                      tr('settings_screen.writeScriptStatusToA'),
                      _bool(s.stateFile, (v) => s.stateFile = v),
                      hint: tr('settings_screen.updateFilesStateJsonEvery'),
                    ),
                  ]),
                  _card(context, tr('command_palette.recordActions'), 'record', [
                    _row(
                      tr('settings_screen.recordingCountdownS'),
                      _int(s.recordDelaySec, (v) => s.recordDelaySec = v, max: 600),
                    ),
                    _row(
                      tr('settings_screen.mouseRecordingMode'),
                      DropdownButton<String>(
                        value: recordModeLabels.containsKey(s.recMode) ? s.recMode : 'clicks',
                        items: [
                          for (final e in recordModeLabels.entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          s.recMode = v;
                          app.saveSettings();
                        },
                      ),
                      hint: tr('settings_screen.recordClicksOnlyIncludeCursor'),
                    ),
                    _row(
                      tr('settings_screen.minimumCursorStopMs'),
                      _int(s.recDwellMs, (v) => s.recDwellMs = v, min: 100, max: 60000),
                      hint: tr('settings_screen.forClicksPlusCursorStops'),
                    ),
                    _row(
                      tr('settings_screen.linkRecordingsToWindows'),
                      _bool(s.recWindow, (v) => s.recWindow = v),
                      hint: tr('settings_screen.useWindowRelativeCoordinatesAnd'),
                    ),
                    _row(
                      tr('settings_screen.restrictClicksToTheTarget'),
                      _bool(s.recRequireWindow, (v) => s.recRequireWindow = v),
                      hint: tr('settings_screen.bringTheRequiredWindowTo'),
                    ),
                    _row(
                      tr('settings_screen.recordTextAsType'),
                      _bool(s.recText, (v) => s.recText = v),
                      hint: tr('settings_screen.captureLettersUsingTheActive'),
                    ),
                    _row(
                      tr('settings_screen.recordSystemShortcuts'),
                      _bool(s.recSystemKeys, (v) => s.recSystemKeys = v),
                      hint: tr('settings_screen.includeWinShiftSWin'),
                    ),
                    _row(
                      tr('quick_settings.smartDelays'),
                      _bool(s.recSmart, (v) => s.recSmart = v),
                      hint: tr('settings_screen.roundDelaysMsMsAnd'),
                    ),
                  ]),
                  _card(context, tr('settings_screen.naturalInputDefaults'), 'human', [
                    _row(
                      tr('quick_settings.smoothMouseMovement'),
                      _bool(s.human, (v) => s.human = v),
                      hint: tr('settings_screen.useCurvedMovementVariableTiming'),
                    ),
                    _row(
                      tr('settings_screen.clickOffsetPx'),
                      _int(s.clickOffset, (v) => s.clickOffset = v, max: 500),
                      hint: tr('settings_screen.clicksClusterNearTheCenter'),
                    ),
                    _row(
                      tr('settings_screen.waitJitter'),
                      _int(s.timeJitterPct, (v) => s.timeJitterPct = v, max: 90),
                    ),
                    _row(
                      tr('settings_screen.delayBetweenTypedCharactersMs'),
                      _int(s.typeDelayMs, (v) => s.typeDelayMs = v, max: 1000),
                      hint: tr('settings_screen.someProgramsDropCharactersWhen'),
                    ),
                  ]),
                  _card(context, tr('settings_screen.logsAndNotifications'), 'logs', [
                    _row(tr('settings_screen.saveALogForEach'), _bool(s.saveLogs, (v) => s.saveLogs = v)),
                    _row(
                      tr('settings_screen.saveErrorReportsWithScript'),
                      _bool(s.saveReports, (v) => s.saveReports = v),
                    ),
                    _row(
                      tr('settings_screen.historyEntriesToKeep'),
                      _int(s.historySize, (v) => s.historySize = v, min: 1, max: 10000),
                    ),
                    _row(
                      tr('settings_screen.storeScriptSourceInHistory'),
                      _bool(s.historyKeepSource, (v) => s.historyKeepSource = v),
                      hint: tr('settings_screen.historyRunsShowsTheExact'),
                    ),
                    _row(
                      tr('settings_screen.notificationDurationS'),
                      _int(s.toastSec, (v) => s.toastSec = v, min: 1, max: 60),
                    ),
                  ]),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.settings_backup_restore),
                      label: Text(tr('settings_screen.resetAllSettings')),
                      onPressed: app.settings.isDefault(settingsGroups.values.expand((k) => k))
                          ? null
                          : () => _reset(
                              context,
                              tr('settings_screen.resetAllSettings'),
                              settingsGroups.values.expand((k) => k),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
