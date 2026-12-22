// The README view switch works even when no editor field is focused.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/l10n/l10n.dart';
import 'package:smart_clicker/app/state/app_controller.dart';
import 'package:smart_clicker/app/ui/editor/code_editor.dart';
import 'package:smart_clicker/app/ui/home/home_screen.dart';
import 'package:smart_clicker/core/storage/storage.dart';
import 'package:smart_clicker/platform/stub_backend.dart';

void main() {
  testWidgets('Ctrl+B cycles views with Latin and Cyrillic key events', (tester) async {
    tester.view.physicalSize = const Size(1580, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('smart_clicker_keys_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final paths = AppPaths(dir.path)..ensure();
    ScriptStore(paths.scripts).write('Pixel', 'log("OK")');
    writeJson(paths.settingsFile, (Settings()..language = 'en').toJson());
    final editor = CodeController();
    final app = AppController(editor, pathsOverride: paths, backendOverride: StubBackend());
    try {
      await tester.pumpWidget(MaterialApp(home: HomePage(app: app)));
      await tester.pump();
      expect(app.settings.editorView, 'code');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      for (final (key, expected) in const [
        (LogicalKeyboardKey.keyB, 'blocks'),
        (LogicalKeyboardKey(0x438), 'split'),
        (LogicalKeyboardKey.keyB, 'code'),
      ]) {
        // The default Android simulator cannot encode a Cyrillic logical key.
        HardwareKeyboard.instance.handleKeyEvent(KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.keyB,
          logicalKey: key,
          timeStamp: Duration.zero,
        ));
        HardwareKeyboard.instance.handleKeyEvent(KeyUpEvent(
          physicalKey: PhysicalKeyboardKey.keyB,
          logicalKey: key,
          timeStamp: const Duration(milliseconds: 20),
        ));
        await tester.pump();
        expect(app.settings.editorView, expected);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(editor.text.trim(), 'log("OK")');
      await tester.pumpWidget(const SizedBox());
    } finally {
      app.dispose();
      editor.dispose();
      L10n.useBuiltin('ru');
    }
  });
}
