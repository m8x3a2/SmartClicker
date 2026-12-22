// The window «Профиль запуска»: where the time of the last run went — the
// slowest lines (a click opens the line) and the slowest functions.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../editor/code_editor.dart' show codeStyle;
import '../widgets/page_parts.dart';

String _time(int us) {
  final ms = us / 1000;
  if (ms < 1) return tr('profile_dialog.ms');
  if (ms < 1000) return tr('app_controller.ms', {'arg0': ms.round()});
  final s = ms / 1000;
  if (s < 60) return tr('app_controller.s', {'arg0': s.toStringAsFixed(1)});
  return tr('app_controller.minS', {'arg0': (s / 60).floor(), 'arg1': (s % 60).round()});
}

Future<void> showProfile(BuildContext context, AppController app) {
  final p = app.lastProfile;
  if (p == null) {
    app.notify(tr('profile_dialog.profile'), tr('profile_dialog.runAScriptToSee'));
    return Future.value();
  }
  final total = p.totalMs * 1000;
  String pct(int us) => total <= 0 ? '' : '${(us * 100 / total).round()}%';
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(tr('profile_dialog.runProfileFor', {'arg0': p.script, 'arg1': _time(total)})),
      content: SizedBox(
        width: 760,
        height: 480,
        child: DefaultTabController(
          length: 2,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: tr('profile_dialog.lines')),
                  Tab(text: tr('profile_dialog.functions')),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(4, 8, 4, 6),
                          child: Text(
                            tr('profile_dialog.timeSpentOnEachLine'),
                            style: TextStyle(color: mutedText, fontSize: 12),
                          ),
                        ),
                        for (final (line, us, hits) in p.lines)
                          InkWell(
                            onTap: () {
                              Navigator.pop(c);
                              app.openScriptAt(p.script, line);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 44,
                                    child: Text(
                                      '$line',
                                      textAlign: TextAlign.right,
                                      style: codeStyle.copyWith(fontSize: 12, color: mutedText),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      p.lineText(line),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: codeStyle.copyWith(fontSize: 12.5),
                                    ),
                                  ),
                                  SizedBox(width: 90, child: Text(_time(us), textAlign: TextAlign.right)),
                                  SizedBox(
                                    width: 52,
                                    child: Text(
                                      pct(us),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(color: mutedText),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 80,
                                    child: Text(
                                      '×$hits',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(color: mutedText),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    ListView(
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(4, 8, 4, 6),
                          child: Text(
                            tr('profile_dialog.callsAndTimeSpentPer'),
                            style: TextStyle(color: mutedText, fontSize: 12),
                          ),
                        ),
                        for (final (name, n, us) in p.calls)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                            child: Row(
                              children: [
                                Expanded(child: Text(name, style: codeStyle.copyWith(fontSize: 12.5))),
                                SizedBox(
                                  width: 80,
                                  child: Text(
                                    '×$n',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(color: mutedText),
                                  ),
                                ),
                                SizedBox(width: 90, child: Text(_time(us), textAlign: TextAlign.right)),
                                SizedBox(
                                  width: 120,
                                  child: Text(
                                    tr('profile_dialog.average', {'arg0': _time(n == 0 ? 0 : us ~/ n)}),
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(color: mutedText),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(tr('clipboard_screen.close')))],
    ),
  );
}
