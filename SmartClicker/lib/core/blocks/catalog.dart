// Catalogue of blocks: a phrase and parameters for every built-in function,
// categories and the palette.

import '../../app/l10n/l10n.dart';
import '../lang/completions.dart';
import 'blocks.dart';

/// Kind of a parameter: decides the helper next to the slot (point
/// picker, list of pictures, key capture...).
enum PK { coord, size, number, ms, text, color, key, picture, window, process, script, bool, choice, any }

class PSpec {
  final String name;

  /// Short word shown before the slot when it is not part of the label.
  final String label;
  final String hint;
  final PK kind;

  /// Expression put into the slot when the parameter is added.
  final String def;

  /// For [PK.choice]: value (as code) → explanation.
  final Map<String, String> options;

  /// May be left out (only trailing positional parameters).
  final bool optional;

  /// Takes any number of values (log).
  final bool rest;
  const PSpec(
    this.name,
    this.hint, {
    this.kind = PK.any,
    this.def = 'null',
    this.label = '',
    this.options = const {},
    this.optional = false,
    this.rest = false,
  });
}

class BCat {
  final String id;
  final String title;
  final int color;

  /// Name in the narrow column of categories.
  final String short;
  const BCat(this.id, this.title, this.color, this.short);
}

List<BCat> get blockCats => L10n.memo(
  'blockCats',
  () => <BCat>[
    BCat('control', tr('catalog.control'), 0xFFC7870F, tr('catalog.control')),
    BCat('mouse', tr('catalog.mouse'), 0xFF3B78D8, tr('catalog.mouse')),
    BCat('keys', tr('catalog.keyboard'), 0xFF7D55D9, tr('catalog.keys')),
    BCat('wait', tr('catalog.timeAndDelays'), 0xFF0F949A, tr('catalog.wait')),
    BCat('screen', tr('catalog.screenAndImages'), 0xFF2E9455, tr('reports.screen')),
    BCat('windows', tr('catalog.windowsAndPrograms'), 0xFFBA4479, tr('catalog.windows')),
    BCat('vars', tr('catalog.variablesAndLog'), 0xFFD45A26, tr('catalog.variables')),
    BCat('ops', tr('catalog.operatorsAndNumbers'), 0xFF5E9420, tr('catalog.operators')),
    BCat('system', tr('catalog.systemAndFiles'), 0xFF5F6D8A, tr('reports.system')),
    BCat('funcs', tr('catalog.myFunctions'), 0xFF9B42BC, tr('profile_dialog.functions')),
    BCat('other', tr('catalog.commentsAndCode'), 0xFF596070, tr('catalog.notes')),
  ],
);

BCat catById(String id) => blockCats.firstWhere((c) => c.id == id, orElse: () => blockCats.last);

/// A built-in function as a block.
class FSpec {
  final String name;
  final String cat;

  /// Words of the block; `{param}` marks where a slot goes.
  final String label;
  final List<PSpec> params;

  /// Named parameters that make sense for this function (see [namedParams]).
  final List<String> named;

  /// What the function gives back (null — nothing useful).
  final String? returns;

  /// Name of the variable when a value block is dropped among statements.
  final String saveAs;

  /// Code of the palette item.
  final String example;

  /// Offered as a statement; otherwise only as a value for slots.
  final bool statement;

  /// Boolean calls can be dropped as conditions, regardless of UI language.
  final bool condition;

  /// Own explanation; by default the one of the code editor.
  final String about;
  const FSpec(
    this.name,
    this.cat,
    this.label,
    this.params,
    this.example, {
    this.named = const [],
    this.returns,
    this.saveAs = 'result',
    this.statement = true,
    this.condition = false,
    this.about = '',
  });

  /// Explanation shown under the mouse (the same as in the code editor).
  String get hint => about.isNotEmpty ? about : (completionFor(name)?.hint ?? '');
  String get signature => completionFor(name)?.signature ?? '$name(...)';
  bool get isValue => returns != null;

  PSpec? param(String name) {
    for (final p in params) {
      if (p.name == name) return p;
    }
    return null;
  }
}

// ---------------------------------------------------------------- parameters

String get _hx => tr('catalog.xCoordinateInPixelsOr');
String get _hy => tr('catalog.yCoordinateInPixelsOr');
String get _hw => tr('catalog.widthInPixelsOrPercent');
String get _hh => tr('catalog.heightInPixelsOrPercent');
String get _hColor => tr('catalog.colorRrggbbUseFOr');
String get _hPicture => tr('catalog.pictureNameInFilesWithout');
String get _hWindow => tr('catalog.windowTitleFragmentExecutableOr');
String get _hKey => tr('catalog.keyOrShortcutEG');
String get _hMs => tr('catalog.timeInMillisecondsSM');
String get _hText => tr('catalog.quotedTextOrVariable');

PSpec get _x => PSpec('x', _hx, kind: PK.coord, def: '50%');
PSpec get _y => PSpec('y', _hy, kind: PK.coord, def: '50%');
PSpec get _xo => PSpec(
  'x',
  tr('catalog.defaultsToTheCursorPosition', {'arg0': _hx}),
  kind: PK.coord,
  def: '50%',
  optional: true,
);
PSpec get _yo => PSpec('y', _hy, kind: PK.coord, def: '50%', optional: true);
PSpec get _w => PSpec('w', _hw, kind: PK.size, def: '20%');
PSpec get _h => PSpec('h', _hh, kind: PK.size, def: '10%');
PSpec get _ax => PSpec(
  'x',
  tr('catalog.leftEdgeInPixelsOr'),
  kind: PK.coord,
  def: '0',
  label: tr('catalog.inRegion'),
  optional: true,
);
PSpec get _ay => PSpec('y', tr('catalog.topEdgeOfRegion'), kind: PK.coord, def: '0', optional: true);
PSpec get _aw => PSpec('w', _hw, kind: PK.size, def: '100%', optional: true);
PSpec get _ah => PSpec('h', _hh, kind: PK.size, def: '100%', optional: true);
PSpec get _rx => PSpec('x', tr('catalog.leftEdgeInPixelsOr'), kind: PK.coord, def: '40%');
PSpec get _ry => PSpec('y', tr('catalog.topEdgeOfRegion'), kind: PK.coord, def: '40%');
PSpec get _picture => PSpec('name', _hPicture, kind: PK.picture, def: builtinTr('catalog.button'));
PSpec get _px => PSpec('x', tr('catalog.leftEdgeInPixelsOr1583'), kind: PK.coord, def: '0', optional: true);
PSpec get _py => PSpec('y', tr('catalog.topEdge'), kind: PK.coord, def: '0', optional: true);
PSpec get _snap => PSpec('snap', tr('catalog.variableContainingASnapshot'), def: 's');
PSpec get _window => PSpec('window', _hWindow, kind: PK.window, def: builtinTr('container_render.notepad'));
PSpec get _process =>
    PSpec('process', tr('catalog.programEGGameExe'), kind: PK.process, def: '"notepad.exe"');
PSpec get _color => PSpec('color', _hColor, kind: PK.color, def: '"#FF0000"');
PSpec get _value => PSpec('value', tr('catalog.numberTextOrVariable'), def: '0');

/// Named parameters: how they look as slots.
Map<String, PSpec> get namedParams => L10n.memo(
  'namedParams',
  () => <String, PSpec>{
    'timeout': PSpec('timeout', paramHints['timeout']!, kind: PK.ms, def: '5s', label: tr('catalog.timeout')),
    'tolerance': PSpec(
      'tolerance',
      paramHints['tolerance']!,
      kind: PK.number,
      def: '20',
      label: tr('catalog.tolerance'),
    ),
    'engine': PSpec(
      'engine',
      paramHints['engine']!,
      kind: PK.choice,
      def: '"paddle"',
      label: tr('catalog.recognition'),
      options: {'"paddle"': tr('catalog.accuratePaddleocr'), '"windows"': tr('catalog.fastWindows')},
    ),
    'lang': PSpec('lang', paramHints['lang']!, kind: PK.text, def: '"ru"', label: tr('catalog.language')),
    'scale': PSpec('scale', paramHints['scale']!, def: '"auto"', label: tr('catalog.scale')),
    'interval': PSpec(
      'interval',
      paramHints['interval']!,
      kind: PK.ms,
      def: '500',
      label: tr('catalog.checkEvery'),
    ),
    'button': PSpec(
      'button',
      paramHints['button']!,
      kind: PK.choice,
      def: '"right"',
      label: tr('script_templates.button'),
      options: {
        '"left"': tr('catalog.left'),
        '"right"': tr('catalog.right'),
        '"middle"': tr('catalog.middle'),
      },
    ),
    'count': PSpec(
      'count',
      paramHints['count']!,
      kind: PK.number,
      def: '2',
      label: tr('container_render.times'),
    ),
    'offset': PSpec('offset', paramHints['offset']!, kind: PK.number, def: '10', label: tr('catalog.offset')),
    'hold': PSpec('hold', paramHints['hold']!, kind: PK.ms, def: '100', label: tr('catalog.hold')),
    'duration': PSpec(
      'duration',
      paramHints['duration']!,
      kind: PK.ms,
      def: '300',
      label: tr('catalog.moveOver'),
    ),
    'delay': PSpec('delay', paramHints['delay']!, kind: PK.ms, def: '50', label: tr('catalog.typingDelay')),
    'method': PSpec(
      'method',
      paramHints['method']!,
      kind: PK.choice,
      def: '"keys"',
      label: tr('catalog.inputMethod'),
      options: {
        '"auto"': tr('catalog.automatic'),
        '"keys"': tr('catalog.physicalKeys'),
        '"unicode"': tr('catalog.unicode'),
      },
    ),
    'unit': PSpec(
      'unit',
      paramHints['unit']!,
      kind: PK.choice,
      def: '"%"',
      label: tr('catalog.units'),
      options: {'"%"': tr('catalog.percent')},
    ),
    'speed': PSpec('speed', paramHints['speed']!, kind: PK.number, def: '2', label: tr('catalog.speed')),
    'focus': PSpec(
      'focus',
      paramHints['focus']!,
      kind: PK.bool,
      def: 'false',
      label: tr('catalog.bringToFront'),
    ),
    'new': PSpec('new', paramHints['new']!, kind: PK.bool, def: 'true', label: tr('catalog.newInstance')),
    'wait': PSpec('wait', paramHints['wait']!, kind: PK.bool, def: 'false', label: tr('catalog.waitForExit')),
    'options': PSpec(
      'options',
      paramHints['options']!,
      def: builtinTr('catalog.fastSlow'),
      label: tr('catalog.choices'),
    ),
    'horizontal': PSpec(
      'horizontal',
      paramHints['horizontal']!,
      kind: PK.bool,
      def: 'true',
      label: tr('catalog.horizontal'),
    ),
    'errors': PSpec(
      'errors',
      paramHints['errors']!,
      kind: PK.number,
      def: '1',
      label: tr('catalog.letterErrors'),
    ),
    'percent': PSpec(
      'percent',
      paramHints['percent']!,
      kind: PK.number,
      def: '80',
      label: tr('catalog.match'),
    ),
    'case': PSpec(
      'case',
      paramHints['case']!,
      kind: PK.choice,
      def: '"exact"',
      label: tr('catalog.case'),
      options: {'"ignore"': tr('catalog.ignore'), '"exact"': tr('catalog.exact')},
    ),
    'part': PSpec(
      'part',
      paramHints['part']!,
      kind: PK.bool,
      def: 'false',
      label: tr('catalog.partialMatch'),
    ),
    'still': PSpec('still', paramHints['still']!, kind: PK.ms, def: '2s', label: tr('catalog.stillFor')),
    'max': PSpec('max', paramHints['max']!, kind: PK.number, def: '10', label: tr('catalog.atMost')),
    'area': PSpec('area', paramHints['area']!, def: '[0, 0, 50%, 50%]', label: tr('catalog.searchArea')),
    'separator': PSpec(
      'separator',
      paramHints['separator']!,
      kind: PK.text,
      def: '", "',
      label: tr('catalog.separator'),
    ),
    'key': PSpec('key', paramHints['key']!, kind: PK.text, def: '"ready"', label: tr('catalog.key')),
    'value': PSpec('value', paramHints['value']!, def: 'true', label: tr('slot_render.value')),
    'lookalike': PSpec(
      'lookalike',
      paramHints['lookalike']!,
      kind: PK.bool,
      def: 'false',
      label: tr('catalog.similarCyrillicAndLatinLetters'),
    ),
    'mode': PSpec(
      'mode',
      paramHints['mode']!,
      kind: PK.choice,
      def: '"median"',
      label: tr('catalog.method'),
      options: {
        '"avg"': tr('catalog.mean'),
        '"median"': tr('catalog.median'),
        '"main"': tr('catalog.dominantColor'),
      },
    ),
    'by': PSpec(
      'by',
      paramHints['by']!,
      kind: PK.choice,
      def: '"hue"',
      label: tr('catalog.by'),
      options: {
        '"rgb"': tr('catalog.channels'),
        '"hue"': tr('catalog.hue'),
        '"bright"': tr('catalog.brightness'),
      },
    ),
    'when': PSpec(
      'when',
      paramHints['when']!,
      kind: PK.text,
      def: builtinTr('catalog.changed'),
      label: tr('catalog.when'),
    ),
    'every': PSpec(
      'every',
      paramHints['every']!,
      kind: PK.ms,
      def: '1s',
      label: tr('catalog.checkEvery1638'),
    ),
    'pause': PSpec('pause', paramHints['pause']!, kind: PK.ms, def: '10m', label: tr('catalog.cooldown')),
  },
);

PSpec namedSpec(String name) =>
    namedParams[name] ??
    PSpec(name, paramHints[name] ?? tr('catalog.namedParameter', {'arg0': name}), label: name);

const _click = ['offset', 'hold', 'duration'];
const _ocr = ['engine', 'lang', 'scale'];
const _match = ['errors', 'percent', 'case', 'part', 'lookalike'];
const _image = ['tolerance', 'scale'];

// ------------------------------------------------------------------ functions

List<FSpec> get functionSpecs => L10n.memo(
  'functionSpecs',
  () => <FSpec>[
    // Mouse
    FSpec(
      'click',
      'mouse',
      tr('catalog.click'),
      [_xo, _yo],
      'click(50%, 50%)',
      named: ['button', 'count', ..._click],
    ),
    FSpec(
      'double_click',
      'mouse',
      tr('catalog.doubleClick'),
      [_xo, _yo],
      'double_click(50%, 50%)',
      named: _click,
    ),
    FSpec(
      'right_click',
      'mouse',
      tr('catalog.rightClick'),
      [_xo, _yo],
      'right_click(50%, 50%)',
      named: ['count', ..._click],
    ),
    FSpec(
      'middle_click',
      'mouse',
      tr('catalog.middleClick'),
      [_xo, _yo],
      'middle_click(50%, 50%)',
      named: ['count', ..._click],
    ),
    FSpec('move', 'mouse', tr('catalog.moveTo'), [_x, _y], 'move(50%, 50%)', named: ['duration', 'offset']),
    FSpec(
      'drag',
      'mouse',
      tr('catalog.dragFromTo'),
      [
        PSpec('x1', tr('catalog.startX'), kind: PK.coord, def: '40%'),
        PSpec('y1', tr('catalog.startY'), kind: PK.coord, def: '50%'),
        PSpec('x2', tr('catalog.endX'), kind: PK.coord, def: '60%'),
        PSpec('y2', tr('catalog.endY'), kind: PK.coord, def: '50%'),
        PSpec(
          'duration',
          tr('catalog.durationInMsDefault'),
          kind: PK.ms,
          def: '400',
          label: tr('catalog.over'),
          optional: true,
        ),
      ],
      'drag(40%, 50%, 60%, 50%)',
      named: ['button'],
    ),
    FSpec(
      'hold',
      'mouse',
      tr('catalog.holdMouseAt'),
      [
        _x,
        _y,
        PSpec(
          'duration',
          tr('catalog.durationInMsDefault1654'),
          kind: PK.ms,
          def: '1500',
          label: tr('block_render.by'),
          optional: true,
        ),
      ],
      'hold(50%, 50%, 1500)',
      named: ['button'],
    ),
    FSpec(
      'scroll',
      'mouse',
      tr('catalog.scroll'),
      [
        PSpec('amount', tr('catalog.wheelStepsPositiveDownAnd'), kind: PK.number, def: '3'),
        PSpec(
          'x',
          tr('catalog.scrollAtXDefaultsTo'),
          kind: PK.coord,
          def: '50%',
          label: tr('catalog.at'),
          optional: true,
        ),
        PSpec('y', tr('catalog.scrollAtY'), kind: PK.coord, def: '50%', optional: true),
      ],
      'scroll(3)',
      named: ['horizontal'],
    ),
    FSpec(
      'mouse_down',
      'mouse',
      tr('catalog.mouseDown'),
      [_xo, _yo],
      'mouse_down()',
      named: ['button', 'duration'],
    ),
    FSpec(
      'mouse_up',
      'mouse',
      tr('catalog.mouseUp'),
      [_xo, _yo],
      'mouse_up()',
      named: ['button', 'duration'],
    ),
    FSpec(
      'mouse_path',
      'mouse',
      tr('catalog.followPath'),
      [PSpec('points', tr('catalog.recordedPointsXYMs'), kind: PK.text, def: '"100,100,0 400,300,200"')],
      'mouse_path("100,100,0 400,300,200")',
      named: ['unit', 'speed'],
    ),
    FSpec(
      'mouse_pos',
      'mouse',
      tr('catalog.cursorPosition'),
      [],
      'mouse_pos()',
      returns: tr('catalog.xYPxPyIn'),
      saveAs: 'pos',
      statement: false,
    ),

    // Keyboard
    FSpec(
      'key',
      'keys',
      tr('catalog.press'),
      [PSpec('key', _hKey, kind: PK.key, def: '"enter"')],
      'key("enter")',
      named: ['count', 'hold'],
    ),
    FSpec('key_down', 'keys', tr('catalog.hold1667'), [
      PSpec('key', _hKey, kind: PK.key, def: '"shift"'),
    ], 'key_down("shift")'),
    FSpec('key_up', 'keys', tr('catalog.release'), [
      PSpec('key', _hKey, kind: PK.key, def: '"shift"'),
    ], 'key_up("shift")'),
    FSpec(
      'type',
      'keys',
      tr('catalog.type'),
      [PSpec('text', tr('catalog.textInAnyLanguage'), kind: PK.text, def: builtinTr('catalog.hello'))],
      builtinTr('catalog.typeHello'),
      named: ['delay', 'method'],
    ),
    FSpec('paste', 'keys', tr('catalog.paste'), [
      PSpec('text', tr('catalog.pasteViaTheClipboardCtrl'), kind: PK.text, def: builtinTr('catalog.hello')),
    ], builtinTr('catalog.pasteHello')),

    // Waiting and time
    FSpec('wait', 'wait', tr('catalog.wait1676'), [PSpec('ms', _hMs, kind: PK.ms, def: '1s')], 'wait(1s)'),
    FSpec(
      'on_key',
      'control',
      tr('catalog.onDo'),
      [
        PSpec('key', tr('catalog.keyOrShortcutYouPress'), kind: PK.key, def: '"f5"'),
        PSpec('do', tr('catalog.callback'), def: builtinTr('catalog.logPressed')),
      ],
      builtinTr('catalog.onKeyFLogPressed'),
      returns: tr('catalog.reactionIdForOff'),
      saveAs: 'reaction',
    ),
    FSpec(
      'every',
      'control',
      tr('catalog.everyDo'),
      [
        PSpec('ms', tr('catalog.intervalEGMS'), kind: PK.ms, def: '5m'),
        PSpec('do', tr('catalog.callback1685'), def: '() => { key("4") }'),
      ],
      'every(5m, () => { key("4") })',
      returns: tr('catalog.reactionIdForOff'),
      saveAs: 'reaction',
    ),
    FSpec(
      'on_image',
      'control',
      tr('catalog.whenImageAppearsDo'),
      [_picture, PSpec('do', tr('catalog.callbackPWherePIs'), def: '(p) => { click(p) }')],
      builtinTr('catalog.onImageButtonPClick'),
      named: ['interval', 'area', 'tolerance', 'scale'],
      returns: tr('catalog.reactionIdForOff'),
      saveAs: 'reaction',
    ),
    FSpec(
      'watch',
      'control',
      tr('catalog.watchRegionDo'),
      [
        _rx,
        _ry,
        _w,
        _h,
        PSpec('do', tr('catalog.callbackInfoWithRegionDetails'), def: '() => { key("f5") }'),
      ],
      builtinTr('catalog.watchKeyFWhenChanged'),
      named: ['when', 'every', 'pause', 'tolerance', 'percent', 'mode'],
      returns: tr('catalog.reactionIdForOff'),
      saveAs: 'reaction',
    ),
    FSpec('off', 'control', tr('catalog.disableReaction'), [
      PSpec('id', tr('catalog.idFromOnKeyEvery'), kind: PK.number, def: '1'),
    ], 'off(1)'),
    FSpec('wait_until', 'wait', tr('catalog.waitUntil'), [
      PSpec('time', tr('catalog.timeHhMmOrHh'), kind: PK.text, def: '"14:30"'),
    ], 'wait_until("14:30")'),
    FSpec(
      'wait_pixel',
      'wait',
      tr('catalog.waitForAt'),
      [_x, _y, _color],
      'wait_pixel(50%, 50%, "#FF0000", timeout: 10s)',
      named: ['timeout', 'tolerance', 'interval'],
      condition: true,
      returns: tr('catalog.trueOnSuccessFalseOn'),
    ),
    FSpec(
      'wait_text',
      'wait',
      tr('catalog.waitForIn'),
      [
        _rx,
        _ry,
        _w,
        _h,
        PSpec('text', tr('catalog.textToWaitFor'), kind: PK.text, def: builtinTr('catalog.ready')),
      ],
      builtinTr('catalog.waitTextReadyTimeoutS'),
      named: ['timeout', 'interval', ..._ocr, ..._match],
      condition: true,
      returns: tr('catalog.trueOnSuccessFalseOn'),
    ),
    FSpec(
      'wait_change',
      'wait',
      tr('catalog.waitForChangeIn'),
      [_rx, _ry, _w, _h],
      'wait_change(40%, 40%, 20%, 10%, timeout: 30s)',
      named: ['timeout', 'interval', 'percent', 'tolerance'],
      condition: true,
      returns: tr('catalog.trueIfChangedFalseOn'),
    ),
    FSpec(
      'wait_still',
      'wait',
      tr('catalog.waitForToSettle'),
      [_rx, _ry, _w, _h],
      'wait_still(40%, 40%, 20%, 10%, still: 1s)',
      named: ['still', 'timeout', 'interval', 'percent', 'tolerance'],
      condition: true,
      returns: tr('catalog.trueIfStableFalseOn'),
    ),
    FSpec(
      'wait_image',
      'wait',
      tr('catalog.waitForImage'),
      [_picture, _ax, _ay, _aw, _ah],
      builtinTr('catalog.waitImageButtonTimeoutS'),
      named: ['timeout', 'interval', ..._image],
      returns: tr('catalog.xYIfFoundOtherwise'),
      saveAs: 'pos',
    ),
    FSpec(
      'now',
      'wait',
      tr('catalog.currentTimeInMs'),
      [],
      'now()',
      returns: tr('catalog.millisecondsForTimingEG'),
      saveAs: 'start',
      statement: false,
    ),
    FSpec(
      'elapsed',
      'wait',
      tr('catalog.elapsedTimeInMs'),
      [],
      'elapsed()',
      returns: tr('catalog.millisecondsSinceStart'),
      saveAs: 'ms',
      statement: false,
    ),
    FSpec(
      'time',
      'wait',
      tr('catalog.timeHhMmSs'),
      [],
      'time()',
      returns: tr('catalog.string'),
      saveAs: 't',
      statement: false,
    ),
    FSpec(
      'date',
      'wait',
      tr('catalog.dateYyyyMmDd'),
      [],
      'date()',
      returns: tr('catalog.string1716'),
      saveAs: 'd',
      statement: false,
    ),
    FSpec(
      'clock',
      'wait',
      tr('catalog.dateAndTime'),
      [],
      'clock()',
      returns: '{year, month, day, weekday, hour, minute, second}',
      saveAs: 'c',
      statement: false,
    ),

    // Screen and pictures
    FSpec(
      'pixel',
      'screen',
      tr('catalog.pixelColorAt'),
      [_x, _y],
      'pixel(50%, 50%)',
      returns: tr('catalog.colorRrggbb'),
      saveAs: 'color',
      statement: false,
    ),
    FSpec(
      'pixel_is',
      'screen',
      tr('catalog.pixelAtIs'),
      [_x, _y, _color],
      'pixel_is(50%, 50%, "#FFFFFF")',
      named: ['tolerance'],
      condition: true,
      returns: 'true / false',
      saveAs: 'ok',
      statement: false,
    ),
    FSpec(
      'avg_color',
      'screen',
      tr('catalog.colorOfRegion'),
      [_rx, _ry, _w, _h],
      'avg_color(40%, 40%, 20%, 10%)',
      named: ['mode'],
      returns: tr('catalog.colorRrggbb'),
      saveAs: 'color',
      statement: false,
    ),
    FSpec(
      'hue',
      'screen',
      tr('catalog.hueOf'),
      [_color],
      'hue("#FF8800")',
      returns: tr('catalog.degreesFromTo'),
      saveAs: 'h',
      statement: false,
    ),
    FSpec(
      'brightness',
      'screen',
      tr('catalog.brightnessOf'),
      [_color],
      'brightness("#FF8800")',
      returns: '0..255',
      saveAs: 'b',
      statement: false,
    ),
    FSpec(
      'saturation',
      'screen',
      tr('catalog.saturationOf'),
      [_color],
      'saturation("#FF8800")',
      returns: tr('catalog.isGray'),
      saveAs: 's',
      statement: false,
    ),
    FSpec(
      'find_color',
      'screen',
      tr('catalog.findColor'),
      [_color, _ax, _ay, _aw, _ah],
      'find_color("#FF0000")',
      named: ['tolerance'],
      returns: tr('catalog.xYOrNull'),
      saveAs: 'pos',
      statement: false,
    ),
    FSpec(
      'read_text',
      'screen',
      tr('catalog.readTextIn'),
      [_rx, _ry, _w, _h],
      'read_text(40%, 40%, 20%, 10%)',
      named: _ocr,
      returns: tr('catalog.recognizedTextWithLineBreaks'),
      saveAs: 'text',
      statement: false,
    ),
    FSpec(
      'text_in',
      'screen',
      tr('catalog.regionContains'),
      [
        _rx,
        _ry,
        _w,
        _h,
        PSpec('text', tr('catalog.textToFind'), kind: PK.text, def: builtinTr('catalog.ready')),
      ],
      builtinTr('catalog.textInReady'),
      named: [..._ocr, ..._match],
      condition: true,
      returns: 'true / false',
      saveAs: 'found',
      statement: false,
    ),
    FSpec(
      'similar',
      'screen',
      tr('catalog.resembles'),
      [
        PSpec('text', tr('catalog.textUsuallyFromReadText'), def: 'text'),
        PSpec('pattern', tr('catalog.expectedText'), kind: PK.text, def: builtinTr('catalog.start')),
      ],
      builtinTr('catalog.similarTextStart'),
      named: _match,
      condition: true,
      returns: 'true / false',
      saveAs: 'ok',
      statement: false,
    ),
    FSpec(
      'similarity',
      'screen',
      tr('catalog.similarityOfTo'),
      [
        PSpec('text', tr('catalog.textUsuallyFromReadText'), def: 'text'),
        PSpec('pattern', tr('catalog.expectedText'), kind: PK.text, def: builtinTr('catalog.start')),
      ],
      builtinTr('catalog.similarityTextStart'),
      named: _match,
      returns: '0..100',
      saveAs: 'score',
      statement: false,
    ),
    FSpec(
      'read_number',
      'screen',
      tr('catalog.readNumberIn'),
      [_rx, _ry, _w, _h],
      'read_number(40%, 40%, 20%, 10%)',
      named: _ocr,
      returns: tr('catalog.numberOrNull'),
      saveAs: 'n',
      statement: false,
    ),
    FSpec(
      'find_image',
      'screen',
      tr('catalog.findImage'),
      [_picture, _ax, _ay, _aw, _ah],
      builtinTr('catalog.findImageButton'),
      named: _image,
      returns: tr('catalog.imageCenterXYOr'),
      saveAs: 'pos',
      statement: false,
    ),
    FSpec(
      'same',
      'screen',
      tr('catalog.locationMatches'),
      [_picture, _px, _py],
      builtinTr('catalog.sameButton'),
      named: ['tolerance', 'percent'],
      condition: true,
      returns: tr('catalog.trueIfUnchanged'),
      saveAs: 'ok',
      statement: false,
    ),
    FSpec(
      'region_diff',
      'screen',
      tr('catalog.differenceAtFrom'),
      [_picture, _px, _py],
      builtinTr('catalog.regionDiffButton'),
      named: ['tolerance'],
      returns: tr('catalog.percentIdenticalAndEntirelyDifferent'),
      saveAs: 'diff',
      statement: false,
    ),
    FSpec(
      'snapshot',
      'screen',
      tr('catalog.snapshotOf'),
      [_ax, _ay, _aw, _ah],
      'snapshot(40%, 40%, 20%, 10%)',
      returns: tr('catalog.snapshotForChangedSameOr'),
      saveAs: 's',
      statement: false,
    ),
    FSpec(
      'changed',
      'screen',
      tr('catalog.regionInChanged'),
      [_snap],
      'changed(s)',
      named: ['tolerance', 'percent'],
      condition: true,
      returns: tr('catalog.trueIfChanged'),
      saveAs: 'moved',
      statement: false,
    ),
    FSpec(
      'find_images',
      'screen',
      tr('catalog.findAllMatchesOf'),
      [_picture, _ax, _ay, _aw, _ah],
      builtinTr('catalog.findImagesCoin'),
      named: [..._image, 'max'],
      returns: tr('catalog.listOfXYPositions'),
      saveAs: 'places',
      statement: false,
    ),
    FSpec(
      'click_image',
      'screen',
      tr('catalog.clickImage'),
      [_picture, _ax, _ay, _aw, _ah],
      builtinTr('catalog.clickImageButton'),
      named: ['timeout', 'interval', ..._image, 'button', 'count', 'offset'],
      condition: true,
      returns: tr('catalog.trueIfClickedFalseIf'),
      saveAs: 'clicked',
    ),
    FSpec('screenshot', 'screen', tr('catalog.saveScreenshotAs'), [
      PSpec('name', tr('catalog.fileNameInFilesWithout'), kind: PK.text, def: builtinTr('catalog.snapshot')),
      _ax,
      _ay,
      _aw,
      _ah,
    ], builtinTr('catalog.screenshotSnapshot')),
    FSpec(
      'color_diff',
      'screen',
      tr('catalog.differenceBetweenAnd'),
      [
        PSpec('a', _hColor, kind: PK.color, def: '"#FF0000"'),
        PSpec('b', _hColor, kind: PK.color, def: '"#F00000"'),
      ],
      'color_diff("#FF0000", "#F00000")',
      named: ['by'],
      returns: tr('catalog.forIdenticalColors'),
      saveAs: 'diff',
      statement: false,
    ),
    FSpec(
      'screen_size',
      'screen',
      tr('catalog.screenSize'),
      [],
      'screen_size()',
      returns: tr('catalog.wHInPixels'),
      saveAs: 'screen',
      statement: false,
    ),

    // Windows and programs
    FSpec(
      'focus_window',
      'windows',
      tr('catalog.focusWindow'),
      [_window],
      builtinTr('catalog.focusWindowNotepad'),
      condition: true,
      returns: tr('catalog.trueIfFound'),
    ),
    FSpec('use_window', 'windows', tr('catalog.useCoordinatesRelativeTo'), [
      _window,
    ], builtinTr('catalog.useWindowNotepad')),
    FSpec('use_screen', 'windows', tr('catalog.useScreenCoordinates'), [], 'use_screen()'),
    FSpec(
      'require_window',
      'windows',
      tr('catalog.restrictInputTo'),
      [
        PSpec(
          'window',
          tr('catalog.useNullToClearThe', {'arg0': _hWindow}),
          kind: PK.window,
          def: builtinTr('container_render.notepad'),
        ),
      ],
      builtinTr('catalog.requireWindowNotepad'),
      named: ['focus'],
    ),
    FSpec('set_window_bounds', 'windows', tr('catalog.setWindowAtSize'), [
      _window,
      PSpec('x', tr('catalog.leftInPixels'), kind: PK.number, def: '0'),
      PSpec('y', tr('catalog.topInPixels'), kind: PK.number, def: '0'),
      PSpec('w', tr('catalog.widthInPixels'), kind: PK.number, def: '1280'),
      PSpec('h', tr('catalog.heightInPixels'), kind: PK.number, def: '720'),
    ], builtinTr('catalog.setWindowBoundsNotepad')),
    FSpec(
      'window_exists',
      'windows',
      tr('catalog.windowExists'),
      [_window],
      builtinTr('catalog.windowExistsNotepad'),
      condition: true,
      returns: 'true / false',
      saveAs: 'open',
      statement: false,
    ),
    FSpec(
      'is_window_active',
      'windows',
      tr('catalog.windowIsActive'),
      [_window],
      builtinTr('catalog.isWindowActiveNotepad'),
      condition: true,
      returns: 'true / false',
      saveAs: 'active',
      statement: false,
    ),
    FSpec(
      'active_window',
      'windows',
      tr('catalog.activeWindow'),
      [],
      'active_window()',
      returns: '{title, process, pid, x, y, w, h}',
      saveAs: 'win',
      statement: false,
    ),
    FSpec(
      'windows',
      'windows',
      tr('catalog.openWindows'),
      [],
      'windows()',
      returns: tr('catalog.arrayOfWindowsTitleProcess'),
      saveAs: 'list',
      statement: false,
    ),
    FSpec(
      'launch',
      'windows',
      tr('catalog.launch'),
      [PSpec('path', tr('catalog.programFileOrLink'), kind: PK.text, def: '"notepad.exe"')],
      'launch("notepad.exe")',
      named: ['new'],
    ),
    FSpec(
      'is_process_running',
      'windows',
      tr('catalog.processIsRunning'),
      [_process],
      'is_process_running("notepad.exe")',
      condition: true,
      returns: 'true / false',
      saveAs: 'running',
      statement: false,
    ),
    FSpec('kill_process', 'windows', tr('catalog.closeProcess'), [_process], 'kill_process("notepad.exe")'),
    FSpec(
      'run_command',
      'windows',
      tr('catalog.runCommand'),
      [PSpec('command', tr('catalog.commandLine'), kind: PK.text, def: '"ipconfig"')],
      'run_command("ipconfig")',
      named: ['wait'],
      returns: '{code, out, err}',
      saveAs: 'res',
    ),

    // Variables and log
    FSpec('log', 'vars', tr('catalog.log'), [
      PSpec(
        'values',
        tr('catalog.textNumbersOrVariables'),
        kind: PK.text,
        def: builtinTr('catalog.text'),
        rest: true,
      ),
    ], builtinTr('catalog.logDone')),
    FSpec('warn', 'vars', tr('catalog.logWarning'), [
      PSpec('text', _hText, kind: PK.text, def: builtinTr('catalog.warning')),
    ], builtinTr('catalog.warnWarning')),
    FSpec('notify', 'vars', tr('catalog.notify'), [
      PSpec('title', tr('catalog.notificationTitle'), kind: PK.text, def: '"SmartClicker"'),
      PSpec(
        'text',
        tr('catalog.notificationBody'),
        kind: PK.text,
        def: builtinTr('catalog.ready'),
        optional: true,
      ),
    ], builtinTr('catalog.notifySmartclickerDone')),
    FSpec('beep', 'vars', tr('catalog.playWindowsSound'), [
      PSpec(
        'kind',
        tr('catalog.soundType'),
        kind: PK.choice,
        def: '"info"',
        optional: true,
        options: {
          '"info"': tr('catalog.message'),
          '"ok"': tr('catalog.default'),
          '"warn"': tr('script_check.warning'),
          '"error"': tr('script_check.error'),
        },
      ),
    ], 'beep()'),
    FSpec('sound', 'vars', tr('catalog.playSound'), [
      PSpec('name', tr('catalog.wavFileInFiles'), kind: PK.text, def: builtinTr('catalog.alert')),
    ], builtinTr('catalog.soundAlert')),
    FSpec(
      'ask',
      'vars',
      tr('catalog.askAtLaunch'),
      [
        PSpec(
          'text',
          tr('catalog.questionShownWhenStarting'),
          kind: PK.text,
          def: builtinTr('catalog.howManyTimes'),
        ),
        PSpec(
          'default',
          tr('catalog.defaultAnswerAndFieldType'),
          def: '10',
          label: tr('catalog.default1821'),
          optional: true,
        ),
      ],
      builtinTr('catalog.askHowManyTimes'),
      named: ['options'],
      returns: tr('catalog.answer'),
      saveAs: 'answer',
      statement: false,
    ),
    FSpec('save_data', 'vars', tr('catalog.save'), [
      PSpec('key', tr('catalog.keyToSaveUnder'), kind: PK.text, def: builtinTr('catalog.score')),
      _value,
    ], builtinTr('catalog.saveDataScore')),
    FSpec(
      'load_data',
      'vars',
      tr('catalog.load'),
      [
        PSpec('key', tr('catalog.savedKey'), kind: PK.text, def: builtinTr('catalog.score')),
        PSpec(
          'default',
          tr('catalog.fallbackIfNotSaved'),
          def: '0',
          label: tr('catalog.otherwise'),
          optional: true,
        ),
      ],
      builtinTr('catalog.loadDataScore'),
      returns: tr('catalog.savedValue'),
      saveAs: 'saved',
      statement: false,
    ),

    // Control
    FSpec('exit', 'control', tr('catalog.exitScript'), [], 'exit()'),
    FSpec('show', 'vars', tr('catalog.showOnPanel'), [
      PSpec('label', tr('catalog.labelEGScore'), kind: PK.text, def: builtinTr('catalog.kills')),
      PSpec('value', tr('catalog.variableOrNumber'), def: 'kills', optional: true),
    ], builtinTr('catalog.showKillsKills')),
    FSpec('run_script', 'control', tr('catalog.runScript'), [
      PSpec('name', tr('catalog.scriptNameFromTheList'), kind: PK.script, def: builtinTr('catalog.name')),
    ], builtinTr('catalog.runScriptName')),
    FSpec('use', 'control', tr('catalog.useFunctionsFrom'), [
      PSpec(
        'name',
        tr('catalog.scriptContainingSharedFunctions'),
        kind: PK.script,
        def: builtinTr('catalog.sharedCombat'),
      ),
    ], builtinTr('catalog.useSharedCombat')),
    FSpec('set_option', 'control', tr('catalog.set'), [
      PSpec(
        'name',
        tr('catalog.optionName'),
        kind: PK.choice,
        def: '"human"',
        options: {
          '"human"': tr('catalog.naturalMovementTrueFalse'),
          '"click_offset"': tr('catalog.clickOffsetInPixels'),
          '"time_jitter"': tr('catalog.waitJitterEG'),
          '"type_delay"': tr('catalog.typingDelayInMs'),
          '"type_method"': tr('catalog.typingModeAutoUnicodeOr'),
          '"action_delay"': tr('catalog.delayAfterActionsInMs'),
        },
      ),
      PSpec('value', tr('catalog.newValue'), def: 'true'),
    ], 'set_option("human", true)'),

    // Operators and numbers
    FSpec(
      'random',
      'ops',
      tr('catalog.randomFromTo'),
      [
        PSpec('a', tr('catalog.from'), kind: PK.number, def: '1'),
        PSpec('b', tr('catalog.to'), kind: PK.number, def: '10'),
      ],
      'random(1, 10)',
      returns: tr('catalog.decimalNumber'),
      saveAs: 'r',
      statement: false,
    ),
    FSpec(
      'random_int',
      'ops',
      tr('catalog.randomIntegerFromTo'),
      [
        PSpec('a', tr('catalog.from'), kind: PK.number, def: '1'),
        PSpec('b', tr('catalog.throughInclusive'), kind: PK.number, def: '10'),
      ],
      'random_int(1, 10)',
      returns: tr('catalog.integer'),
      saveAs: 'r',
      statement: false,
    ),
    FSpec(
      'chance',
      'ops',
      tr('catalog.withProbability'),
      [PSpec('p', tr('catalog.probabilityOr'), kind: PK.number, def: '30%')],
      'chance(30%)',
      condition: true,
      returns: tr('catalog.trueWithThisProbability'),
      saveAs: 'lucky',
      statement: false,
    ),
    FSpec(
      'pick',
      'ops',
      tr('catalog.pickFrom'),
      [PSpec('list', tr('catalog.arraySuchAs'), def: '[1, 2, 3]')],
      'pick([1, 2, 3])',
      returns: tr('catalog.randomItem'),
      saveAs: 'item',
      statement: false,
    ),
    FSpec(
      'len',
      'ops',
      tr('catalog.lengthOf'),
      [PSpec('x', tr('catalog.stringOrArray'), def: builtinTr('catalog.text'))],
      builtinTr('catalog.lenText'),
      returns: tr('catalog.number'),
      saveAs: 'n',
      statement: false,
    ),
    FSpec(
      'str',
      'ops',
      tr('catalog.convertToText'),
      [_value],
      'str(5)',
      returns: tr('catalog.string1875'),
      saveAs: 's',
      statement: false,
    ),
    FSpec(
      'int',
      'ops',
      tr('catalog.convertToInteger'),
      [_value],
      'int("5")',
      returns: tr('catalog.integer'),
      saveAs: 'n',
      statement: false,
    ),
    FSpec(
      'float',
      'ops',
      tr('catalog.convertToDecimal'),
      [_value],
      'float("1.5")',
      returns: tr('catalog.decimalNumber'),
      saveAs: 'n',
      statement: false,
    ),
    FSpec(
      'type_of',
      'ops',
      tr('catalog.typeOf'),
      [_value],
      'type_of(5)',
      returns: '"number", "string", "array"…',
      saveAs: 't',
      statement: false,
    ),
    FSpec(
      'keys',
      'ops',
      tr('catalog.keysOf'),
      [PSpec('o', tr('catalog.object'), def: '{a: 1}')],
      'keys({a: 1})',
      returns: tr('catalog.arrayOfKeys'),
      saveAs: 'k',
      statement: false,
    ),
    FSpec(
      'to_json',
      'ops',
      tr('catalog.encodeAsJson'),
      [_value],
      'to_json([1, 2])',
      returns: tr('catalog.jsonString'),
      saveAs: 'json',
      statement: false,
    ),
    FSpec(
      'from_json',
      'ops',
      tr('catalog.decodeJson'),
      [PSpec('s', tr('catalog.jsonString'), kind: PK.text, def: '"[1, 2]"')],
      'from_json("[1, 2]")',
      returns: tr('slot_render.value'),
      saveAs: 'data',
      statement: false,
    ),

    // System and files
    FSpec(
      'battery_level',
      'system',
      tr('catalog.batteryLevel'),
      [],
      'battery_level()',
      returns: tr('catalog.orNullWithoutBattery'),
      saveAs: 'battery',
      statement: false,
    ),
    FSpec(
      'is_charging',
      'system',
      tr('catalog.charging'),
      [],
      'is_charging()',
      condition: true,
      returns: 'true / false',
      saveAs: 'charging',
      statement: false,
    ),
    FSpec(
      'is_network_connected',
      'system',
      tr('catalog.networkConnected'),
      [],
      'is_network_connected()',
      condition: true,
      returns: 'true / false',
      saveAs: 'online',
      statement: false,
    ),
    FSpec(
      'cpu_usage',
      'system',
      tr('catalog.cpuUsage'),
      [
        PSpec(
          'process',
          tr('catalog.processNameEGGame'),
          kind: PK.process,
          def: '"notepad.exe"',
          optional: true,
        ),
      ],
      'cpu_usage()',
      named: ['interval'],
      returns: tr('catalog.percent'),
      saveAs: 'cpu',
      statement: false,
    ),
    FSpec(
      'ram_usage',
      'system',
      tr('catalog.memoryUsage'),
      [
        PSpec(
          'process',
          tr('catalog.processMemoryInMbOr'),
          kind: PK.process,
          def: '"notepad.exe"',
          optional: true,
        ),
      ],
      'ram_usage()',
      returns: tr('catalog.percentOrMb'),
      saveAs: 'ram',
      statement: false,
    ),
    FSpec(
      'ram_info',
      'system',
      tr('catalog.systemMemory'),
      [],
      'ram_info()',
      returns: tr('catalog.totalFreeUsedInMb'),
      saveAs: 'mem',
      statement: false,
    ),
    FSpec('system_power', 'system', tr('catalog.power'), [
      PSpec(
        'action',
        tr('catalog.action'),
        kind: PK.choice,
        def: '"lock"',
        options: {
          '"lock"': tr('catalog.lock'),
          '"sleep"': tr('catalog.sleep'),
          '"hibernate"': tr('catalog.hibernate'),
          '"shutdown"': tr('catalog.shutDown'),
          '"restart"': tr('catalog.restart'),
          '"logoff"': tr('catalog.signOut'),
        },
      ),
    ], 'system_power("lock")'),
    FSpec(
      'get_clipboard',
      'system',
      tr('catalog.clipboardText'),
      [],
      'get_clipboard()',
      returns: tr('catalog.string1875'),
      saveAs: 'clip',
      statement: false,
    ),
    FSpec('set_clipboard', 'system', tr('catalog.copyToClipboard'), [
      PSpec('text', _hText, kind: PK.text, def: builtinTr('catalog.text')),
    ], builtinTr('catalog.setClipboardText')),
    FSpec(
      'read_file',
      'system',
      tr('catalog.readFile'),
      [PSpec('path', tr('catalog.fileNameInFilesOr'), kind: PK.text, def: '"a.txt"')],
      'read_file("a.txt")',
      returns: tr('catalog.fileContents'),
      saveAs: 'text',
      statement: false,
    ),
    FSpec('write_file', 'system', tr('catalog.writeToText'), [
      PSpec('path', tr('catalog.fileNameInFilesOr'), kind: PK.text, def: '"a.txt"'),
      PSpec('text', _hText, kind: PK.text, def: builtinTr('catalog.text')),
    ], builtinTr('catalog.writeFileATxtText')),
    FSpec('append_file', 'system', tr('catalog.appendToText'), [
      PSpec('path', tr('catalog.fileNameInFilesOr'), kind: PK.text, def: '"a.txt"'),
      PSpec('text', _hText, kind: PK.text, def: builtinTr('catalog.text')),
    ], builtinTr('catalog.appendFileATxtText')),
    FSpec(
      'file_exists',
      'system',
      tr('catalog.fileExists'),
      [PSpec('path', tr('catalog.fileNameInFilesOr'), kind: PK.text, def: '"a.txt"')],
      'file_exists("a.txt")',
      condition: true,
      returns: 'true / false',
      saveAs: 'exists',
      statement: false,
    ),
    FSpec(
      'read_json',
      'system',
      tr('catalog.readFromJsonKeyOr'),
      [
        _jsonPath,
        PSpec('key', tr('catalog.keyOrNestedPathSuch'), kind: PK.text, def: '"prompt"'),
        PSpec('default', tr('catalog.defaultForMissingFileOr'), def: 'null'),
      ],
      builtinTr('catalog.readJsonTaskJsonPrompt'),
      returns: tr('catalog.valueFromFile'),
      saveAs: 'value',
      statement: false,
    ),
    FSpec('write_json', 'system', tr('catalog.writeToJsonKey'), [
      _jsonPath,
      PSpec('key', tr('catalog.nestedPathsLikeAB'), kind: PK.text, def: '"done"'),
      PSpec('value', tr('slot_render.value'), def: 'true'),
    ], builtinTr('catalog.writeJsonTaskJsonDone')),
    FSpec(
      'wait_file',
      'wait',
      tr('catalog.waitForChangesTo'),
      [_jsonPath],
      builtinTr('catalog.waitFileTaskJson'),
      named: ['key', 'value', 'timeout', 'interval'],
      condition: true,
      returns: tr('catalog.trueOnSuccessFalseOn'),
    ),
    FSpec(
      'clip_history',
      'system',
      tr('catalog.clipboardHistory'),
      [],
      'clip_history()',
      returns: tr('catalog.listOfClipboardEntries'),
      saveAs: 'clips',
      statement: false,
    ),
    FSpec('paste_clip', 'system', tr('catalog.pasteHistoryItem'), [
      PSpec('n', tr('catalog.isTheNewestEntry'), kind: PK.number, def: '1'),
    ], 'paste_clip(1)'),
    FSpec('copy_clip', 'system', tr('catalog.copyHistoryItemToClipboard'), [
      PSpec('n', tr('catalog.isTheNewestEntry'), kind: PK.number, def: '1'),
    ], 'copy_clip(1)'),
    FSpec('clip_add', 'system', tr('catalog.queueText'), [
      PSpec('text', tr('catalog.textToPasteLater'), kind: PK.text, def: builtinTr('catalog.text')),
    ], builtinTr('catalog.clipAddText')),
    FSpec('clip_add_file', 'system', tr('catalog.queueFile'), [
      PSpec('path', tr('catalog.nameInFilesOrFull'), kind: PK.text, def: builtinTr('catalog.snapshotPng')),
    ], builtinTr('catalog.clipAddFileSnapshotPng')),
    FSpec(
      'paste_next',
      'system',
      tr('catalog.pasteNextItem'),
      [],
      'paste_next()',
      condition: true,
      returns: tr('catalog.trueIfPastedFalseIf'),
      saveAs: 'pasted',
    ),
    FSpec('paste_all', 'system', tr('catalog.pasteEntireQueue'), [], 'paste_all()', named: ['separator']),
    FSpec(
      'clip_count',
      'system',
      tr('catalog.queueSize'),
      [],
      'clip_count()',
      returns: tr('catalog.number'),
      saveAs: 'left',
      statement: false,
    ),
    FSpec('clip_clear', 'system', tr('catalog.clearQueue'), [], 'clip_clear()'),
    FSpec('export_vars', 'system', tr('catalog.exportVariablesTo'), [
      PSpec('path', tr('catalog.fileNameInFilesOr'), kind: PK.text, def: builtinTr('catalog.stateJson')),
    ], builtinTr('catalog.exportVarsStateJson')),
  ],
);

PSpec get _jsonPath =>
    PSpec('path', tr('catalog.jsonFileInFilesOr'), kind: PK.text, def: builtinTr('catalog.taskJson'));

Map<String, FSpec> get _byName => L10n.memo('_byName', () => {for (final f in functionSpecs) f.name: f});

final _camelHump = RegExp('[A-Z]');

/// Spec of a built-in function; camelCase names are understood too.
FSpec? specFor(String name) =>
    _byName[name] ?? _byName[name.replaceAllMapped(_camelHump, (m) => '_${m[0]!.toLowerCase()}')];

// -------------------------------------------------------------- statements

/// Explanations of the block kinds that are not function calls.
Map<String, String> get kindHints => L10n.memo(
  'kindHints',
  () => <String, String>{
    BK.ifs: tr('catalog.runTheEnclosedBlocksWhen'),
    BK.repeat: tr('catalog.repeatTheEnclosedBlocksA'),
    BK.withWin: tr('catalog.useThisWindowForPositions'),
    BK.whiles: tr('catalog.repeatWhileTheConditionHolds'),
    BK.doWhile: tr('catalog.runOnceThenRepeatWhile'),
    BK.forIn: tr('catalog.loopOverARangeOr'),
    BK.forC: tr('catalog.loopWithInitializationConditionAnd'),
    BK.func: tr('catalog.defineAReusableFunction'),
    BK.ret: tr('catalog.exitTheFunctionWithAn'),
    BK.brk: tr('catalog.exitTheLoop'),
    BK.cont: tr('catalog.skipToTheNextIteration'),
    BK.thr: tr('catalog.raiseAnError'),
    BK.tryc: tr('catalog.catchErrorsAndOptionallyRun'),
    BK.sw: tr('catalog.selectABranchByValue'),
    BK.let: tr('catalog.createAVariableWithAn'),
    BK.set: tr('catalog.assignOrUpdateAVariable'),
    BK.comment: tr('catalog.aCommentBeginsWithAnd'),
    BK.code: tr('catalog.enterRawCodeRecognizedCommands'),
  },
);

/// A block in the palette.
class PaletteItem {
  final String cat;
  final String code;

  /// A value (goes into slots); otherwise a statement.
  final bool value;

  /// Search words besides the label (code is searched too).
  final String words;
  const PaletteItem(this.cat, this.code, {this.value = false, this.words = ''});
}

List<PaletteItem> get _controlItems => L10n.memo(
  '_controlItems',
  () => <PaletteItem>[
    PaletteItem('control', 'repeat (10) {\n}', words: tr('catalog.repeatLoopTimes')),
    PaletteItem('control', 'repeat {\n}', words: tr('catalog.foreverInfiniteLoop')),
    PaletteItem('control', 'if (true) {\n}', words: tr('catalog.ifCondition')),
    PaletteItem('control', 'if (true) {\n} else {\n}', words: tr('catalog.ifElseCondition')),
    PaletteItem('control', 'while (true) {\n}', words: tr('catalog.whileLoop')),
    PaletteItem('control', 'for (i in 1..10) {\n}', words: tr('catalog.forEachCounterLoop')),
    PaletteItem('control', 'break', words: tr('catalog.exitBreakLoop')),
    PaletteItem('control', 'continue', words: tr('hints.continue')),
    PaletteItem('control', 'function my_action() {\n}', words: tr('catalog.functionCommand')),
    PaletteItem('control', 'return', words: tr('catalog.returnExitFunction')),
    PaletteItem('control', 'try {\n} catch (e) {\n    log(e)\n}', words: tr('catalog.errorCatch')),
  ],
);

List<PaletteItem> get _varItems => L10n.memo(
  '_varItems',
  () => <PaletteItem>[
    PaletteItem('vars', 'let count = 0', words: tr('catalog.createVariable')),
    PaletteItem('vars', 'count = count + 1', words: tr('catalog.setChangeVariable')),
    PaletteItem('vars', 'count += 1', words: tr('catalog.increaseAdd')),
    PaletteItem('vars', 'count', value: true, words: tr('catalog.variableValue')),
    PaletteItem('vars', builtinTr('catalog.text'), value: true, words: tr('catalog.stringText')),
    PaletteItem('vars', '10', value: true, words: tr('catalog.number')),
    PaletteItem('vars', 'true', value: true, words: tr('catalog.yesNoTrueFalseBoolean')),
  ],
);

List<PaletteItem> get _opItems => L10n.memo(
  '_opItems',
  () => <PaletteItem>[
    PaletteItem('ops', '1 == 1', value: true, words: tr('catalog.equalsCompare')),
    PaletteItem('ops', '1 != 2', value: true, words: tr('catalog.notEqualCompare')),
    PaletteItem('ops', '2 > 1', value: true, words: tr('catalog.greaterThanCompare')),
    PaletteItem('ops', '1 < 2', value: true, words: tr('catalog.lessThanCompare')),
    PaletteItem('ops', 'true && true', value: true, words: tr('catalog.andBothConditions')),
    PaletteItem('ops', 'true || false', value: true, words: tr('catalog.orEitherCondition')),
    PaletteItem('ops', '!true', value: true, words: tr('catalog.notNegate')),
    PaletteItem('ops', '1 + 1', value: true, words: tr('catalog.plusAdd')),
    PaletteItem('ops', '5 - 1', value: true, words: tr('catalog.minusSubtract')),
    PaletteItem('ops', '2 * 3', value: true, words: tr('block_render.multiply')),
    PaletteItem('ops', '6 / 2', value: true, words: tr('block_render.divide')),
    PaletteItem('ops', '7 % 2', value: true, words: tr('block_render.remainder')),
  ],
);

List<PaletteItem> get _windowItems => L10n.memo(
  '_windowItems',
  () => <PaletteItem>[
    PaletteItem('windows', builtinTr('catalog.withWindowNotepad'), words: tr('catalog.inWindowBind')),
  ],
);

List<PaletteItem> get _otherItems => L10n.memo(
  '_otherItems',
  () => <PaletteItem>[PaletteItem('other', builtinTr('catalog.comment'), words: tr('catalog.noteComment'))],
);

/// All palette items of a category; [functions] are the script's own
/// functions (name → parameters).
List<PaletteItem> paletteFor(String cat, {Map<String, List<String>> functions = const {}}) {
  final fixed = switch (cat) {
    'control' => _controlItems,
    'vars' => _varItems,
    'ops' => _opItems,
    'other' => _otherItems,
    'windows' => _windowItems,
    _ => const <PaletteItem>[],
  };
  return [
    if (cat != 'vars' && cat != 'ops') ...fixed,
    if (cat == 'vars') ..._varItems.where((i) => !i.value),
    for (final f in functionSpecs)
      if (f.cat == cat && f.statement) PaletteItem(cat, f.example, words: f.label),
    if (cat == 'vars') ..._varItems.where((i) => i.value),
    if (cat == 'ops') ...fixed,
    for (final f in functionSpecs)
      if (f.cat == cat && !f.statement) PaletteItem(cat, f.example, value: true, words: f.label),
    if (cat == 'funcs')
      for (final e in functions.entries)
        PaletteItem(cat, '${e.key}(${e.value.map((_) => '0').join(', ')})', words: e.key),
  ];
}

/// Functions declared in the blocks: name → parameters.
Map<String, List<String>> userFunctions(BlockDoc doc) => {
  for (final n in doc.all)
    if (n.kind == BK.func && n.text.isNotEmpty)
      n.text: [
        for (final p in n.extra.split(','))
          if (p.trim().isNotEmpty) p.trim(),
      ],
};

/// Names of variables, loop variables and parameters used in the blocks.
List<String> variableNames(BlockDoc doc) {
  final out = <String>{};
  for (final n in doc.all) {
    if (n.kind == BK.let || n.kind == BK.forIn) out.add(n.text);
    if (n.kind == BK.tryc && n.text.isNotEmpty) out.add(n.text);
    if (n.kind == BK.func) {
      out.addAll(n.extra.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty));
    }
  }
  return out.toList()..sort();
}
