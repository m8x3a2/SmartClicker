// Run on Windows with flutter test tool/readme_test.dart to regenerate
// documentation screenshots from the actual application widgets.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/l10n/l10n.dart';
import 'package:smart_clicker/app/state/app_controller.dart';
import 'package:smart_clicker/app/ui/editor/code_editor.dart';
import 'package:smart_clicker/app/ui/home/home_screen.dart';
import 'package:smart_clicker/app/ui/home/command_palette.dart';
import 'package:smart_clicker/app/ui/new_script/new_script_dialog.dart';
import 'package:smart_clicker/app/ui/settings/quick_settings.dart';
import 'package:smart_clicker/core/storage/storage.dart';
import 'package:smart_clicker/platform/stub_backend.dart';
import 'package:smart_clicker/platform/backend.dart';

class _DemoDesktop extends StubBackend {
  @override
  String get name => 'Windows (demo)';

  _DemoDesktop() {
    cx = 960;
    cy = 864;
    pixelColor = 0x22CC44;
    windowList = const [
      WindowInfo(1, 'Dashboard', 'Dashboard.exe', 101, 0, 0, 1280, 720),
      WindowInfo(2, 'Report.txt', 'notepad.exe', 102, 120, 80, 800, 640),
      WindowInfo(3, 'Calculator', 'Calculator.exe', 103, 250, 50, 400, 500),
    ];
  }
}

const scenario = '''let rounds = 5
let delay = 1s

repeat (rounds) {
    if (pixel_is(50%, 80%, "#22CC44", tolerance: 20)) {
        click(50%, 80%)
        log("OK")
    } else {
        log("...")
    }
    wait(delay)
}

log("5 / 5")
''';

void main() {
  setUpAll(() async {
    for (final font in {
      'Segoe UI': ['segoeui.ttf', 'seguisb.ttf', 'segoeuib.ttf', 'seguisym.ttf'],
      'Consolas': ['consola.ttf', 'consolab.ttf'],
      'MaterialIcons': ['MaterialIcons-Regular.otf'],
    }.entries) {
      final loader = FontLoader(font.key);
      for (final name in font.value) {
        final file = File(
          name.endsWith('otf') ? 'build/unit_test_assets/fonts/$name' : 'C:/Windows/Fonts/$name',
        );
        loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
      await loader.load();
    }
  });
  for (final lang in ['en', 'ru']) {
    testWidgets('Windows documentation ($lang)', (tester) async {
      tester.view.physicalSize = const Size(1360, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final dir = Directory.systemTemp.createTempSync('smart_clicker_docs_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final paths = AppPaths(dir.path)..ensure();
      final store = ScriptStore(paths.scripts);
      final names = lang == 'en'
          ? ['Check the button', 'Morning report', 'Read the counter', 'Collect rewards']
          : ['Проверить кнопку', 'Утренний отчёт', 'Прочитать счётчик', 'Собрать награды'];
      store.write(names.first, scenario);
      for (final n in names.skip(1)) {
        store.write(n, 'log("OK")');
      }
      writeJson(
        paths.settingsFile,
        (Settings()
              ..language = lang
              ..dryRun = true
              ..logHeight = 180)
            .toJson(),
      );
      final editor = CodeController();
      final app = AppController(editor, pathsOverride: paths, backendOverride: _DemoDesktop());
      try {
        app.open(names.first);
        app.schedule.addAll([
          ScheduleTask(script: names[1], time: '08:30'),
          ScheduleTask(script: names[2], mode: 'interval', everyMin: 15),
          ScheduleTask(script: names[3], time: '19:00', enabled: false),
        ]);
        for (var i = 0; i < 5; i++) {
          app.logs.add(
            LogEntry(DateTime(2026, 1, 1, 8, 30, i), 'info', i.isEven ? 'OK' : '...', i.isEven ? 7 : 9),
          );
        }
        app.logs.add(LogEntry(DateTime(2026, 1, 1, 8, 30, 5), 'info', '5 / 5', 14));
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                useMaterial3: true,
                brightness: Brightness.dark,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF3B82F6),
                  brightness: Brightness.dark,
                  surface: const Color(0xFF20232A),
                ),
                scaffoldBackgroundColor: const Color(0xFF20232A),
                fontFamily: 'Segoe UI',
              ),
              home: HomePage(app: app),
            ),
          ),
        );
        Future<void> shot(String name) async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 450));
          await tester.pump(const Duration(milliseconds: 150));
          expect(tester.takeException(), isNull);
          final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage();
            final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            final file = File('../docs/screenshots/$lang/$name.png');
            file.parent.createSync(recursive: true);
            file.writeAsBytesSync(bytes!.buffer.asUint8List());
          });
        }

        await shot('01-code');
        app.setEditorView('blocks');
        await shot('02-words');
        expect(find.text(lang == 'en' ? 'repeat' : 'повторить'), findsWidgets);
        app.setBlocksCode(true);
        await shot('03-block-code');
        expect(find.text('repeat ('), findsWidgets);
        app.setBlocksCode(false);
        app.setBlocksPalette(false);
        app.setEditorView('split');
        tester.view.physicalSize = const Size(1580, 900);
        await shot('04-split');
        tester.view.physicalSize = const Size(1360, 900);
        expect(editor.text, scenario);
        app.setEditorView('code');
        await tester.pump();
        final ctx = tester.element(find.byType(HomePage));
        Future<void> close() async {
          Navigator.of(ctx).pop();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          await tester.pump();
        }

        showNewScript(ctx, app);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text(tr('template.clicker.title')).first);
        await tester.pump();
        await shot('05-templates');
        await close();
        showCommandPalette(ctx, app, (_) {});
        await shot('06-commands');
        await close();
        showQuickSettings(ctx, app);
        await shot('07-recording');
        await close();
        for (final page in ['08-tools', '09-autorun', '10-help']) {
          await tester.tap(
            find
                .descendant(
                  of: find.byType(NavigationRail),
                  matching: find.text(tr('nav.${page.split('-').last}')),
                )
                .first,
          );
          await shot(page);
        }
        // Switch in the live widget tree, including previously visited pages.
        final other = lang == 'en' ? 'ru' : 'en';
        app.setLanguage(other);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text(other == 'en' ? 'Overview' : 'Возможности'), findsWidgets);
        expect(editor.text, scenario);
        app.setLanguage(lang);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text(lang == 'en' ? 'Overview' : 'Возможности'), findsWidgets);
        await tester.pumpWidget(const SizedBox());
      } finally {
        app.dispose();
        editor.dispose();
        L10n.useBuiltin('ru');
      }
    }, timeout: const Timeout(Duration(minutes: 4)));
  }
}
