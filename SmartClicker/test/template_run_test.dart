// Exercise complete, finite template runs on an isolated virtual desktop.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_clicker/app/l10n/l10n.dart';
import 'package:smart_clicker/app/templates/script_templates.dart';
import 'package:smart_clicker/core/engine/runtime.dart';
import 'package:smart_clicker/core/storage/backup.dart';
import 'package:smart_clicker/core/storage/share_pack.dart';
import 'package:smart_clicker/core/storage/storage.dart';
import 'package:smart_clicker/core/vision/image.dart';
import 'package:smart_clicker/platform/stub_backend.dart';

void main() {
  tearDown(() => L10n.useBuiltin('ru'));
  for (final language in ['ru', 'en']) {
    test('run three templates, $language', () async {
      L10n.useBuiltin(language);
      for (final id in ['empty', 'clicker', 'repeat']) {
        final t = scriptTemplates.singleWhere((t) => t.id == id);
        final code = t.build(id == 'empty' ? {} : {'count': '2', 'pause': '1'});
        final b = StubBackend();
        final result = await ScriptRuntime(b, {'source': code, 'main': id}, (_) {}).runMain();
        expect(result['status'], 'ok', reason: '$result');
        final count = id == 'empty' ? 1 : 2;
        expect(b.calls.where((v) => v == 'down left'), hasLength(count));
        expect(b.calls.where((v) => v == 'up left'), hasLength(count));
      }
    });
  }

  test('share only the intended picture, import, reset and restore the second profile', () {
    final root = Directory.systemTemp.createTempSync('smart_clicker_transfer_');
    addTearDown(() => root.deleteSync(recursive: true));
    final paths = AppPaths(root.path)..ensure();
    final store = ScriptStore(paths.scripts);
    final image = File('../docs/screenshots/en/01-code.png').readAsBytesSync();
    final scripts = {
      'Main': 'run_script("Check")',
      'Check': 'log(find_image("sample"))',
      'Private': 'log("local only")',
    };
    final plan = planShare('Main', scripts, pictureExists: (name) => name == 'sample');
    final data = readShare(encodeShare(plan, scripts, (name) => image));
    expect(data.scripts.keys, unorderedEquals(['Main', 'Check']));
    expect(data.pictures.keys, ['sample']);
    data.scripts.forEach(store.write);
    final file = File('${paths.files}/sample.png')..writeAsBytesSync(data.pictures['sample']!);
    final backup = makeBackup(paths.base);
    resetData(paths.base);
    expect(file.existsSync(), isFalse);
    restoreBackup(paths.base, readBackup(backup).files);
    expect(store.all(), data.scripts);
    final restored = file.readAsBytesSync();
    expect(restored, image);
    expect(pngDecode(restored).w, greaterThan(0));
  });
}
