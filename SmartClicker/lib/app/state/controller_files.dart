// Export and import of scripts as ZIP, "share a script" (with its pictures
// and the scripts it runs), opening folders.
part of 'app_controller.dart';

extension AppControllerFiles on AppController {
  void openFolder(String path) {
    if (Platform.isWindows) {
      Process.start('explorer', [path]);
    }
  }

  /// Every script as it is now: unsaved edits included.
  /// Every script with what is on the screen (unsaved edits too).
  Map<String, String> allScriptTexts() => _allScriptTexts();

  Map<String, String> _allScriptTexts() => {...store.all(), ...buffers, ?current: editor.text};

  /// Writes every script into a ZIP archive chosen by the user.
  void exportScripts() {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = DateTime.now();
    final path = backend.pickFile(
      save: true,
      title: tr('files.exportScripts'),
      defaultName: tr('files.smartclickerScriptsZip', {
        'arg0': d.year,
        'arg1': two(d.month),
        'arg2': two(d.day),
      }),
    );
    if (path == null) return;
    try {
      final all = _allScriptTexts();
      File(path).writeAsBytesSync(
        zipEncode({for (final e in all.entries) '${e.key}${ScriptStore.ext}': utf8.encode(e.value)}),
      );
      notify(
        tr('files.exportComplete'),
        tr('files.scripts', {'arg0': all.length, 'arg1': path}),
        level: 'ok',
      );
    } catch (e) {
      notify(tr('files.exportFailed'), '$e', level: 'error');
    }
  }

  /// What "Share" of [name] would put into the archive.
  SharePlan sharePlan(String name) =>
      planShare(name, _allScriptTexts(), pictureExists: _imageExists, pictureReaders: pictureReaders);

  /// One ZIP with the script, its pictures and the scripts it runs.
  void shareScript(String name) {
    final plan = sharePlan(name);
    final path = backend.pickFile(
      save: true,
      title: tr('files.shareScript'),
      defaultName: '${ScriptStore.baseOf(name)}.zip',
    );
    if (path == null) return;
    try {
      File(path).writeAsBytesSync(
        encodeShare(plan, _allScriptTexts(), (p) {
          try {
            return File(imagePath(p)).readAsBytesSync();
          } catch (_) {
            return null;
          }
        }),
      );
      notify(
        tr('files.archiveReady'),
        tr('files.scriptsPictures', {
          'arg0': plan.scripts.length,
          'arg1': plan.pictures.length,
          'arg2': plan.missing.isEmpty
              ? ''
              : tr('files.missingPicturesExcluded', {'arg0': plan.missing.join(', ')}),
          'arg3': path,
        }),
        level: plan.missing.isEmpty ? 'ok' : 'warn',
      );
    } catch (e) {
      notify(tr('files.cannotSaveArchive'), '$e', level: 'error');
    }
  }

  /// Asks for an archive and reads it: what would be added, what clashes,
  /// which commands can do harm. Null if cancelled or unreadable.
  ImportPlan? readImport() {
    final path = backend.pickFile(save: false, title: tr('files.importZip'));
    if (path == null) return null;
    try {
      final archive = readShare(Uint8List.fromList(File(path).readAsBytesSync()));
      if (archive.scripts.isEmpty) {
        notify(tr('files.noScriptsInArchive'), tr('files.noCksFilesIn', {'arg0': path}), level: 'warn');
        return null;
      }
      return planImport(
        archive,
        existingScript: (n) =>
            store.exists(n) ? (n == current ? editor.text : (buffers[n] ?? store.read(n))) : null,
        existingPicture: (n) {
          final f = File(imagePath(n));
          return f.existsSync() ? f.readAsBytesSync() : null;
        },
      );
    } catch (e) {
      notify(tr('files.cannotReadArchive'), '$e', level: 'error');
      return null;
    }
  }

  /// Adds what [plan] says; renamed items get "(импорт)" and the imported
  /// scripts are fixed to use the new names. Opens the main script.
  void applyImport(ImportPlan plan) {
    try {
      final out = resolveImport(plan);
      final replaced = {
        for (final i in plan.items)
          if (!i.picture && i.action == ImportAction.replace) i.name,
      };
      out.scripts.forEach((name, text) {
        if (replaced.contains(name)) {
          // My version stays in the undo history: open it, Ctrl+Z brings it back.
          final mine = name == current ? editor.text : (buffers.remove(name) ?? store.read(name));
          historyOf(name).record(TextEditingValue(text: mine));
        }
        store.write(name, text);
        if (name == current) {
          _savedText = text;
          _setEditor(text);
          dirty = false;
        }
      });
      out.pictures.forEach((name, bytes) {
        final f = File(imagePath(name));
        f.parent.createSync(recursive: true);
        f.writeAsBytesSync(bytes);
      });
      _refresh();
      final main = plan.archive.main;
      final opened = main == null ? null : (out.scriptNames[main] ?? main);
      if (opened != null && store.exists(opened) && !busy) open(opened);
      final skipped = plan.items.length - out.scripts.length - out.pictures.length;
      final replacedAll = plan.items.where((i) => i.action == ImportAction.replace).length;
      notify(
        out.scripts.isEmpty && out.pictures.isEmpty ? tr('files.nothingAdded') : tr('files.importComplete'),
        tr('files.scriptsPictures123', {
          'arg0': out.scripts.length,
          'arg1': out.pictures.length,
          'arg2': replacedAll > 0 ? tr('files.replacedCtrlZToUndo', {'arg0': replacedAll}) : '',
          'arg3': skipped > 0 ? tr('files.duplicatesSkipped', {'arg0': skipped}) : '',
        }),
        level: 'ok',
      );
    } catch (e) {
      notify(tr('files.importFailed'), '$e', level: 'error');
    }
    _changed();
  }

  /// Runs one line of a paused script and pauses again.
  void step() {
    if (state != RunState.paused) return;
    _runner.step();
    state = RunState.running;
    _changed();
  }

  void togglePause() {
    if (_batch != null) return; // a dry run of a folder has no pause
    if (state == RunState.running) {
      _runner.pause();
      state = RunState.paused;
      _log('system', tr('files.paused'));
    } else if (state == RunState.paused) {
      _runner.resume();
      state = RunState.running;
      _log('system', tr('files.resumed'));
    }
    _changed();
  }

  /// Stop button / kill-switch.
  void stop({bool hotkey = false}) {
    if (_batch != null) {
      _cancelBatch();
      return;
    }
    switch (state) {
      case RunState.countdown:
        state = RunState.idle;
        _log('system', tr('files.startCanceled'));
        _changed();
      case RunState.running || RunState.paused:
        _log('system', hotkey ? tr('files.stoppedByShortcut') : tr('files.stopped'));
        _runner.stop(grace: Duration(milliseconds: hotkey ? 150 : 400));
        // Whatever the script was holding must be released right now.
        backend.releaseAll();
      case RunState.recCountdown:
        state = RunState.idle;
        _changed();
      case RunState.recording:
        stopRecording();
      case RunState.idle:
        break;
    }
  }

  void _onEngineEvent(Map<String, Object?> e) {
    switch (e['t']) {
      case 'log':
        _log('${e['lv']}', '${e['m']}', (e['l'] as int?) ?? 0);
      case 'line':
        _runLine = (e['l'] as int?) ?? 0;
        // Highlight lines only when the running script is the one on screen.
        if (_runScript == current) currentLine.value = _runLine;
      case 'paused':
        // Step mode or a breakpoint stopped before a line.
        _runLine = (e['l'] as int?) ?? 0;
        if (_runScript == current) currentLine.value = (e['l'] as int?) ?? 0;
        if (e['why'] == 'break') {
          _log('system', tr('files.breakpointInspectTheVariablesTab'), (e['l'] as int?) ?? 0);
        }
        state = RunState.paused;
        _changed();
      case 'vars':
        _onVars(e['rows'] as List? ?? const []);
      case 'show':
        final k = '${e['k']}', v = e['v'];
        shown.value = v == null ? ({...shown.value}..remove(k)) : {...shown.value, k: '$v'};
      case 'act':
        _onMapAction(e);
      case 'ghost':
        _ghostOnceDone();
      case 'dry':
        // set_option("dry_run", …) in the script: the start line said otherwise.
        _runDry = e['on'] == true;
        _log(
          'system',
          _runDry ? tr('files.dryRunEnabledByScript') : tr('files.dryRunDisabledByScript'),
          (e['l'] as int?) ?? 0,
        );
      case 'mark':
        backend.showMarker(
          (e['x'] as num).toInt(),
          (e['y'] as num).toInt(),
          shape: settings.clickMarkShape,
          rgb: settings.clickMarkColor,
          size: settings.clickMarkSize,
        );
        _markerTimer?.cancel();
        _markerTimer = Timer(const Duration(milliseconds: 550), backend.hideMarker);
      case 'notify':
        notify('${e['title']}', '${e['body']}');
        _log('info', '🔔 ${e['title']}: ${e['body']}');
      case 'done':
        _onDone(e);
    }
  }
}
