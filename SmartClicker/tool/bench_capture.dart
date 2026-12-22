// Windows benchmark. Run as an AOT executable for comparable release timings.
// No pixels leave memory and matching uses only a documentation screenshot.
// ignore_for_file: avoid_print
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:smart_clicker/core/vision/image.dart';
import 'package:smart_clicker/platform/windows/windows_backend.dart';

void measure(String label, int runs, void Function() action) {
  action();
  final times = <int>[];
  for (var i = 0; i < runs; i++) {
    final sw = Stopwatch()..start();
    action();
    times.add(sw.elapsedMicroseconds);
  }
  times.sort();
  String ms(double q) => (times[((runs - 1) * q).round()] / 1000).toStringAsFixed(2);
  print('$label  median ${ms(0.5)} ms  p95 ${ms(0.95)} ms  n=$runs');
}

void main() {
  final b = WindowsBackend();
  final size = b.screenSize();
  final gdi = DynamicLibrary.open('user32.dll')
      .lookupFunction<Uint32 Function(IntPtr, Uint32), int Function(int, int)>('GetGuiResources');
  final process = DynamicLibrary.open('kernel32.dll')
      .lookupFunction<IntPtr Function(), int Function()>('GetCurrentProcess')();
  b.capture(0, 0, 2, 2);
  final before = gdi(process, 0);
  for (final (w, h) in [(100, 50), (640, 360), (size.w, size.h)]) {
    measure('Capture ${w}x$h', 51, () {
      final buf = b.capture(0, 0, w, h);
      if (buf.length != w * h * 4) throw StateError('Unexpected buffer length');
    });
  }
  final after = gdi(process, 0);
  print('GDI handles before/after: $before/$after');
  if (after > before + 1) throw StateError('GDI handles increased');
  final frame = pngDecode(File('../docs/screenshots/en/01-code.png').readAsBytesSync());
  const w = 120, h = 60;
  const x = 392, y = 94;
  final bytes = Uint8List(w * h * 4);
  for (var i = 0; i < h; i++) {
    bytes.setRange(i * 4 * w, (i + 1) * 4 * w, frame.bgra, ((y + i) * frame.w + x) * 4);
  }
  final needle = Bitmap(w, h, bytes);
  final small = resize(needle, 75, 38);
  measure('Match ${frame.w}x${frame.h} 1:1', 15, () {
    final result = findBitmap(frame, needle);
    if (result == null || result.x != x || result.y != y) throw StateError('Exact match failed: $result');
  });
  measure('Match 160% auto', 3, () {
    final result = findBitmapScaled(frame, small);
    if (result == null || (result.x - x).abs() > 3 || (result.y - y).abs() > 3) {
      throw StateError('Scaled match failed: $result');
    }
  });
}
