// Recording user actions into code.
part of 'app_controller.dart';

extension AppControllerRecord on AppController {
  List<String> get _allHotkeys => [
    settings.stopKey,
    settings.stopKey2,
    settings.pauseKey,
    settings.recordKey,
    settings.pickKey,
    settings.ghostKey,
    settings.markKey,
    settings.runKey,
    settings.miniKey,
    settings.clipKey,
    ...settings.scriptKeys.values,
  ];

  /// True when [combo] is already used by another action or script.
  /// [currentValue] is what the edited setting holds now (not a conflict).
  bool hotkeyTaken(String combo, String currentValue) {
    if (combo.isEmpty) return false;
    var count = _allHotkeys.where((k) => k == combo).length;
    if (currentValue == combo) count--;
    return count > 0;
  }

  /// Assigns (or with an empty [combo] removes) the hotkey of a script.
  void setScriptKey(String name, String combo) {
    if (combo.isEmpty) {
      settings.scriptKeys.remove(name);
    } else {
      settings.scriptKeys[name] = combo;
    }
    saveSettings();
  }

  Recorder _newRecorder() => Recorder(backend, _ownWindowActive, [
    for (final k in AppControllerHotkeys.recordingHotkeys(settings)) AppController.comboVks(k),
  ], overOwnWindow: (x, y) => backend.pidAt(x, y) == pid);

  bool _ownWindowActive() => backend.activeWindow()?.pid == pid;

  Future<void> toggleRecording() async {
    if (state == RunState.recording) {
      stopRecording();
      return;
    }
    if (state == RunState.recCountdown) {
      state = RunState.idle;
      _changed();
      return;
    }
    if (busy || current == null) return;
    state = RunState.recCountdown;
    final taken = AppControllerHotkeys.recordingHotkeys(settings).map((k) => k.toUpperCase());
    notify(
      tr('record.recording'),
      tr('record.controlSmartclickerAndAreExcluded', {
        'arg0': taken.join(', '),
        'arg1': settings.pauseKey.toUpperCase(),
        'arg2': settings.ghostKey.toUpperCase(),
      }),
    );
    for (countdown = settings.recordDelaySec; countdown > 0; countdown--) {
      _changed();
      await Future<void>.delayed(const Duration(seconds: 1));
      if (state != RunState.recCountdown) return;
    }
    _recorder = _newRecorder();
    _recorder.start();
    recordMs.value = 0;
    state = RunState.recording;
    _changed();
  }

  /// The "ghost" mode of a recording: the user's clicks and keys are
  /// recorded, but reach no program (record pressing "Send" without
  /// sending). A red frame around the screen shows it is on.
  void setGhost(bool on) {
    if (on == ghost) return;
    if (on && state != RunState.recording) return;
    if (on && !backend.setGhost(true)) {
      notify(tr('record.ghostModeUnavailable'), tr('record.unableToInterceptMouseAnd'), level: 'warn');
      return;
    }
    if (!on) backend.setGhost(false);
    ghost = on;
    try {
      backend.beep(on ? 'warn' : 'info');
    } catch (_) {}
    final s = backend.screenSize();
    if (on) {
      backend.showFrame(3, 3, s.w - 6, s.h - 6); // drawn outside: along the edges
      notify(
        tr('record.ghostModeOn'),
        tr('record.clicksAndKeysAreRecorded', {'arg0': settings.ghostKey.toUpperCase()}),
        level: 'warn',
      );
    } else {
      backend.hideFrame();
      notify(tr('record.ghostModeOff'), tr('record.clicksAndKeysReachPrograms'), level: 'ok');
    }
    _changed();
  }

  /// The ghost of a run: the same key as for a recording, while a script
  /// works. Its clicks and keys reach no program, the marker shows where
  /// they would go and the log says «призрак: не нажато» — to check a run
  /// up to the important click without pressing it.
  /// The ghost for ONE action: the next click or key of the running script
  /// is only shown, then it is real again (Shift + the ghost key, Shift +
  /// click on 👻) — to skip exactly the important click.
  void setRunGhostOnce() {
    if (!isRunning || runGhost || runGhostOnce) return;
    runGhostOnce = true;
    _runner.ghostOnce();
    try {
      backend.beep('warn');
    } catch (_) {}
    final s = backend.screenSize();
    backend.showFrame(3, 3, s.w - 6, s.h - 6);
    _log('system', tr('record.ghostModeForTheNext'));
    notify(tr('record.ghostModeForOneAction'), tr('record.onlyTheNextClickOr'), level: 'warn');
    _changed();
  }

  /// The engine skipped the one action of [setRunGhostOnce].
  void _ghostOnceDone() {
    if (!runGhostOnce) return;
    runGhostOnce = false;
    if (!runGhost) backend.hideFrame();
    notify(tr('record.ghostModeOff'), tr('record.skippedOneActionInputIs'), level: 'ok');
    _changed();
  }

  void setRunGhost(bool on) {
    if (on == runGhost) return;
    if (on && !isRunning) return;
    runGhostOnce = false;
    runGhost = on;
    _runner.setGhost(on);
    try {
      backend.beep(on ? 'warn' : 'info');
    } catch (_) {}
    if (on) {
      final s = backend.screenSize();
      backend.showFrame(3, 3, s.w - 6, s.h - 6); // drawn outside: along the edges
      _log('system', tr('record.ghostModeOnClicksAnd'));
      notify(
        tr('record.ghostModeOn'),
        tr('record.theScriptContinuesWithoutSending', {'arg0': settings.ghostKey.toUpperCase()}),
        level: 'warn',
      );
    } else {
      backend.hideFrame();
      if (isRunning) _log('system', tr('record.ghostModeOffInputIs'));
      notify(tr('record.ghostModeOff'), tr('record.theScriptSendsClicksAnd'), level: 'ok');
    }
    _changed();
  }

  void stopRecording() {
    if (state != RunState.recording) return;
    setGhost(false);
    final code = _recorder.stop(
      RecordOptions(
        percent: settings.recPercent,
        smart: settings.recSmart,
        text: settings.recText,
        mode: recordModeOf(settings.recMode),
        dwellMs: settings.recDwellMs.clamp(100, 60000),
        window: settings.recWindow,
        requireWindow: settings.recRequireWindow,
        systemKeys: settings.recSystemKeys,
      ),
    );
    state = RunState.idle;
    if (code.trim().isEmpty) {
      notify(tr('record.emptyRecording'), tr('record.noActionsRecorded'), level: 'warn');
    } else {
      final lines = '\n'.allMatches(code).length;
      // Recorded coordinates are screen-relative, so the block must not
      // inherit a window binding set earlier in the script.
      insertAtCursor(
        builtinTr('record.recordingUseScreenScreenCoordinates', {
          'arg0': DateTime.now().toString().substring(0, 19),
          'arg1': code,
        }),
      );
      notify(tr('record.recordingAdded'), tr('record.linesInserted', {'arg0': lines}), level: 'ok');
    }
    _changed();
  }
}
