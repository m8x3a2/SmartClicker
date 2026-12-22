// Settings from a neural network: a piece of JSON ({"runDelaySec": 5, …}) is
// checked against the known keys and turned into a list of changes the user
// confirms before anything is saved. Also the list of keys for the help.

import '../../app/l10n/l10n.dart';

import 'dart:convert';

import 'settings.dart';

/// Keys a neural network may change, with their names on the settings page.
/// Not here: the look of the window, keys of single scripts, the reset word.
Map<String, String> get settingLabels => <String, String>{
  // Общее
  'recPercent': tr('settings_patch.coordinatesInPercentagesTrueOr'),
  'showClicks': tr('settings_screen.showClickLocation'),
  'clickMarkShape': tr('settings_patch.markerShapeDotRingOr'),
  'clickMarkColor': tr('settings_patch.markerColorAsAXrrggbb'),
  'clickMarkSize': tr('settings_patch.markerSizeInPixels'),
  'pickFromWindow': tr('settings_patch.pickCoordinatesRelativeToThe'),
  'pickFreeze': tr('settings_patch.freezeScreenDuringSelection'),
  'markColor': tr('settings_patch.pointMarkerColorXrrggbb'),
  'markSize': tr('settings_patch.pointMarkerSizeInPixels'),
  // Редактор
  'hintTyping': tr('settings_screen.suggestCommandsAsIType'),
  'hintHover': tr('settings_screen.showHintsOnHover'),
  'codeWrap': tr('settings_patch.wrapLongLinesInThe'),
  // Мини-панель и трей
  'miniKey': tr('settings_patch.toggleMiniPanelShortcut'),
  'miniOnRun': tr('settings_patch.useMiniPanelDuringScript'),
  'trayOnMinimize': tr('settings_screen.minimizeToTray'),
  'trayOnClose': tr('settings_screen.closeToTray'),
  'autostartTray': tr('settings_patch.startInTrayAtWindows'),
  'autostartDelaySec': tr('settings_screen.delayAutomationAfterSignIn'),
  // Буфер
  'clipHistory': tr('settings_patch.clipboardHistory'),
  'clipMaxItems': tr('settings_patch.maximumClipboardEntries'),
  'clipMaxMb': tr('settings_patch.clipboardHistoryLimitInMb'),
  'clipKey': tr('settings_patch.clipboardHistoryShortcut'),
  'clipOneByOne': tr('settings_patch.pasteInSequence'),
  // Папка с данными
  'autoBackup': tr('settings_patch.dailyBackup'),
  'autoBackupKeep': tr('settings_screen.dailyBackupsToKeep'),
  'versionsKeep': tr('settings_screen.versionsPerScript'),
  // Горячие клавиши
  'stopKey': tr('settings_patch.emergencyStopShortcut'),
  'stopKey2': tr('settings_screen.alternateStopKey'),
  'cornerStop': tr('settings_screen.moveMouseToACorner'),
  'pauseKey': tr('settings_patch.pauseOrResumeShortcut'),
  'recordKey': tr('settings_patch.toggleRecordingShortcut'),
  'pickKey': tr('settings_patch.insertPointShortcut'),
  'ghostKey': tr('settings_patch.ghostModeShortcut'),
  'markKey': tr('settings_patch.pointMarkerShortcut'),
  'runKey': tr('settings_patch.runCurrentScriptShortcut'),
  'holdBackHotkeys': tr('settings_patch.blockShortcutsInOtherApplications'),
  // Запуск
  'runDelaySec': tr('settings_screen.countdownBeforeRunS'),
  'maxRuntimeMin': tr('settings_patch.timeLimitInMinutesUnlimited'),
  'maxLoops': tr('settings_patch.maximumIterationsUnlimited'),
  'checkBeforeRun': tr('settings_screen.checkScriptBeforeRunning'),
  'restartOnError': tr('settings_screen.consecutiveRetriesAfterErrors'),
  'restartDelaySec': tr('settings_screen.delayBeforeRetryS'),
  'watchdogMin': tr('settings_patch.watchdogInMinutesDisabled'),
  'actionDelayMs': tr('settings_screen.delayAfterEveryActionMs'),
  'slowRunMs': tr('settings_screen.slowRunDelayPerLine'),
  'allowPower': tr('settings_screen.allowScriptsToShutDown'),
  'selfProtect': tr('settings_screen.systemSafeguards'),
  'allowExternalRun': tr('settings_patch.allowExternalRunsRun'),
  'stateFile': tr('settings_patch.writeStatusToFilesState'),
  'dryRun': tr('settings_patch.dryRunForAllScripts'),
  // Запись
  'recordDelaySec': tr('settings_screen.recordingCountdownS'),
  'recMode': tr('settings_patch.mouseRecordingModeClicksHover'),
  'recDwellMs': tr('settings_patch.cursorStopThresholdInMs'),
  'recWindow': tr('settings_screen.linkRecordingsToWindows'),
  'recRequireWindow': tr('settings_patch.restrictRecordedClicksToThe'),
  'recText': tr('settings_patch.recordTypingWithType'),
  'recSystemKeys': tr('settings_screen.recordSystemShortcuts'),
  'recSmart': tr('settings_patch.smartRecordingDelays'),
  // Человекоподобное поведение
  'human': tr('quick_settings.smoothMouseMovement'),
  'clickOffset': tr('settings_screen.clickOffsetPx'),
  'timeJitterPct': tr('settings_screen.waitJitter'),
  'typeDelayMs': tr('settings_patch.typingDelayInMs'),
  // Логи
  'saveLogs': tr('settings_screen.saveALogForEach'),
  'saveReports': tr('settings_patch.saveErrorReports'),
  'historySize': tr('settings_screen.historyEntriesToKeep'),
  'historyKeepSource': tr('settings_screen.storeScriptSourceInHistory'),
  'toastSec': tr('settings_screen.notificationDurationS'),
  // Распознавание
  'ocrEngine': tr('settings_patch.ocrEnginePaddleAccurateOr'),
};

/// Changes that make the computer less protected: shown in red.
const riskySettings = {'allowPower', 'selfProtect', 'allowExternalRun', 'holdBackHotkeys', 'stopKey'};

/// One setting that will change.
class SettingChange {
  final String key, label;
  final Object? before, after;
  const SettingChange(this.key, this.label, this.before, this.after);
  bool get risky => riskySettings.contains(key);
}

/// What a piece of JSON would do to [current]: the new settings, the
/// changes, keys that were skipped (unknown or not allowed, or a value of
/// the wrong kind) with the reason, or an error when it is not JSON.
({Settings? result, List<SettingChange> changes, Map<String, String> skipped, String? error}) settingsPatch(
  Settings current,
  String text,
) {
  var t = text.trim();
  // a neural network often wraps it: ```json … ```
  final fence = RegExp(r'^```[a-zA-Z]*\s*([\s\S]*?)\s*```$').firstMatch(t);
  if (fence != null) t = fence[1]!.trim();
  Object? json;
  try {
    json = jsonDecode(t);
  } catch (_) {
    return (
      result: null,
      changes: const [],
      skipped: const {},
      error: tr('settings_patch.invalidJsonTryRundelaysec'),
    );
  }
  if (json is! Map) {
    return (
      result: null,
      changes: const [],
      skipped: const {},
      error: tr('settings_patch.expectedAnObjectSuchAs'),
    );
  }
  final before = current.toJson();
  final skipped = <String, String>{};
  final patch = <String, Object?>{};
  for (final e in json.entries) {
    final k = '${e.key}';
    if (!settingLabels.containsKey(k)) {
      skipped[k] = before.containsKey(k)
          ? tr('settings_patch.cannotChangeThisOptionHere')
          : tr('settings_patch.unknownSetting');
      continue;
    }
    patch[k] = e.value;
  }
  // the OCR engine of the settings counts only once it was chosen
  final probe = patch.containsKey('ocrEngine') ? {'ocrChosen': true} : const <String, Object?>{};
  final result = Settings.fromJson({...before, ...patch, ...probe});
  final after = result.toJson();
  final changes = <SettingChange>[];
  for (final k in patch.keys) {
    final was = before[k], now = after[k];
    if (jsonEncode(was) == jsonEncode(now)) {
      if (jsonEncode(patch[k]) != jsonEncode(was)) {
        skipped[k] = tr('settings_patch.invalidValue', {'arg0': jsonEncode(patch[k])});
      }
      continue;
    }
    if (jsonEncode(now) != jsonEncode(patch[k])) {
      skipped[k] = tr('settings_patch.invalidValueWouldBecome', {
        'arg0': jsonEncode(patch[k]),
        'arg1': jsonEncode(now),
      });
    }
    changes.add(SettingChange(k, settingLabels[k]!, was, now));
  }
  return (result: result, changes: changes, skipped: skipped, error: null);
}

/// The keys for the help (and so for a neural network): "key — name: now".
String settingsKeysText(Settings s) {
  final j = s.toJson();
  return [
    for (final e in settingLabels.entries)
      tr('settings_patch.currently', {'arg0': e.key, 'arg1': e.value, 'arg2': jsonEncode(j[e.key])}),
  ].join('\n');
}
