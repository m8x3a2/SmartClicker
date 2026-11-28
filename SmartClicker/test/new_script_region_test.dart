// "Select region" in the "New script" wizard: the fields survive the pick,
// the rectangle goes only into the field it was asked for, both formats.

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/state/app_controller.dart';
import 'package:smart_clicker/app/templates/script_templates.dart';
import 'package:smart_clicker/app/ui/new_script/new_script_draft.dart';
import 'package:smart_clicker/core/lang/checker.dart';
import 'package:smart_clicker/core/vision/area_watch.dart';

void main() {
  int indexOf(String id) => scriptTemplates.indexWhere((t) => t.id == id);

  List<Issue> check(String src) => checkScript(
      src,
      CheckContext(
        builtins: AppController.builtinNames,
        scriptSource: (_) => null,
        imageExists: (_) => true,
      ));

  test('координаты экрана: пиксели и проценты', () {
    String text(bool percent, [int w = 1920, int h = 1080]) =>
        AppControllerPick.regionText(96, 54, 384, 108, percent: percent, screenW: w, screenH: h);
    expect(text(false), '96, 54, 384, 108');
    expect(text(true), '5.00%, 5.00%, 20.00%, 10.00%');
    // the screen size is unknown: pixels rather than a division by zero
    expect(text(true, 0, 0), '96, 54, 384, 108');
  });

  test('область встаёт в поле, остальные поля и имя сохраняются', () {
    final d = NewScriptDraft();
    addTearDown(d.dispose);
    d.select(indexOf('watch_area'));
    d.name.text = 'Моя слежка';
    d.fields['when']!.text = 'светлее 120';
    d.fields['point']!.text = '100, 200';
    final before = d.fields['region']!.text;

    final r = RegionPickRequest(d.template.id, 'region');
    expect(d.applyRegion(r, '10, 20, 300, 40'), isTrue);
    expect(d.fields['region']!.text, '10, 20, 300, 40');
    expect(d.fields['region']!.text, isNot(before));
    expect(d.name.text, 'Моя слежка');
    expect(d.fields['when']!.text, 'светлее 120');
    expect(d.fields['point']!.text, '100, 200');

    // the preview and the check see the new value
    final t = d.template;
    expect(t.validate(d.values), isEmpty);
    final code = t.build(d.values);
    expect(code, contains('use_screen()'));
    expect(code, contains('watch(10, 20, 300, 40, (a) => {'));
    expect(check(code), isEmpty, reason: code);

    expect(d.applyRegion(r, '5.00%, 5.00%, 20.00%, 10.00%'), isTrue);
    final pc = t.build(d.values);
    expect(pc, contains('watch(5.00%, 5.00%, 20.00%, 10.00%, (a) => {'));
    expect(check(pc), isEmpty, reason: pc);
  });

  test('шаблон сменили до ответа — поле не трогается', () {
    final d = NewScriptDraft();
    addTearDown(d.dispose);
    d.select(indexOf('watch_area'));
    final r = RegionPickRequest(d.template.id, 'region');
    d.select(indexOf('wait_text')); // also has a "region" field
    final kept = d.fields['region']!.text;
    expect(d.applyRegion(r, '1, 2, 3, 4'), isFalse);
    expect(d.fields['region']!.text, kept);
    // no such field
    d.select(indexOf('watch_area'));
    expect(d.applyRegion(RegionPickRequest('watch_area', 'nope'), '1, 2, 3, 4'), isFalse);
  });

  test('отмена: без ответа поле остаётся прежним', () {
    final d = NewScriptDraft();
    addTearDown(d.dispose);
    d.select(indexOf('watch_area'));
    d.fields['region']!.text = '1, 2, 30, 40';
    // a cancelled pick gives no rectangle: the wizard applies nothing
    expect(d.fields['region']!.text, '1, 2, 30, 40');
    expect(d.template.build(d.values), contains('watch(1, 2, 30, 40,'));
  });

  test('смена шаблона даёт его начальные значения', () {
    final d = NewScriptDraft();
    addTearDown(d.dispose);
    expect(d.template.id, 'empty');
    expect(d.name.text, '');
    d.select(indexOf('watch_area'));
    expect(d.name.text, d.template.title);
    expect(d.values, d.template.defaults);
  });

  test('у полей области есть подсказка про кнопку', () {
    for (final t in scriptTemplates) {
      for (final p in t.params.where((p) => p.kind == ParamKind.region)) {
        expect(p.help, contains('Выделить область'), reason: t.id);
      }
    }
  });

  test('слова из подсказки «Когда сработать» понимает watch на обоих языках', () {
    for (final w in ['изменилась', 'changed', '#FF0000', 'светлее 120', 'brighter 120', 'темнее 80',
        'darker 80', 'не меняется 10s', 'still 10s']) {
      expect(parseWatchRule(w), isNotNull, reason: w);
    }
  });
}
