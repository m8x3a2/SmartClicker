// Running scripts: start, pause, stop, events of the engine, checks before
// the run and restarting after an error.
part of 'app_controller.dart';

extension AppControllerRun on AppController {
  /// Starts the open script. With [step] it pauses before every line,
  /// with [slow] it waits [Settings.slowRunMs] before every line.
  Future<void> run({bool step = false, bool slow = false, String via = 'manual'}) async {
    if (busy || current == null) return;
    final name = current!, source = editor.text;
    _stepStart = step;
    _slowStart = slow;
    _forceDry = false;
    _runVia = via;
    logs.clear();
    errorLine.value = 0;
    currentLine.value = 0;
    _restarts = 0;
    if (settings.checkBeforeRun && !_checkGate(source)) return;
    final answers = await _answersFor(name, source, interactive: true);
    if (answers == null) {
      _log('system', tr('files.startCanceled'));
      _changed();
      return;
    }
    if (busy) return; // something else started while the window was open
    final delay = settings.runDelaySec;
    if (delay > 0) {
      state = RunState.countdown;
      for (countdown = delay; countdown > 0; countdown--) {
        _changed();
        await Future<void>.delayed(const Duration(seconds: 1));
        if (state != RunState.countdown) return; // cancelled
      }
    }
    await _start(name, source, answers);
  }

  /// Starts any script right away (used by the schedule). The version with
  /// unsaved edits is used if there is one.
  /// [dry] — this run only in the test mode (actions go to the log).
  /// [via] — how it was started (for the history, see [runViaLabels]).
  Future<bool> runByName(String name, {String reason = '', bool dry = false, String via = 'manual'}) async {
    if (busy || !store.exists(name)) return false;
    _forceDry = dry;
    _runVia = via;
    _stepStart = false;
    _slowStart = false;
    logs.clear();
    errorLine.value = 0;
    currentLine.value = 0;
    _restarts = 0;
    if (reason.isNotEmpty) _log('system', reason);
    final source = name == current ? editor.text : (buffers[name] ?? store.read(name));
    // No window here: the user is busy elsewhere (a hotkey, the schedule…).
    final answers = await _answersFor(name, source, interactive: false);
    await _start(name, source, answers ?? const {});
    return true;
  }

  Future<void> _start(String name, String source, Map<String, Object?> answers) async {
    _runScript = name;
    _armGuards(name);
    shown.value = const {};
    _runSource = source;
    _runDry = settings.dryRun || _forceDry;
    _runAnswers = answers;
    _runStarted = DateTime.now();
    trayError = false;
    _mapActs.clear();
    _mapShot = null;
    vars.value = const [];
    changedVars.clear();
    state = RunState.running;
    if (settings.miniOnRun && !compact) setCompact(true, auto: true);
    _changed();
    _log(
      'system',
      tr('run.startedAtStopPause', {
        'arg0': name,
        'arg1': _clockText(_runStarted!),
        'arg2': settings.dryRun || _forceDry ? tr('run.dryRunNoClicks') : '',
        'arg3': settings.stopKeysLabel,
        'arg4': settings.pauseKey.toUpperCase(),
      }),
    );
    if (answers.isNotEmpty) _log('system', tr('run.answers', {'arg0': describeAnswers(answers)}));
    if (_slowStart) {
      _log('system', tr('run.slowRunBeforeEachLine', {'arg0': formatPause(settings.slowRunMs)}));
    }
    if (settings.actionDelayMs > 0) {
      _log('system', tr('run.delayAfterActions', {'arg0': formatPause(settings.actionDelayMs)}));
    }
    try {
      await _runner.start(_engineConfig(name, source, answers));
    } catch (e) {
      _log('error', tr('run.engineFailedToStart', {'arg0': e}));
      state = RunState.idle;
      _changed();
    }
  }

  /// What the engine needs for a run of [name] with [source].
  Map<String, Object?> _engineConfig(String name, String source, Map<String, Object?> answers) => {
    'main': name,
    'source': source,
    'step': _stepStart,
    'slowMs': _slowStart ? settings.slowRunMs : 0,
    'answers': answers,
    'breaks': name == current ? breaks.value.toList() : const <int>[],
    'pin': settings.pinnedVars[name] ?? const <String>[],
    'watch': settings.bottomTab == 'vars' || settings.stateFile,
    'showClicks': settings.showClicks,
    'allowPower': settings.allowPower,
    'selfProtect': settings.selfProtect,
    'safetyFile': paths.safetyFile,
    'dataDir': paths.base,
    // Unsaved edits take part in the run: what you see is what runs.
    'scripts': {...store.all(), ...buffers, ?current: editor.text},
    'dryRun': settings.dryRun || _forceDry,
    'human': settings.human,
    'clickOffset': settings.clickOffset,
    'typeDelay': settings.typeDelayMs,
    'actionDelay': settings.actionDelayMs,
    'timeJitter': settings.timeJitterPct / 100,
    'maxRuntimeMs': settings.maxRuntimeMin * 60000,
    'watchdogMs': settings.watchdogMin * 60000,
    'maxLoops': settings.maxLoops,
    'dataFile': paths.dataFile,
    'filesDir': paths.files,
    'clipDir': paths.clipboard,
    'ocrEngine': settings.ocrEngine,
    'ocrDir': paths.ocr,
  };

  /// Full path of a picture named in a script (the way the engine finds
  /// it: in the files folder, ".png" added).
  String imagePath(String name) {
    final file = name.toLowerCase().endsWith('.png') ? name : '$name.png';
    final isAbs = file.startsWith('/') || file.startsWith('\\') || RegExp(r'^[A-Za-z]:').hasMatch(file);
    return isAbs ? file : '${paths.files}${Platform.pathSeparator}$file';
  }

  bool _imageExists(String name) => File(imagePath(name)).existsSync();

  /// Names of the saved pictures (files/*.png without the extension).
  List<String> pictureNames() {
    try {
      return Directory(paths.files)
          .listSync()
          .whereType<File>()
          .map((f) => f.path.split(Platform.pathSeparator).last)
          .where((n) => n.toLowerCase().endsWith('.png'))
          .map((n) => n.substring(0, n.length - 4))
          .toList()
        ..sort();
    } catch (_) {
      return const [];
    }
  }

  /// Mistakes in [source] that are visible without running it.
  /// run_script("Имя") finds "Папка/Имя" too — the same search as the engine.
  List<Issue> checkSource(String source) {
    final all = _allScriptTexts();
    return checkScript(
      source,
      CheckContext(
        builtins: AppController.builtinNames,
        scriptSource: (n) => all[resolveScriptName(n, all.keys)],
        imageExists: _imageExists,
        scriptNames: all.keys.toList(),
      ),
    );
  }

  /// Checks before a run. Errors stop the run once; pressing Run again
  /// with the same text starts it anyway.
  bool _checkGate(String source) {
    if (_forceText == source) {
      _forceText = null;
      return true;
    }
    final issues = checkSource(source);
    _logIssues(issues);
    final errors = issues.where((i) => i.error).toList();
    if (errors.isEmpty) return true;
    _forceText = source;
    errorLine.value = errors.first.line;
    _log('system', tr('run.fixErrorsOrPressRun'));
    notify(
      tr('run.scriptDidNotStart'),
      tr('run.pressRunAgainToContinue', {
        'arg0': errors.length == 1 ? tr('run.errorFound') : tr('run.errors', {'arg0': errors.length}),
        'arg1': errors.first,
      }),
      level: 'warn',
    );
    _changed();
    return false;
  }

  void _logIssues(List<Issue> issues) {
    for (final i in issues) {
      _log(
        i.error ? 'error' : 'warn',
        '${i.error ? tr('run.error') : tr('run.warning')}: ${i.message}',
        i.line,
      );
    }
  }

  /// "Check the script" command of the menu.
  void checkNow() {
    if (current == null || busy) return;
    logs.clear();
    errorLine.value = 0;
    final issues = checkSource(editor.text);
    _logIssues(issues);
    final errors = issues.where((i) => i.error).length;
    if (issues.isEmpty) {
      _log('system', tr('run.noErrorsFound'));
      notify(tr('run.check'), tr('run.noErrorsFound239'), level: 'ok');
    } else {
      final first = issues.firstWhere((i) => i.error, orElse: () => issues.first);
      if (errors > 0) errorLine.value = first.line;
      _log('system', tr('run.checkErrorsWarnings', {'arg0': errors, 'arg1': issues.length - errors}));
      notify(
        tr('run.check'),
        tr('run.errorsWarningsSeeLog', {'arg0': errors, 'arg1': issues.length - errors}),
        level: errors > 0 ? 'error' : 'warn',
      );
    }
    _changed();
  }

  /// Starts the failed script again after a pause, if the settings allow.
  void _maybeRestart(String name, String source) {
    final max = settings.restartOnError;
    if (max <= 0) return;
    if (!automationOn) {
      _log(
        'warn',
        safeMode ? tr('run.safeModePreventsAutomaticRestarts') : tr('run.automationIsOffSkippingRestart'),
      );
      return;
    }
    if (_restarts >= max) {
      _log('warn', tr('run.restartLimitReached', {'arg0': max}));
      notify(
        tr('run.noMoreRetries'),
        tr('run.failedTimesInARow', {'arg0': name, 'arg1': max}),
        level: 'warn',
      );
      _restarts = 0;
      return;
    }
    _restarts++;
    final delay = settings.restartDelaySec.clamp(1, 3600);
    _log('system', tr('run.restartingInSAttemptOf', {'arg0': delay, 'arg1': _restarts, 'arg2': max}));
    // Countdown: the stop key and the Stop button cancel it.
    Future(() async {
      state = RunState.countdown;
      for (countdown = delay; countdown > 0; countdown--) {
        _changed();
        await Future<void>.delayed(const Duration(seconds: 1));
        if (state != RunState.countdown) {
          _restarts = 0;
          return;
        }
      }
      state = RunState.idle;
      if (_guardWillRestart(name)) {
        // the program crashed during the countdown: the guard starts the script itself
        _log('system', tr('run.restartCanceledTargetProgramClosed'));
        _changed();
        return;
      }
      errorLine.value = 0;
      _stepStart = false;
      _slowStart = false;
      _runVia = 'restart';
      await _start(name, source, _runAnswers);
    });
  }

  /// "14.11 03:05:12" for the log.
  static String _clockText(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)} ${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }

  /// "1 ч 05 мин", "3 мин 20 с", "4.2 с".
  static String _duration(int ms) => formatDuration(ms);

  /// The script that is running now (null when nothing runs).
  String? get runningScript => isRunning ? _runScript : null;

  /// The program closes while a script works: the run ends at once and goes
  /// to the history and the log as "прерван: программа закрыта".
  void interruptForExit() {
    if (state == RunState.countdown) state = RunState.idle;
    if (!isRunning) return;
    _closing = true;
    _runner.kill();
  }

  /// Opens [script] (the one that ran, or a connected one) on the error
  /// [line] and marks it (a click on an error in the log or the history).
  void showErrorAt(String script, int line) {
    if (!store.exists(script)) {
      notify(tr('run.scriptMissing'), tr('run.wasDeletedOrRenamed', {'arg0': script}), level: 'warn');
      return;
    }
    open(script);
    openPage('scripts');
    if (line > 0) {
      errorLine.value = line;
      revealLine.value = line;
    }
  }

  void _onDone(Map<String, Object?> e) {
    backend.releaseAll();
    backend.hideMarker();
    if (runGhost || runGhostOnce) {
      runGhost = false;
      runGhostOnce = false;
      backend.hideFrame();
    }
    final name = _runScript ?? '?';
    final engineStatus = '${e['status']}';
    final status = _closing
        ? 'closed'
        : (engineStatus == 'stopped' || engineStatus == 'killed') && _stoppedByGuard(name)
        ? 'guard'
        : engineStatus;
    final ms = (e['ms'] as num?)?.toInt() ?? 0;
    final err = e['error'] as String?;
    final line = (e['line'] as num?)?.toInt() ?? 0;
    final inOther = e['script'] as String?;
    final secs = (ms / 1000).toStringAsFixed(1);
    currentLine.value = 0;
    final began = _runStarted ?? DateTime.now();
    final ended = began.add(Duration(milliseconds: ms));

    if (status == 'error') trayError = true;
    _guardRunEnded(name, status);
    _finishMap(name, (e['acts'] as num?)?.toInt() ?? _mapActs.length);
    if (e['profile'] case final Map p) lastProfile = RunProfile.of(name, _runSource, ms, p);
    String? errText;
    switch (status) {
      case 'ok':
        _log('system', tr('run.finishedAtAfter', {'arg0': _clockText(ended), 'arg1': _duration(ms)}));
        notify(tr('run.scriptFinished'), tr('run.completedInS', {'arg0': name, 'arg1': secs}), level: 'ok');
      case 'stopped':
        _log('system', tr('run.stoppedAtAfter', {'arg0': _clockText(ended), 'arg1': _duration(ms)}));
      case 'guard':
        _log(
          'warn',
          tr('run.watchdogStoppedTheScriptAt', {'arg0': _clockText(ended), 'arg1': _duration(ms)}),
        );
      case 'closed':
        _log('warn', tr('run.interruptedOnExitAtAfter', {'arg0': _clockText(ended), 'arg1': _duration(ms)}));
      case 'killed':
        _log('warn', tr('run.unresponsiveScriptStoppedForcibly'));
        notify(
          tr('run.forcedStop'),
          tr('run.didNotRespondAndWas', {'arg0': name, 'arg1': secs}),
          level: 'warn',
        );
      case 'limit':
        errText = err;
        _log('warn', '⏹ $err');
        notify(
          tr('run.safetyLimitReached'),
          tr('run.ranForS', {'arg0': name, 'arg1': err, 'arg2': secs}),
          level: 'warn',
        );
      default:
        errText = inOther != null
            ? tr('run.line', {'arg0': inOther, 'arg1': line, 'arg2': err})
            : (line > 0 ? tr('run.line263', {'arg0': line, 'arg1': err}) : '$err');
        _log('error', '✖ $errText', line, inOther ?? name);
        if (inOther == null && name == current) errorLine.value = line;
        notify(
          tr('run.scriptError'),
          '"$name" — $errText'
          '${settings.saveReports ? tr('run.reportInHistoryRuns') : ''}',
          level: 'error',
        );
    }

    String? logFile;
    if (settings.saveLogs) logFile = _saveLogFile(name);
    String? report;
    if (settings.saveReports && (status == 'error' || status == 'killed')) {
      // The screen is taken right away: it shows what the script saw.
      report = _saveReport(name, statusLabels[status] ?? status, errText, other: inOther, shot: true);
    }
    final rec = RunRecord(
      name,
      _runStarted ?? DateTime.now(),
      ms,
      status,
      errText,
      logFile,
      report: report,
      via: _runVia,
      dry: _runDry,
      source: settings.historyKeepSource ? _runSource : null,
    );
    lastRun = rec;
    _writeState(status: status == 'ok' ? 'done' : status, error: errText);
    history.insert(0, rec);
    while (history.length > settings.historySize.clamp(1, 10000)) {
      history.removeLast();
    }
    writeJson(paths.historyFile, history.map((r) => r.toJson()).toList());
    state = RunState.idle;
    final restart = status == 'error' || status == 'killed';
    if (status == 'ok' || status == 'stopped') _restarts = 0;
    final willRestart = restart && (_restarts < settings.restartOnError || _guardWillRestart(name));
    if (_autoCompact && !willRestart) {
      setCompact(false, activate: false);
    } else {
      _changed();
    }
    if (restart) {
      if (_guardWillRestart(name)) {
        _log('system', tr('run.noRestartBecauseTheProgram'));
      } else {
        _maybeRestart(name, _runSource);
      }
    }
  }

  String? _saveLogFile(String name) {
    try {
      final stamp = fileStamp(_runStarted ?? DateTime.now());
      final path =
          '${paths.logs}${Platform.pathSeparator}${stamp}_${ScriptStore.sanitize(name).replaceAll('/', '_')}.log';
      File(path).writeAsStringSync(logText());
      // Keep only the newest 100 run logs; the journal of program errors
      // is not one of them.
      final files =
          Directory(paths.logs)
              .listSync()
              .whereType<File>()
              .where((f) => f.path != paths.appErrorsFile)
              .toList()
            ..sort((a, b) => b.path.compareTo(a.path));
      for (final f in files.skip(100)) {
        f.deleteSync();
      }
      return path;
    } catch (_) {
      return null;
    }
  }

  /// An action of a test run: the screen is taken at the first one (what
  /// the script saw when it started acting).
  void _onMapAction(Map<String, Object?> e) {
    if (_mapActs.isEmpty) {
      try {
        final s = backend.screenSize();
        _mapShot = (w: s.w, h: s.h, bgra: opaque(backend.capture(0, 0, s.w, s.h)));
      } catch (_) {
        _mapShot = null;
      }
    }
    _mapActs.add(MapAction.of(_mapActs.length + 1, e));
  }

  void _finishMap(String name, int total) {
    final shot = _mapShot;
    if (_mapActs.isEmpty || shot == null) return;
    clickMap = ClickMap(
      name,
      _runStarted ?? DateTime.now(),
      shot.w,
      shot.h,
      shot.bgra,
      List.of(_mapActs),
      total,
    );
    _mapActs.clear();
    _mapShot = null;
    final points = clickMap!.points.length;
    _log(
      'system',
      tr('run.clickMapActionsOpenFrom', {
        'arg0': total,
        'arg1': points > 0 ? tr('run.withScreenPositions', {'arg0': points}) : '',
      }),
    );
  }
}
