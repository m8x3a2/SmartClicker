// Templates of the "New script" dialog: ready scripts with fields to fill.
// Names, descriptions and field labels are in app/l10n/catalog_templates.dart.

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// What a template parameter holds; the form picks the field by it.
enum ParamKind { text, number, point, region, image, key, color }

class TemplateParam {
  final String id;

  /// Texts of the field: `textKey.label` and `textKey.help` in the catalog.
  final String textKey;
  final ParamKind kind;
  final String initial;
  const TemplateParam(this.id, this.textKey, this.kind, this.initial);

  String get label => tr('$textKey.label');

  /// Shown under the field ('' — nothing).
  String get help => L10n.has('$textKey.help') ? tr('$textKey.help') : '';
}

/// A ready-made script with a few blanks to fill in.
class ScriptTemplate {
  final String id;
  final IconData icon;
  final List<TemplateParam> params;
  final String Function(Map<String, String> v) _build;
  const ScriptTemplate(this.id, this.icon, this.params, this._build);

  String get title => tr('template.$id.title');
  String get subtitle => tr('template.$id.subtitle');
  String get description => tr('template.$id.description');

  Map<String, String> get defaults => {for (final p in params) p.id: p.initial};

  /// Code of the script for the values [v] (missing ones are the defaults).
  String build(Map<String, String> v) => _build({...defaults, ...v.map((k, s) => MapEntry(k, s.trim()))});

  /// Problems of the values: parameter id -> message.
  Map<String, String> validate(Map<String, String> v) {
    final out = <String, String>{};
    for (final p in params) {
      final s = (v[p.id] ?? p.initial).trim();
      if (s.isEmpty) {
        out[p.id] = tr('template.error.empty');
      } else if (p.kind == ParamKind.number &&
          (num.tryParse(s.replaceAll(',', '.')) == null || num.parse(s.replaceAll(',', '.')) < 0)) {
        out[p.id] = tr('template.error.number');
      } else if (p.kind == ParamKind.color && !RegExp(r'^#?[0-9A-Fa-f]{6}$').hasMatch(s)) {
        out[p.id] = tr('template.error.color');
      }
    }
    return out;
  }
}

/// A string literal of the language.
String q(String s) => '"${s.replaceAll('\\', '\\\\').replaceAll('"', '\\"')}"';

String _num(String s) => s.replaceAll(',', '.');

String _color(String s) => s.startsWith('#') ? s.toUpperCase() : '#${s.toUpperCase()}';

String _header(String title, String text) => builtinTr('script_templates.stopWithTheStopKey', {
  'arg0': title,
  'arg1': text.split('\n').map((l) => '// $l').join('\n'),
});

const _point = TemplateParam('point', 'param.point', ParamKind.point, '50%, 50%');
const _region = TemplateParam('region', 'param.region', ParamKind.region, '40%, 5%, 20%, 6%');

TemplateParam _image(String initial) => TemplateParam('image', 'param.image', ParamKind.image, initial);

List<ScriptTemplate> get scriptTemplates => L10n.memo(
  'scriptTemplates',
  () => <ScriptTemplate>[
    ScriptTemplate(
      'empty',
      Icons.note_outlined,
      const [],
      (v) => builtinTr('script_templates.newScriptWaitSClick'),
    ),
    ScriptTemplate(
      'clicker',
      Icons.ads_click,
      const [
        _point,
        TemplateParam('pause', 'param.clicker.pause', ParamKind.number, '1000'),
        TemplateParam('count', 'param.clicker.count', ParamKind.number, '0'),
      ],
      (v) {
        final count = num.parse(_num(v['count']!)).round();
        return '${_header(builtinTr('script_templates.autoClicker'), builtinTr('script_templates.clickAtEveryMs', {'arg0': v['point'], 'arg1': v['pause']}))}\n'
            'use_screen()\n'
            '${count > 0 ? 'repeat ($count) {' : builtinTr('script_templates.repeatForever')}\n'
            '    click(${v['point']})\n'
            '    wait(${_num(v['pause']!)})\n'
            '}\n';
      },
    ),
    ScriptTemplate(
      'afk',
      Icons.keyboard_outlined,
      const [
        TemplateParam('key', 'param.afk.key', ParamKind.key, 'space'),
        TemplateParam('min', 'param.afk.min', ParamKind.number, '30'),
        TemplateParam('max', 'param.afk.max', ParamKind.number, '90'),
      ],
      (v) => builtinTr('script_templates.repeatKeyLogPressedWait', {
        'arg0': _header(
          builtinTr('script_templates.pressAKey'),
          builtinTr('script_templates.pressEveryToSeconds', {
            'arg0': v['key'],
            'arg1': v['min'],
            'arg2': v['max'],
          }),
        ),
        'arg1': q(v['key']!),
        'arg2': q(v['key']!),
        'arg3': _num(v['min']!),
        'arg4': _num(v['max']!),
      }),
    ),
    ScriptTemplate(
      'watch_area',
      Icons.visibility_outlined,
      [
        _region,
        TemplateParam('when', 'param.watch_area.when', ParamKind.text, builtinTr('script_templates.changed')),
        TemplateParam('every', 'param.watch_area.every', ParamKind.number, '5'),
        TemplateParam('pause', 'param.watch_area.pause', ParamKind.number, '0'),
        _point,
      ],
      (v) {
        final every = (num.parse(_num(v['every']!)) * 1000).round().clamp(100, 86400000);
        final pause = (num.parse(_num(v['pause']!)) * 60000).round();
        return builtinTr('script_templates.useScreenWatchALog', {
          'arg0': _header(
            builtinTr('script_templates.watchARegion'),
            builtinTr('script_templates.whenRegionMatchesClickAt', {
              'arg0': v['region'],
              'arg1': v['when'],
              'arg2': v['point'],
            }),
          ),
          'arg1': v['region'],
          'arg2': v['point'],
          'arg3': q(v['when']!),
          'arg4': every,
          'arg5': pause > 0 ? ', pause: $pause' : '',
        });
      },
    ),
    ScriptTemplate(
      'wait_click',
      Icons.touch_app_outlined,
      [
        _image(builtinTr('script_templates.button')),
        const TemplateParam('timeout', 'param.wait_click.timeout', ParamKind.number, '120'),
      ],
      (v) => builtinTr('script_templates.ifClickImageTimeoutS', {
        'arg0': _header(
          builtinTr('script_templates.waitForAButtonAnd'),
          builtinTr('script_templates.waitUpToSFor', {'arg0': v['image'], 'arg1': v['timeout']}),
        ),
        'arg1': q(v['image']!),
        'arg2': _num(v['timeout']!),
        'arg3': q(v['image']!),
        'arg4': q(v['image']!),
      }),
    ),
    ScriptTemplate(
      'keep_clicking',
      Icons.visibility_outlined,
      [
        _image(builtinTr('script_templates.button')),
        const TemplateParam('pause', 'param.keep_clicking.pause', ParamKind.number, '1000'),
      ],
      (v) => builtinTr('script_templates.repeatIfClickImageLog', {
        'arg0': _header(
          builtinTr('script_templates.clickAButtonWhenIt'),
          builtinTr('script_templates.watchForAndClickIt', {'arg0': v['image']}),
        ),
        'arg1': q(v['image']!),
        'arg2': q(v['image']!),
        'arg3': _num(v['pause']!),
      }),
    ),
    ScriptTemplate(
      'reward',
      Icons.redeem_outlined,
      [
        _image(builtinTr('script_templates.collect')),
        const TemplateParam('minutes', 'param.reward.minutes', ParamKind.number, '30'),
      ],
      (v) => builtinTr('script_templates.repeatIfClickImageTimeout', {
        'arg0': _header(
          builtinTr('script_templates.collectAReward'),
          builtinTr('script_templates.clickEveryMin', {'arg0': v['minutes'], 'arg1': v['image']}),
        ),
        'arg1': q(v['image']!),
        'arg2': _num(v['minutes']!),
      }),
    ),
    ScriptTemplate(
      'while_visible',
      Icons.repeat,
      [
        _image(builtinTr('script_templates.item')),
        const TemplateParam('pause', 'param.while_visible.pause', ParamKind.number, '500'),
      ],
      (v) => builtinTr('script_templates.countWhileClickImageCount', {
        'arg0': _header(
          builtinTr('script_templates.clickWhileVisible'),
          builtinTr('script_templates.clickWhileItIsOn', {'arg0': v['image']}),
        ),
        'arg1': q(v['image']!),
        'arg2': _num(v['pause']!),
      }),
    ),
    ScriptTemplate(
      'wait_text',
      Icons.text_fields,
      [
        _region,
        TemplateParam('text', 'param.wait_text.text', ParamKind.text, builtinTr('script_templates.ready')),
        TemplateParam('timeout', 'param.wait_text.timeout', ParamKind.number, '10'),
        _point,
      ],
      (v) => builtinTr('script_templates.ifWaitTextTimeoutM', {
        'arg0': _header(
          builtinTr('script_templates.waitForTextAndClick'),
          builtinTr('script_templates.waitForAndClickAt', {'arg0': v['text'], 'arg1': v['point']}),
        ),
        'arg1': v['region'],
        'arg2': q(v['text']!),
        'arg3': _num(v['timeout']!),
        'arg4': v['point'],
      }),
    ),
    ScriptTemplate(
      'pixel',
      Icons.colorize_outlined,
      const [
        _point,
        TemplateParam('color', 'param.pixel.color', ParamKind.color, '#00FF00'),
        TemplateParam('key', 'param.pixel.key', ParamKind.key, 'space'),
      ],
      (v) => builtinTr('script_templates.repeatIfWaitPixelTimeout', {
        'arg0': _header(
          builtinTr('script_templates.waitForAColorAnd'),
          builtinTr('script_templates.whenTurnsPress', {
            'arg0': v['point'],
            'arg1': _color(v['color']!),
            'arg2': v['key'],
          }),
        ),
        'arg1': v['point'],
        'arg2': q(_color(v['color']!)),
        'arg3': q(v['key']!),
        'arg4': q(v['key']!),
        'arg5': v['point'],
        'arg6': q(_color(v['color']!)),
      }),
    ),
    ScriptTemplate(
      'number',
      Icons.trending_up,
      [
        _region,
        const TemplateParam('limit', 'param.number.limit', ParamKind.number, '1000'),
        _image(builtinTr('script_templates.collect')),
      ],
      (v) => builtinTr('script_templates.repeatNReadNumberIf', {
        'arg0': _header(
          builtinTr('script_templates.repeatUntilTheNumberReaches', {'arg0': v['limit']}),
          builtinTr('script_templates.readTheNumberIn', {'arg0': v['region']}),
        ),
        'arg1': v['region'],
        'arg2': _num(v['limit']!),
        'arg3': q(v['image']!),
      }),
    ),
    ScriptTemplate(
      'repeat',
      Icons.loop,
      const [
        TemplateParam('count', 'param.repeat.count', ParamKind.number, '10'),
        TemplateParam('pause', 'param.repeat.pause', ParamKind.number, '2'),
      ],
      (v) => builtinTr('script_templates.repeatAddYourActionsHere', {
        'arg0': _header(
          builtinTr('script_templates.repeatActions'),
          builtinTr('script_templates.repeatTimes', {'arg0': v['count']}),
        ),
        'arg1': num.parse(_num(v['count']!)).round(),
        'arg2': _num(v['pause']!),
      }),
    ),
    ScriptTemplate(
      'ai_message',
      Icons.smart_toy_outlined,
      [
        TemplateParam('window', 'param.ai_message.window', ParamKind.text, 'chrome.exe'),
        TemplateParam('point', 'param.ai_message.point', ParamKind.point, '50%, 92%'),
        TemplateParam(
          'file',
          'param.ai_message.file',
          ParamKind.text,
          builtinTr('script_templates.taskJson'),
        ),
        TemplateParam('send', 'param.ai_message.send', ParamKind.key, 'enter'),
      ],
      (v) => builtinTr('script_templates.repeatWaitFileKeyReady', {
        'arg0': _header(
          builtinTr('script_templates.messageFromAFile'),
          builtinTr('script_templates.waitForATaskIn', {'arg0': v['file'], 'arg1': v['window']}),
        ),
        'arg1': q(v['file']!),
        'arg2': q(v['file']!),
        'arg3': q(v['window']!),
        'arg4': v['point'],
        'arg5': q(v['send']!),
        'arg6': q(v['file']!),
        'arg7': q(v['file']!),
      }),
    ),
    ScriptTemplate('library', Icons.extension_outlined, const [
      TemplateParam('key', 'param.library.key', ParamKind.key, '1'),
    ], (v) => builtinTr('script_templates.loadThisLibraryWithUse', {'arg0': q(v['key']!)})),
  ],
);
