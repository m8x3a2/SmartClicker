// Mini panel over all windows: coordinates, colour, region, run/pause/stop,
// record.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../state/app_controller.dart';
import '../../../core/storage/storage.dart';
import '../../../platform/backend.dart';
import '../editor/code_editor.dart';
import '../widgets/status_colors.dart';

const _muted = Color(0xFF8B92A1);

/// The whole window in "mini panel" mode: a small borderless strip that stays
/// above other windows. Shows the cursor position and the run controls.
/// The window has no title bar, so the panel drags itself.
class MiniPanel extends StatefulWidget {
  final AppController app;
  const MiniPanel({super.key, required this.app});

  @override
  State<MiniPanel> createState() => _MiniPanelState();
}

class _MiniPanelState extends State<MiniPanel> {
  Pt? _dragCursor;
  Rect4? _dragWindow;

  AppController get app => widget.app;

  // Dragging works in screen coordinates: the window moves under the
  // pointer, so local positions would feed back into themselves.
  void _dragStart(DragStartDetails _) {
    _dragCursor = app.backend.cursorPos();
    _dragWindow = app.backend.panelBounds();
  }

  void _dragUpdate(DragUpdateDetails _) {
    final from = _dragCursor, win = _dragWindow;
    if (from == null || win == null) return;
    final now = app.backend.cursorPos();
    app.backend.movePanel(win.x + now.x - from.x, win.y + now.y - from.y);
  }

  void _dragEnd(DragEndDetails _) {
    _dragCursor = null;
    app.rememberPanelPos();
  }

  Widget _btn(IconData icon, String tooltip, VoidCallback? onPressed,
          {Color? color}) =>
      IconButton(
        icon: Icon(icon),
        iconSize: 22,
        color: color,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        onPressed: onPressed,
      );

  /// The ghost of a run: the script's clicks are only shown.
  Widget _ghostBtn() {
    final on = app.runGhost || app.runGhostOnce;
    final k = app.settings.ghostKey.toUpperCase();
    final key = k.isEmpty ? '' : ' ($k)';
    return Tooltip(
      message: app.runGhostOnce
          ? tr('mini.ghost.once')
          : on
              ? tr('mini.ghost.on', {'key': key})
              : tr('mini.ghost.off', {'key': key, 'shift': k.isEmpty ? '' : ' (Shift+$k)'}),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => HardwareKeyboard.instance.isShiftPressed ? app.setRunGhostOnce() : app.setRunGhost(!app.runGhost),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: on
              ? BoxDecoration(
                  color: const Color(0x33E5484D),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFE5484D)))
              : null,
          child: Text('👻',
              style: TextStyle(fontSize: 17, color: on ? null : const Color(0x88FFFFFF))),
        ),
      ),
    );
  }

  List<Widget> _buttons() {
    final s = app.settings;
    const red = Color(0xFFE5484D), green = Color(0xFF3FB950);
    final pause = s.pauseKey.toUpperCase(), stop = s.stopKey.toUpperCase();
    final rec = s.recordKey.toUpperCase();
    return [
      ...switch (app.state) {
        RunState.idle => [
            _btn(Icons.play_arrow, tr('mini.run'),
                app.current == null ? null : app.runFromPanel,
                color: green),
            _btn(Icons.quiz_outlined, tr('mini.runAsk'),
                app.current == null ? null : () => app.runWithQuestions(app.current!)),
            _btn(Icons.fiber_manual_record, tr('mini.record', {'key': rec}),
                app.current == null ? null : app.toggleRecording,
                color: red),
            if (app.picking)
              _btn(Icons.close, tr('mini.pickCancel'), app.cancelPick,
                  color: red)
            else ...[
              _btn(Icons.ads_click, tr('mini.pickPoint'), app.startPick),
              _btn(Icons.colorize_outlined, tr('mini.pickColor'), () => app.startPick('color')),
              _btn(Icons.crop_free, tr('mini.pickRegion'), () => app.startPick('region')),
            ],
          ],
        RunState.countdown => [
            _btn(Icons.close, tr('mini.cancelRun', {'key': stop}), app.stop),
          ],
        RunState.running => [
            _ghostBtn(),
            _btn(Icons.pause, tr('mini.pause', {'key': pause}), app.togglePause),
            _btn(Icons.stop, tr('mini.stop', {'key': stop}), app.stop, color: red),
          ],
        RunState.paused => [
            _ghostBtn(),
            _btn(Icons.play_arrow, tr('mini.resume', {'key': pause}), app.togglePause,
                color: green),
            _btn(Icons.skip_next, tr('mini.step'), app.step),
            _btn(Icons.stop, tr('mini.stop', {'key': stop}), app.stop, color: red),
          ],
        RunState.recCountdown => [
            _btn(Icons.close, tr('mini.cancelRecord'), app.toggleRecording),
          ],
        RunState.recording => [
            _btn(Icons.stop, tr('mini.stopRecord', {'key': rec}), app.toggleRecording,
                color: red),
          ],
      },
      const SizedBox(width: 6),
      _btn(Icons.open_in_full, tr('mini.expand'),
          () => app.setCompact(false)),
    ];
  }

  (Color, String) _status(int line, int recMs) {
    final s = app.settings;
    final pause = s.pauseKey.toUpperCase(), stop = s.stopKey.toUpperCase();
    final at = line > 0 ? tr('mini.status.line', {'line': line}) : '';
    final outside = '${app.runFromOutside ? tr('mini.status.outside') : ''}'
        '${app.runGhost ? tr('mini.status.ghost') : app.runGhostOnce ? tr('mini.status.ghostOnce') : ''}';
    if (app.picking) {
      return (levelColor('info'), '${app.pickHint} · ${app.pickCancelHint}');
    }
    if (app.toasts.isNotEmpty) {
      final n = app.toasts.last;
      final body = n.body.replaceAll('\n', ' · ');
      return (levelColor(n.level), body.isEmpty ? n.title : '${n.title}: $body');
    }
    return switch (app.state) {
      RunState.recording => (
          const Color(0xFFE5484D),
          tr('mini.status.recording',
              {'sec': (recMs / 1000).toStringAsFixed(1), 'key': s.recordKey.toUpperCase()})
        ),
      RunState.recCountdown => (
          const Color(0xFFE3A008),
          tr('mini.status.recCountdown', {'sec': app.countdown})
        ),
      RunState.countdown => (
          const Color(0xFFE3A008),
          tr('mini.status.countdown', {'sec': app.countdown, 'stop': stop})
        ),
      RunState.paused => (
          const Color(0xFFE3A008),
          tr('mini.status.paused', {'outside': outside, 'line': at, 'pause': pause, 'stop': stop})
        ),
      RunState.running => (
          const Color(0xFF3FB950),
          tr('mini.status.running', {
            'outside': outside,
            'test': s.dryRun ? tr('mini.status.test') : '',
            'line': at,
            'pause': pause,
            'stop': stop,
          })
        ),
      RunState.idle => (
          _muted,
          tr('mini.status.idle', {'pick': s.pickKey.toUpperCase(), 'rec': s.recordKey.toUpperCase()}) +
              (s.runKey.isEmpty ? '' : tr('mini.status.idleRun', {'key': s.runKey.toUpperCase()}))
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1B1D23),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: _dragStart,
        onPanUpdate: _dragUpdate,
        onPanEnd: _dragEnd,
        child: Container(
          decoration:
              BoxDecoration(border: Border.all(color: const Color(0xFF3B4254))),
          padding: const EdgeInsets.fromLTRB(4, 3, 6, 5),
          child: ListenableBuilder(
            listenable: app,
            builder: (context, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Tooltip(
                      message: tr('mini.drag'),
                      child: const MouseRegion(
                        cursor: SystemMouseCursors.move,
                        child: Icon(Icons.drag_indicator, size: 20, color: _muted),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        app.current == null
                            ? tr('mini.noScript')
                            : ScriptStore.baseOf(app.current!),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    ..._buttons(),
                  ],
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ValueListenableBuilder<Map<String, String>>(
                    valueListenable: app.shown,
                    builder: (_, shown, cursorRow) => shown.isEmpty || app.state == RunState.idle
                        ? cursorRow!
                        : Tooltip(
                            message: tr('mini.shown.tip'),
                            child: Text(
                              shown.entries.map((e) => '${e.key}: ${e.value}').join('  ·  '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: codeStyle.copyWith(
                                  fontSize: 13, height: 1.3, color: const Color(0xFF6CB6FF), fontWeight: FontWeight.w600),
                            ),
                          ),
                    child: ValueListenableBuilder<CursorInfo?>(
                    valueListenable: app.cursor,
                    builder: (_, c, _) => Row(
                      children: [
                        Text(
                          c == null
                              ? '…'
                              : '${c.x}, ${c.y} px    '
                                  '${c.px.toStringAsFixed(2)}%, ${c.py.toStringAsFixed(2)}%   ',
                          style: codeStyle.copyWith(fontSize: 13, height: 1.3),
                        ),
                        if (c != null) ...[
                          Container(
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              color: Color(0xFF000000 | c.color),
                              border: Border.all(color: const Color(0xFF6B7385)),
                            ),
                          ),
                          Text(' ${c.hex}',
                              style:
                                  codeStyle.copyWith(fontSize: 13, height: 1.3)),
                        ],
                      ],
                    ),
                  ),
                  ),
                ),
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ValueListenableBuilder<int>(
                    valueListenable: app.currentLine,
                    builder: (_, line, _) => ValueListenableBuilder<int>(
                      valueListenable: app.recordMs,
                      builder: (_, ms, _) {
                        final (color, text) = _status(line, ms);
                        return Text(text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: color));
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
