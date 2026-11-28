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
  String build(Map<String, String> v) =>
      _build({...defaults, ...v.map((k, s) => MapEntry(k, s.trim()))});

  /// Problems of the values: parameter id -> message.
  Map<String, String> validate(Map<String, String> v) {
    final out = <String, String>{};
    for (final p in params) {
      final s = (v[p.id] ?? p.initial).trim();
      if (s.isEmpty) {
        out[p.id] = tr('template.error.empty');
      } else if (p.kind == ParamKind.number &&
          (num.tryParse(s.replaceAll(',', '.')) == null ||
              num.parse(s.replaceAll(',', '.')) < 0)) {
        out[p.id] = tr('template.error.number');
      } else if (p.kind == ParamKind.color &&
          !RegExp(r'^#?[0-9A-Fa-f]{6}$').hasMatch(s)) {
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

String _header(String title, String text) =>
    '// $title\n${text.split('\n').map((l) => '// $l').join('\n')}\n'
    '// Остановить — клавиша стопа (по умолчанию F12).\n';

const _point = TemplateParam('point', 'param.point', ParamKind.point, '50%, 50%');
const _region = TemplateParam('region', 'param.region', ParamKind.region, '40%, 5%, 20%, 6%');

TemplateParam _image(String initial) => TemplateParam('image', 'param.image', ParamKind.image, initial);

final scriptTemplates = <ScriptTemplate>[
  ScriptTemplate(
    'empty',
    Icons.note_outlined,
    const [],
    (v) => '// Новый скрипт\n\nwait(1s)\nclick(50%, 50%)\n',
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
      return '${_header('Автокликер', 'Клик в ${v['point']} каждые ${v['pause']} мс.')}\n'
          'use_screen()\n'
          '${count > 0 ? 'repeat ($count) {' : 'repeat {          // без конца'}\n'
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
    (v) => '${_header('Нажимать клавишу', 'Нажимает ${v['key']} раз в ${v['min']}–${v['max']} с.')}\n'
        'repeat {\n'
        '    key(${q(v['key']!)})\n'
        '    log("нажал", ${q(v['key']!)})\n'
        '    wait(random(${_num(v['min']!)}, ${_num(v['max']!)}) * 1000)\n'
        '}\n',
  ),
  ScriptTemplate(
    'watch_area',
    Icons.visibility_outlined,
    const [
      _region,
      TemplateParam('when', 'param.watch_area.when', ParamKind.text, 'изменилась'),
      TemplateParam('every', 'param.watch_area.every', ParamKind.number, '5'),
      TemplateParam('pause', 'param.watch_area.pause', ParamKind.number, '0'),
      _point,
    ],
    (v) {
      final every = (num.parse(_num(v['every']!)) * 1000).round().clamp(100, 86400000);
      final pause = (num.parse(_num(v['pause']!)) * 60000).round();
      return '${_header('Следить за областью', 'Область ${v['region']}: когда «${v['when']}» — клик в ${v['point']}.')}\n'
          'use_screen()\n'
          'watch(${v['region']}, (a) => {\n'
          '    log("сработало, цвет области", a.color)\n'
          '    click(${v['point']})          // что сделать — можно дописать здесь\n'
          '}, when: ${q(v['when']!)}, every: $every${pause > 0 ? ', pause: $pause' : ''})\n'
          '\n'
          'while (true) { wait(1s) }   // основной код ждёт, watch работает сам\n';
    },
  ),
  ScriptTemplate(
    'wait_click',
    Icons.touch_app_outlined,
    [
      _image('кнопка'),
      const TemplateParam('timeout', 'param.wait_click.timeout', ParamKind.number, '120'),
    ],
    (v) => '${_header('Дождаться кнопки и нажать', 'Ждёт «${v['image']}» до ${v['timeout']} с и нажимает.')}\n'
        'if (click_image(${q(v['image']!)}, timeout: ${_num(v['timeout']!)}s)) {\n'
        '    log("нажал", ${q(v['image']!)})\n'
        '} else {\n'
        '    log("так и не появилась:", ${q(v['image']!)})\n'
        '}\n',
  ),
  ScriptTemplate(
    'keep_clicking',
    Icons.visibility_outlined,
    [
      _image('кнопка'),
      const TemplateParam('pause', 'param.keep_clicking.pause', ParamKind.number, '1000'),
    ],
    (v) => '${_header('Нажимать кнопку, когда появится', 'Следит за «${v['image']}» и нажимает её.')}\n'
        'repeat {\n'
        '    if (click_image(${q(v['image']!)})) {\n'
        '        log("нажал", ${q(v['image']!)})\n'
        '        wait(2s)          // дать окну закрыться\n'
        '    }\n'
        '    wait(${_num(v['pause']!)})\n'
        '}\n',
  ),
  ScriptTemplate(
    'reward',
    Icons.redeem_outlined,
    [
      _image('собрать'),
      const TemplateParam('minutes', 'param.reward.minutes', ParamKind.number, '30'),
    ],
    (v) => '${_header('Собирать награду', 'Раз в ${v['minutes']} мин нажимает «${v['image']}».')}\n'
        'repeat {\n'
        '    if (click_image(${q(v['image']!)}, timeout: 10s)) {\n'
        '        log("награда собрана")\n'
        '    } else {\n'
        '        log("награды пока нет")\n'
        '    }\n'
        '    wait(${_num(v['minutes']!)}m)\n'
        '}\n',
  ),
  ScriptTemplate(
    'while_visible',
    Icons.repeat,
    [
      _image('предмет'),
      const TemplateParam('pause', 'param.while_visible.pause', ParamKind.number, '500'),
    ],
    (v) => '${_header('Кликать, пока видна картинка', 'Нажимает «${v['image']}», пока она на экране.')}\n'
        'count = 0\n'
        'while (click_image(${q(v['image']!)})) {\n'
        '    count++\n'
        '    wait(${_num(v['pause']!)})\n'
        '}\n'
        'log("картинка пропала, нажатий:", count)\n',
  ),
  ScriptTemplate(
    'wait_text',
    Icons.text_fields,
    const [
      _region,
      TemplateParam('text', 'param.wait_text.text', ParamKind.text, 'Готово'),
      TemplateParam('timeout', 'param.wait_text.timeout', ParamKind.number, '10'),
      _point,
    ],
    (v) => '${_header('Дождаться надписи и нажать', 'Ждёт «${v['text']}» и нажимает в ${v['point']}.')}\n'
        'if (wait_text(${v['region']}, ${q(v['text']!)}, timeout: ${_num(v['timeout']!)}m)) {\n'
        '    click(${v['point']})\n'
        '    log("надпись появилась — нажал")\n'
        '} else {\n'
        '    log("надпись так и не появилась")\n'
        '}\n',
  ),
  ScriptTemplate(
    'pixel',
    Icons.colorize_outlined,
    const [
      _point,
      TemplateParam('color', 'param.pixel.color', ParamKind.color, '#00FF00'),
      TemplateParam('key', 'param.pixel.key', ParamKind.key, 'space'),
    ],
    (v) => '${_header('Ждать цвет и нажать клавишу', 'Когда ${v['point']} станет ${_color(v['color']!)}, нажимает ${v['key']}.')}\n'
        'repeat {\n'
        '    if (wait_pixel(${v['point']}, ${q(_color(v['color']!))}, timeout: 1h)) {\n'
        '        key(${q(v['key']!)})\n'
        '        log("цвет появился — нажал", ${q(v['key']!)})\n'
        '        // ждём, пока цвет уйдёт, чтобы не нажимать много раз подряд\n'
        '        while (pixel_is(${v['point']}, ${q(_color(v['color']!))})) {\n'
        '            wait(200)\n'
        '        }\n'
        '    }\n'
        '}\n',
  ),
  ScriptTemplate(
    'number',
    Icons.trending_up,
    [
      _region,
      const TemplateParam('limit', 'param.number.limit', ParamKind.number, '1000'),
      _image('собрать'),
    ],
    (v) => '${_header('Фармить, пока число меньше ${v['limit']}', 'Число читается в области ${v['region']}.')}\n'
        'repeat {\n'
        '    n = read_number(${v['region']})\n'
        '    if (n == null) {\n'
        '        log("число не прочиталось — проверьте область")\n'
        '    } else if (n >= ${_num(v['limit']!)}) {\n'
        '        log("готово, набрано", n)\n'
        '        break\n'
        '    } else {\n'
        '        click_image(${q(v['image']!)}, timeout: 30s)\n'
        '    }\n'
        '    wait(2s)\n'
        '}\n',
  ),
  ScriptTemplate(
    'repeat',
    Icons.loop,
    const [
      TemplateParam('count', 'param.repeat.count', ParamKind.number, '10'),
      TemplateParam('pause', 'param.repeat.pause', ParamKind.number, '2'),
    ],
    (v) => '${_header('Повторить действия', 'Повторяет действия ${v['count']} раз.')}\n'
        'repeat (${num.parse(_num(v['count']!)).round()}) {\n'
        '    // ↓ сюда — ваши действия\n'
        '    click(50%, 50%)\n'
        '    wait(${_num(v['pause']!)}s)\n'
        '}\n'
        'log("готово")\n',
  ),
  ScriptTemplate(
    'ai_message',
    Icons.smart_toy_outlined,
    const [
      TemplateParam('window', 'param.ai_message.window', ParamKind.text, 'chrome.exe'),
      TemplateParam('point', 'param.ai_message.point', ParamKind.point, '50%, 92%'),
      TemplateParam('file', 'param.ai_message.file', ParamKind.text, 'задание.json'),
      TemplateParam('send', 'param.ai_message.send', ParamKind.key, 'enter'),
    ],
    (v) => '${_header('Сообщение из файла', 'Ждёт задание в ${v['file']}, вставляет текст в ${v['window']} и отправляет.\n'
            'Файл: {"prompt": "текст", "time": "05:00", "ready": true}; time — необязательно.')}\n'
        'repeat {\n'
        '    wait_file(${q(v['file']!)}, key: "ready", value: true)\n'
        '    let task = read_json(${q(v['file']!)})\n'
        '    if (task.time) { wait_until(task.time) }\n'
        '    with_window(${q(v['window']!)}) {\n'
        '        click(${v['point']})\n'
        '        paste(task.prompt)\n'
        '        wait(300)\n'
        '        key(${q(v['send']!)})\n'
        '    }\n'
        '    write_json(${q(v['file']!)}, "ready", false)\n'
        '    write_json(${q(v['file']!)}, "sent", date() + " " + time())\n'
        '    log("отправлено:", task.prompt)\n'
        '}\n',
  ),
  ScriptTemplate(
    'library',
    Icons.extension_outlined,
    const [
      TemplateParam('key', 'param.library.key', ParamKind.key, '1'),
    ],
    (v) => '// Библиотека функций. В другом скрипте подключите её строкой:\n'
        '//     use("имя этого скрипта")\n'
        '// и вызывайте функции как свои: attack(500, 400), heal()\n'
        '\n'
        'let attacks = 0   // общая для функций этого скрипта, снаружи не видна\n'
        '\n'
        'function attack(x, y) {\n'
        '    click(x, y)\n'
        '    key(${q(v['key']!)})\n'
        '    attacks++\n'
        '}\n'
        '\n'
        'function heal() {\n'
        '    // пример: красная полоска здоровья у левого края — выпить зелье\n'
        '    if (pixel_is(5%, 95%, "#B00000", 40)) { key("q") }\n'
        '}\n'
        '\n'
        'function attack_count() { return attacks }\n'
        '\n'
        '// --- проверка: при use("…") этот код НЕ выполняется ---\n'
        'set_option("dry_run", true)   // без настоящих кликов\n'
        'attack(500, 400)\n'
        'heal()\n'
        'log("атак:", attack_count())\n',
  ),
];
