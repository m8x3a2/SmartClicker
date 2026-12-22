// Built-in functions: waiting and time (wait, wait_until, now, clock...).
part of '../runtime.dart';

extension ScriptRuntimeBuiltinsTime on ScriptRuntime {
  void _registerTime() {
    _def('wait', (c) async {
      final ms = _n(c, c.arg(0, 'ms'), 'wait');
      // A long planned pause is not a hang; short waits in a loop ("look,
      // wait 1 s, look again") are polling — they count for the watchdog.
      if (watchdogMs > 0 && ms >= watchdogMs) {
        await _explicit(() => this.sleep(ms, react: true));
      } else {
        await this.sleep(ms, react: true);
      }
      return null;
    }, ['sleep', 'delay']);

    _def('now', (c) => DateTime.now().millisecondsSinceEpoch);
    _def('elapsed', (c) => _total.elapsedMilliseconds);
    String two(int n) => n.toString().padLeft(2, '0');
    _def('time', (c) {
      final d = DateTime.now();
      return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
    });
    _def('date', (c) {
      final d = DateTime.now();
      return '${d.year}-${two(d.month)}-${two(d.day)}';
    });
    _def('clock', (c) {
      final d = DateTime.now();
      return <String, Object?>{
        'year': d.year,
        'month': d.month,
        'day': d.day,
        'weekday': d.weekday,
        'hour': d.hour,
        'minute': d.minute,
        'second': d.second,
      };
    });

    _def('wait_until', (c) async {
      final spec = _s(c, c.arg(0, 'time'), 'wait_until');
      final m = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$').firstMatch(spec.trim());
      if (m == null) c.fail(tr('time.waitUntilUseOr'));
      final now = DateTime.now();
      var target = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(m.group(1)!),
        int.parse(m.group(2)!),
        int.parse(m.group(3) ?? '0'),
      );
      if (!target.isAfter(now)) target = target.add(const Duration(days: 1));
      final mins = target.difference(now).inMinutes;
      log(
        tr('time.waitingUntilCheckingEverySecond', {
          'arg0': spec,
          'arg1': target.day != now.day ? tr('time.tomorrow') : '',
          'arg2': mins >= 60
              ? tr('app_controller.hMin', {'arg0': mins ~/ 60, 'arg1': mins % 60})
              : tr('safety.min', {'arg0': mins}),
        }),
      );
      await _explicit(() async {
        while (true) {
          final left = target.difference(DateTime.now()).inMilliseconds;
          if (left <= 0) break;
          await this.sleep(math.min(left, 1000), jitter: false, react: true);
        }
      });
      log(
        tr('time.reachedNow', {
          'arg0': spec,
          'arg1': two(DateTime.now().hour),
          'arg2': two(DateTime.now().minute),
          'arg3': two(DateTime.now().second),
        }),
      );
      return null;
    });
  }
}
