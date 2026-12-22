// Hotkeys held back from other programs: which key of a combo the keyboard
// hook eats, and which hotkeys are held back in each state of the program.
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/state/app_controller.dart';
import 'package:smart_clicker/core/storage/storage.dart';
import 'package:smart_clicker/platform/keys.dart';
import 'package:smart_clicker/platform/stub_backend.dart';

void main() {
  test('one poll on key down followed immediately by release fires only once', () {
    final held = <String, bool>{};
    final counts = <String, ({int gen, int count})>{};
    bool poll(bool down, int count) =>
        AppControllerHotkeys.pollPress(held, counts, 'f8', down, (gen: 1, count: count));
    expect(poll(false, 0), isFalse);
    expect(poll(true, 1), isTrue);
    expect(poll(false, 1), isFalse);
    expect(poll(false, 2), isTrue); // A second tap entirely between polls.
    expect(poll(false, 2), isFalse);
  });

  test('главная клавиша сочетания и когда нажатие его завершает', () {
    final ctrlAltS = AppController.comboVks('ctrl+alt+s');
    expect(mainKeyOf(ctrlAltS), 0x53);
    expect(mainKeyOf(AppController.comboVks('f12')), 0x7B);
    expect(mainKeyOf(AppController.comboVks('alt+shift')), isNull);

    final down = <int>{};
    bool isDown(int vk) => down.contains(vk);
    expect(completesCombo(0x53, ctrlAltS, isDown), isFalse); // S alone
    down.add(0x11);
    expect(completesCombo(0x53, ctrlAltS, isDown), isFalse); // Ctrl+S
    down.add(0x12);
    expect(completesCombo(0x53, ctrlAltS, isDown), isTrue); // Ctrl+Alt+S
    expect(completesCombo(0x11, ctrlAltS, isDown), isFalse); // modifiers pass
    // An extra Ctrl/Alt/Win is another combo: Ctrl+Alt+F12 is not F12, and
    // with F4 as a hotkey Alt+F4 still closes windows. Shift may be extra.
    final f4 = AppController.comboVks('f4');
    expect(completesCombo(0x7B, AppController.comboVks('f12'), isDown), isFalse);
    expect(completesCombo(0x73, f4, isDown), isFalse);
    down.clear();
    expect(completesCombo(0x73, f4, isDown), isTrue);
    down.add(0x12);
    expect(completesCombo(0x73, f4, isDown), isFalse); // Alt+F4
    down
      ..clear()
      ..add(0x5C);
    expect(completesCombo(0x73, f4, isDown), isFalse); // right Win + F4
    down
      ..clear()
      ..add(0x10);
    expect(completesCombo(0x73, f4, isDown), isTrue); // Shift+F4
  });

  test('перехватываются только клавиши, которые сейчас что-то делают', () {
    final s = Settings()
      ..miniKey = 'f7'
      ..runKey = 'ctrl+f5'
      ..scriptKeys = {'Ферма': 'f4'};
    List<String> held(RunState st, {bool hasScript = true}) =>
        AppControllerHotkeys.heldBackHotkeys(s, st, hasScript: hasScript);

    // Nothing runs: F12 and F8 stay with the active program.
    // The script key here is F4 too, so landmarks get another key.
    s.markKey = 'f2';
    expect(held(RunState.idle), unorderedEquals(['f9', 'f6', 'f2', 'f7', 'ctrl+f5', 'f4']));
    expect(held(RunState.idle, hasScript: false), unorderedEquals(['f6', 'f2', 'f7', 'f4']));

    // Esc (second stop key) stops scripts only: during recording it is a
    // key to record and goes to the program.
    // F3: the ghost of a run.
    expect(held(RunState.running), unorderedEquals(['f12', 'esc', 'f8', 'f3', 'f6', 'f2', 'f7']));
    expect(held(RunState.paused), unorderedEquals(['f12', 'esc', 'f8', 'f3', 'f6', 'f2', 'f7']));
    expect(held(RunState.countdown), unorderedEquals(['f12', 'esc', 'f6', 'f2', 'f7']));
    expect(held(RunState.recording), unorderedEquals(['f12', 'f9', 'f6', 'f7', 'f3', 'f2']));

    s.stopKey2 = '';
    expect(held(RunState.running), unorderedEquals(['f12', 'f8', 'f3', 'f6', 'f2', 'f7']));

    s.miniKey = '';
    expect(held(RunState.running), isNot(contains('')));

    s.holdBackHotkeys = false;
    expect(held(RunState.running), isEmpty);
  });

  test('нажатие короче опроса (программа, нейросеть) засчитывается по счётчику хука', () {
    final last = <String, ({int gen, int count})>{};
    bool q(({int gen, int count})? now, {bool down = false}) =>
        AppControllerHotkeys.quickPress(last, 'q', now, down);
    expect(q((gen: 1, count: 3)), isFalse); // first sight: only remembered
    expect(q((gen: 1, count: 3)), isFalse); // nothing new
    expect(q((gen: 1, count: 4)), isTrue); // pressed and let go between polls
    expect(q((gen: 1, count: 5), down: true), isFalse); // still held: freshPress sees it
    expect(q((gen: 1, count: 5)), isFalse);
    expect(q((gen: 2, count: 0)), isFalse); // a new table counts from 0
    expect(q((gen: 2, count: 1)), isTrue);
    expect(q(null), isFalse); // not held back any more
    expect(last, isEmpty);
  });

  test('только что назначенная клавиша не срабатывает, пока её не отпустят', () {
    final last = <String, bool>{};
    // Assigned in the dialog: the first poll sees it already held.
    expect(AppControllerHotkeys.freshPress(last, 'volume_mute', true), isFalse);
    expect(AppControllerHotkeys.freshPress(last, 'volume_mute', true), isFalse);
    expect(AppControllerHotkeys.freshPress(last, 'volume_mute', false), isFalse);
    expect(AppControllerHotkeys.freshPress(last, 'volume_mute', true), isTrue);
    expect(AppControllerHotkeys.freshPress(last, 'volume_mute', true), isFalse);
  });

  test('во время записи клавиши либо работают в кликере, либо записываются', () {
    final s = Settings()
      ..miniKey = 'f7'
      ..runKey = 'ctrl+f5'
      ..scriptKeys = {'Ферма': 'f10'};
    final rec = AppControllerHotkeys.recordingHotkeys(s);
    // F3 — the ghost mode: works only while recording, never recorded;
    // F4 — landmarks: work always, never recorded.
    expect(rec, unorderedEquals(['f12', 'f9', 'f6', 'f7', 'f3', 'f4']));
    expect(AppControllerHotkeys.heldBackHotkeys(s, RunState.idle, hasScript: true),
        isNot(contains('f3')));
    // Pause, Esc and keys of scripts do nothing while recording: recorded.
    expect(rec, isNot(contains('f8')));
    expect(rec, isNot(contains('esc')));
    expect(rec, isNot(contains('f10')));
    expect(AppControllerHotkeys.heldBackHotkeys(s, RunState.recording, hasScript: true),
        unorderedEquals(rec));
  });

  test('настройка сохраняется и сбрасывается вместе с горячими клавишами', () {
    final s = Settings()
      ..holdBackHotkeys = false
      ..stopKey2 = '';
    expect(Settings.fromJson(s.toJson()).holdBackHotkeys, isFalse);
    expect(Settings.fromJson(s.toJson()).stopKey2, '');
    expect(Settings.fromJson({}).holdBackHotkeys, isTrue);
    expect(Settings.fromJson({}).stopKey2, 'esc');
    expect(settingsGroups['hotkeys'], containsAll(['holdBackHotkeys', 'stopKey2']));
    expect(Settings().stopKeysLabel, 'F12 / ESC');
    expect(s.stopKeysLabel, 'F12');
  });

  test('заглушка запоминает перехватываемые сочетания', () {
    final b = StubBackend();
    expect(b.holdBackKeys([AppController.comboVks('f12')]), isTrue);
    expect(b.heldBack, [
      [0x7B]
    ]);
    b.stopKeyHook();
    expect(b.heldBack, isEmpty);
  });

  test('точки-ориентиры: клавиша ставит точку, на точке — убирает', () {
    const empty = <({int x, int y})>[];
    var pts = AppControllerLandmarks.toggled(empty, (x: 100, y: 100), 14);
    expect(pts, [(x: 100, y: 100)]);
    pts = AppControllerLandmarks.toggled(pts, (x: 300, y: 100), 14);
    expect(pts, hasLength(2));
    pts = AppControllerLandmarks.toggled(pts, (x: 104, y: 97), 14); // on the first one
    expect(pts, [(x: 300, y: 100)]);
    pts = AppControllerLandmarks.toggled(pts, (x: 320, y: 100), 14); // near, but not on it
    expect(pts, hasLength(2));
    expect(Settings().markKey, 'f4');
  });

  test('Caps Lock в сочетании: главная клавиша — Q, работает и без перехвата', () {
    final vks = AppController.comboVks('capslock+q');
    expect(vks, [0x14, 0x51]);
    expect(mainKeyOf(vks), 0x51);
    bool down(int vk) => vk == 0x14;
    expect(completesCombo(0x51, vks, down), isTrue);
    final s = Settings()
      ..stopKey = 'capslock+q'
      ..holdBackHotkeys = false;
    expect(AppControllerHotkeys.heldBackHotkeys(s, RunState.running, hasScript: true), isEmpty);
    expect(
        AppControllerHotkeys.heldBackHotkeys(s, RunState.running, hasScript: true, active: true),
        contains('capslock+q'));
  });
}
