import '../../app/l10n/l10n.dart';
import 'ast.dart';

/// One suggestion of the editor: a built-in function or a code template.
class Completion {
  final String name;

  /// How the call looks, e.g. `click(x, y)`.
  final String signature;
  final String hint;

  /// Text to insert instead of `name(...)`; `|` marks the caret position.
  final String? snippet;
  const Completion(this.name, this.signature, this.hint, {this.snippet});

  bool get isFunction => snippet == null;

  String get insert => snippet ?? (signature.endsWith('()') ? '$name()' : '$name(|)');
}

/// Shown while typing in the editor. Every function here must exist in
/// `ScriptRuntime` (checked by a test).
List<Completion> get completions => L10n.memo(
  'completions',
  () => <Completion>[
    // Mouse
    Completion('click', 'click(x, y)', tr('completions.leftClickOptionsIncludeButton')),
    Completion('double_click', 'double_click(x, y)', tr('runtime_input.doubleClick')),
    Completion('right_click', 'right_click(x, y)', tr('completions.rightClick')),
    Completion('middle_click', 'middle_click(x, y)', tr('completions.clickTheMiddleMouseButton')),
    Completion('move', 'move(x, y, duration: 300)', tr('completions.moveTheCursor')),
    Completion('drag', 'drag(x1, y1, x2, y2, 400)', tr('completions.dragBetweenTwoPointsThe')),
    Completion('hold', 'hold(x, y, 1500)', tr('completions.holdAMouseButtonFor')),
    Completion('scroll', 'scroll(3)', tr('completions.scrollDownWithUpWith')),
    Completion('mouse_down', 'mouse_down(x, y)', tr('completions.pressAMouseButton')),
    Completion('mouse_up', 'mouse_up(x, y)', tr('completions.releaseAMouseButton')),
    Completion('mouse_pos', 'mouse_pos()', tr('completions.cursorPositionXYPx')),
    Completion('mouse_path', tr('completions.mousePathXYMs'), tr('completions.followAPathTryUnit')),
    // Keyboard
    Completion('key', 'key("ctrl+c")', tr('completions.pressAKeyOrShortcut')),
    Completion('key_down', 'key_down("shift")', tr('completions.holdAKey')),
    Completion('key_up', 'key_up("shift")', tr('completions.releaseAKey')),
    Completion('type', tr('completions.typeText'), tr('completions.typeTextInAnyLanguage')),
    Completion('paste', tr('completions.pasteText'), tr('completions.pasteTextViaTheClipboard')),
    // Time
    Completion('wait', 'wait(1s)', tr('completions.pauseForMsSOr')),
    Completion('wait_until', 'wait_until("14:30")', tr('completions.waitUntilTheSpecifiedTime')),
    Completion('on_key', 'on_key("f5", () => { … })', tr('completions.registerACallbackForA')),
    Completion('every', 'every(5m, () => { … })', tr('completions.runACallbackAtRegular')),
    Completion('on_image', tr('completions.onImagePictureP'), tr('completions.runACallbackWhenAn')),
    Completion('watch', tr('completions.watchXYWH'), tr('completions.watchARegionForChanges')),
    Completion('off', 'off(id)', tr('completions.disableACallbackById')),
    Completion('now', 'now()', tr('completions.currentTimeInMillisecondsFor')),
    Completion('elapsed', 'elapsed()', tr('completions.millisecondsSinceTheScriptStarted')),
    Completion('time', 'time()', tr('completions.localTimeAs')),
    Completion('date', 'date()', tr('completions.localDateAs')),
    Completion('clock', 'clock()', '{year, month, day, weekday, hour, minute, second}'),
    // Screen
    Completion('pixel', 'pixel(x, y)', tr('completions.pixelColorAsRrggbb')),
    Completion(
      'pixel_is',
      'pixel_is(x, y, "#FF0000", tolerance: 10)',
      tr('completions.trueIfThePixelMatches'),
    ),
    Completion(
      'wait_pixel',
      'wait_pixel(x, y, "#FF0000", timeout: 10s)',
      tr('completions.waitForAPixelColor'),
    ),
    Completion('avg_color', 'avg_color(x, y, w, h)', tr('completions.regionColorAsRrggbbUse')),
    Completion('hue', 'hue("#FF8800")', tr('completions.hueInDegreesFromTo')),
    Completion('brightness', 'brightness("#FF8800")', tr('completions.perceivedBrightnessFromTo')),
    Completion('saturation', 'saturation("#FF8800")', tr('completions.saturationFromToGrayIs')),
    Completion('find_color', 'find_color("#FF0000", x, y, w, h)', tr('completions.findAColorInA')),
    Completion('read_text', 'read_text(x, y, w, h)', tr('completions.readTextWithLineBreaks')),
    Completion('text_in', tr('completions.textInXYW'), tr('completions.trueIfTheRegionContains')),
    Completion('similar', tr('catalog.similarTextStart'), tr('completions.compareTextWithAPattern')),
    Completion(
      'similarity',
      tr('catalog.similarityTextStart'),
      tr('completions.similarityFromToIdenticalText'),
    ),
    Completion('wait_text', tr('completions.waitTextXYW'), tr('completions.waitForTextInA')),
    Completion('wait_change', 'wait_change(x, y, w, h, timeout: 30s)', tr('completions.waitForARegionTo')),
    Completion('wait_still', 'wait_still(x, y, w, h, still: 1s)', tr('completions.waitUntilTheRegionIs')),
    Completion('same', tr('completions.sameNameXY'), tr('completions.compareTheScreenAtX')),
    Completion(
      'region_diff',
      tr('completions.regionDiffNameXY'),
      tr('completions.percentageOfPixelsThatDiffer'),
    ),
    Completion('snapshot', 'snapshot(x, y, w, h)', tr('completions.keepARegionInMemory')),
    Completion('changed', 'changed(s)', builtinTr('completions.trueIfTheRegionSaved')),
    Completion('read_number', 'read_number(x, y, w, h)', tr('completions.readANumberFromThe')),
    Completion('screenshot', tr('completions.screenshotNameXYW'), tr('completions.saveARegionOrThe')),
    Completion('find_image', tr('completions.findImageName'), tr('completions.findTheImageCenterX')),
    Completion('find_images', tr('completions.findImagesName'), tr('completions.findAllMatchingPositionsOn')),
    Completion(
      'wait_image',
      tr('completions.waitImageNameTimeoutS'),
      tr('completions.waitForTheImageReturns'),
    ),
    Completion('click_image', tr('completions.clickImageName'), tr('completions.clickAMatchingImageReturns')),
    Completion('color_diff', 'color_diff("#FF0000", "#F00000")', tr('completions.colorDistanceFromToUse')),
    Completion('screen_size', 'screen_size()', tr('completions.screenDimensionsWH')),
    // Windows and processes
    Completion('active_window', 'active_window()', tr('completions.activeWindowTitleProcessPid')),
    Completion('windows', 'windows()', tr('completions.arrayOfOpenWindows')),
    Completion('window_exists', 'window_exists("Game")', tr('completions.checkIfAWindowExists')),
    Completion('is_window_active', 'is_window_active("Game")', tr('completions.checkIfTheWindowIs')),
    Completion('focus_window', 'focus_window("Game")', tr('completions.bringAWindowToThe')),
    Completion(
      'set_window_bounds',
      'set_window_bounds("Game", 0, 0, 1280, 720)',
      tr('completions.setWindowPositionAndSize'),
    ),
    Completion('use_window', 'use_window("Game")', tr('completions.useCoordinatesRelativeToThe')),
    Completion('use_screen', 'use_screen()', tr('completions.returnToScreenCoordinates')),
    Completion('require_window', 'require_window("Game")', tr('completions.limitClicksAndKeysTo')),
    Completion(
      'is_process_running',
      'is_process_running("game.exe")',
      tr('completions.checkWhetherAProgramIs'),
    ),
    Completion('kill_process', 'kill_process("game.exe")', tr('completions.terminateAProcess')),
    Completion('launch', 'launch("notepad.exe")', tr('completions.launchAProgramFileOr')),
    Completion('run_command', 'run_command("ipconfig")', tr('completions.runACommandAndReturn')),
    // System and data
    Completion('battery_level', 'battery_level()', tr('completions.batteryPercentageOrNull')),
    Completion('is_charging', 'is_charging()', tr('completions.checkWhetherTheBatteryIs')),
    Completion('is_network_connected', 'is_network_connected()', tr('completions.checkNetworkConnectivity')),
    Completion('cpu_usage', 'cpu_usage()', tr('completions.cpuUsageAsAPercentage')),
    Completion('ram_usage', 'ram_usage()', tr('completions.ramUsageAsAPercentage')),
    Completion('ram_info', 'ram_info()', tr('completions.systemMemoryTotalFreeUsed')),
    Completion('system_power', 'system_power("sleep")', tr('completions.lockSleepHibernateShutDown')),
    Completion('get_clipboard', 'get_clipboard()', tr('catalog.clipboardText')),
    Completion('set_clipboard', tr('catalog.setClipboardText'), tr('completions.copyTextToTheClipboard')),
    Completion('clip_history', 'clip_history()', tr('completions.getSavedEntriesFromClipboard')),
    Completion('paste_clip', 'paste_clip(1)', tr('completions.pasteEntryNFromHistory')),
    Completion('copy_clip', 'copy_clip(1)', tr('completions.copyEntryNToThe')),
    Completion('clip_add', tr('catalog.clipAddText'), tr('completions.addTextToTheScript')),
    Completion('clip_add_file', tr('completions.clipAddFileReportPdf'), tr('completions.queueAFileByName')),
    Completion('paste_next', 'paste_next()', tr('completions.pasteAndRemoveTheNext')),
    Completion('paste_all', 'paste_all()', tr('completions.pasteTheEntireQueueSet')),
    Completion('clip_count', 'clip_count()', tr('completions.numberOfItemsStillQueued')),
    Completion('clip_clear', 'clip_clear()', tr('completions.clearTheQueue')),
    Completion('read_file', 'read_file("a.txt")', tr('completions.readATextFile')),
    Completion('write_file', tr('catalog.writeFileATxtText'), tr('completions.writeAFile')),
    Completion('append_file', tr('catalog.appendFileATxtText'), tr('completions.appendToAFile')),
    Completion('file_exists', 'file_exists("a.txt")', tr('completions.checkWhetherAFileExists')),
    Completion('read_json', tr('completions.readJsonTaskJsonKey'), tr('completions.readAJsonFileOr')),
    Completion('write_json', tr('completions.writeJsonTaskJsonKey'), tr('completions.updateAJsonKeyWhile')),
    Completion('wait_file', tr('completions.waitFileTaskJsonKey'), tr('completions.waitForAFileTo')),
    Completion('export_vars', tr('catalog.exportVarsStateJson'), tr('completions.writeVariablesToJsonFor')),
    Completion('save_data', tr('completions.saveDataKeyValue'), tr('completions.saveAValueBetweenRuns')),
    Completion('load_data', tr('completions.loadDataKey'), tr('completions.readASavedValueOr')),
    // Other
    Completion('log', tr('completions.logTextValue'), tr('completions.writeToTheLog')),
    Completion('warn', tr('completions.warnText'), tr('completions.logAWarning')),
    Completion('notify', tr('completions.notifyTitleText'), tr('completions.displayANotification')),
    Completion('beep', 'beep()', tr('completions.playASystemSoundE')),
    Completion('sound', tr('catalog.soundAlert'), tr('completions.playAWavFileFrom')),
    Completion('ask', tr('catalog.askHowManyTimes'), tr('completions.askForANumberString')),
    Completion('exit', 'exit()', tr('catalog.exitScript')),
    Completion('show', tr('catalog.showKillsKills'), tr('completions.displayAValueOnThe')),
    Completion(
      'run_script',
      tr('completions.runScriptScriptName'),
      tr('completions.runAnotherScriptItsFunctions'),
    ),
    Completion('use', tr('catalog.useSharedCombat'), tr('completions.loadAnotherScriptSFunctions')),
    Completion('set_option', 'set_option("human", true)', tr('completions.setAnOptionSuchAs')),
    Completion('random', 'random(1, 10)', tr('completions.pickARandomNumberFrom')),
    Completion('random_int', 'random_int(1, 10)', tr('completions.pickARandomIntegerFrom')),
    Completion('chance', 'chance(30%)', tr('completions.trueWithProbability')),
    Completion('pick', 'pick([1, 2, 3])', tr('completions.pickARandomArrayItem')),
    Completion('str', 'str(x)', tr('completions.convertToAString')),
    Completion('int', 'int(x)', tr('completions.convertToAnInteger')),
    Completion('float', 'float(x)', tr('completions.convertToADecimalNumber')),
    Completion('len', 'len(x)', tr('completions.lengthOfAStringOr')),
    Completion('type_of', 'type_of(x)', tr('completions.typeOfAValue')),
    Completion('keys', 'keys(o)', tr('completions.objectKeys')),
    Completion('to_json', 'to_json(x)', tr('completions.encodeAValueAsA')),
    Completion('from_json', 'from_json(s)', tr('completions.parseAJsonString')),
    // Templates
    Completion(
      'with_window',
      'with_window("Game") { ... }',
      tr('completions.useWindowRelativeCoordinatesAnd'),
      snippet: 'with_window("|") {\n    \n}',
    ),
    Completion(
      'repeat',
      'repeat (10) { ... }',
      tr('completions.repeatAFixedNumberOf'),
      snippet: 'repeat (|) {\n    \n}',
    ),
    Completion(
      'if',
      builtinTr('completions.ifCondition'),
      tr('slot_render.condition'),
      snippet: 'if (|) {\n    \n}',
    ),
    Completion(
      'while',
      builtinTr('completions.whileCondition'),
      tr('completions.repeatWhileTheConditionHolds'),
      snippet: 'while (|) {\n    \n}',
    ),
    Completion(
      'for',
      'for (i in 1..10) { ... }',
      tr('completions.loopWithACounter'),
      snippet: 'for (i in 1..|) {\n    \n}',
    ),
    Completion(
      'function',
      builtinTr('completions.functionNameAB'),
      tr('completions.defineAFunction'),
      snippet: 'function |() {\n    \n}',
    ),
    Completion(
      'try',
      'try { ... } catch (e) { ... }',
      tr('completions.handleErrors'),
      snippet: 'try {\n    |\n} catch (e) {\n    log(e)\n}',
    ),
  ],
);

/// Named arguments, explained when the mouse hovers over them.
Map<String, String> get paramHints => L10n.memo(
  'paramHints',
  () => <String, String>{
    'timeout': tr('completions.maximumWaitEGTimeout'),
    'tolerance': tr('completions.colorToleranceFromToZero'),
    'engine': tr('completions.ocrEngineWindowsForFast'),
    'lang': tr('completions.windowsOcrLanguageEG'),
    'scale': tr('completions.ocrEnlargementFactorOrImage'),
    'interval': tr('completions.pollingIntervalInMsOr'),
    'button': tr('completions.mouseButtonLeftRightOr'),
    'count': tr('completions.numberOfPresses'),
    'offset': tr('completions.randomClickOffsetInPixels'),
    'hold': tr('completions.holdTimeInMilliseconds'),
    'duration': tr('completions.smoothMovementDurationInMilliseconds'),
    'delay': tr('completions.delayBetweenCharactersInMs'),
    'method': tr('completions.typingMethodAutoUnicodeOr'),
    'unit': tr('completions.useForPercentagePathCoordinates'),
    'speed': tr('completions.pathSpeedMultiplierDoublesSpeed'),
    'restore': tr('completions.returnFocusToThePrevious'),
    'focus': tr('completions.bringTheRequiredWindowTo'),
    'new': tr('completions.openAnotherInstanceEvenIf'),
    'wait': tr('completions.setFalseToContinueBefore'),
    'horizontal': tr('completions.scrollHorizontally'),
    'options': tr('completions.listOfAnswersEG'),
    'errors': tr('completions.allowedNumberOfIncorrectMissing'),
    'percent': tr('completions.minimumPercentageMatchInsteadOf'),
    'still': tr('completions.howLongTheRegionMust'),
    'max': tr('completions.maximumNumberOfMatches'),
    'case': tr('completions.ignoreIgnoresCaseExactDistinguishes'),
    'part': tr('completions.allowASubstringMatchDefault'),
    'area': tr('completions.imageSearchRegionXY'),
    'mode': tr('completions.regionColorCalculationMethod'),
    'by': tr('completions.colorDistanceMethodEG'),
    'when': tr('completions.triggerOnChangedAColor'),
    'every': tr('completions.regionPollingIntervalDefaultS'),
    'pause': tr('completions.cooldownAfterATrigger'),
    'separator': tr('completions.textSeparatorDefaultsToA'),
    'key': tr('completions.jsonKeyToWatchIncluding'),
    'value': tr('completions.requiredJsonValue'),
    'lookalike': tr('completions.treatSimilarCyrillicAndLatin'),
  },
);

final _functionDecl = RegExp(r'function\s+([A-Za-z_]\w*)\s*\(([^)\n]*)\)');

/// Functions declared in the script itself.
List<Completion> scriptFunctions(String source) => [
  for (final m in _functionDecl.allMatches(source))
    Completion(m[1]!, '${m[1]}(${m[2]!.trim()})', tr('completions.functionInThisScript')),
];

/// Functions of the scripts connected with use("…") in [source]
/// ([scriptSource] gives their text): offered like the script's own. Only
/// functions written from the start of a line (top level) are given by use.
List<Completion> usedFunctions(String source, String? Function(String name)? scriptSource) {
  if (scriptSource == null) return const [];
  final out = <Completion>[];
  final seen = <String>{};
  for (final m in _useCall.allMatches(source)) {
    final name = m[2]!;
    if (!seen.add(name.toLowerCase())) continue;
    final src = scriptSource(name);
    if (src == null) continue;
    for (final f in _topFunction.allMatches(src)) {
      out.add(
        Completion(
          f[1]!,
          '${f[1]}(${f[2]!.trim()})',
          tr('completions.functionFromLoadedWithUse', {'arg0': name}),
        ),
      );
    }
  }
  return out;
}

final _useCall = RegExp(r'''\buse\s*\(\s*(["'])([^"'\n]+)\1''');
final _topFunction = RegExp(r'^function\s+([A-Za-z_]\w*)\s*\(([^)\n]*)\)', multiLine: true);

final _camelHump = RegExp('[A-Z]');

/// Finds a function by name; camelCase aliases are understood too.
Completion? completionFor(String name, [List<Completion> extra = const []]) {
  final snake = name.replaceAllMapped(_camelHump, (m) => '_${m[0]!.toLowerCase()}');
  for (final c in [...extra, ...completions]) {
    final callable = c.isFunction || scopedCalls.contains(c.name); // with_window() { }
    if (callable && (c.name == name || c.name == snake)) return c;
  }
  return null;
}

/// Suggestions for an identifier being typed: names that start with
/// [prefix] first, then names that contain it. An exact match is not offered.
List<Completion> suggest(String prefix, [List<Completion> extra = const []]) {
  final p = prefix.toLowerCase();
  if (p.isEmpty) return const [];
  final starts = <Completion>[], contains = <Completion>[];
  final seen = <String>{};
  for (final c in [...extra, ...completions]) {
    final n = c.name.toLowerCase();
    if (n == p || !seen.add(n)) continue;
    if (n.startsWith(p)) {
      starts.add(c);
    } else if (p.length >= 3 && n.contains(p)) {
      contains.add(c);
    }
  }
  return [...starts, ...contains];
}
