// Log of the run, the "Variables" and "Files" tabs under the editor.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import 'click_map_dialog.dart';
import 'files_view.dart';
import 'profile_dialog.dart';
import '../editor/code_editor.dart';

class LogPanel extends StatefulWidget {
  final AppController app;
  const LogPanel({super.key, required this.app});

  @override
  State<LogPanel> createState() => _LogPanelState();
}

class _LogPanelState extends State<LogPanel> {
  final _scroll = ScrollController();
  bool _showActions = true;

  @override
  void initState() {
    super.initState();
    widget.app.logVersion.addListener(_onLog);
  }

  @override
  void dispose() {
    widget.app.logVersion.removeListener(_onLog);
    _scroll.dispose();
    super.dispose();
  }

  void _onLog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  static Color _color(String level) => switch (level) {
    'error' => const Color(0xFFFF7B72),
    'warn' => const Color(0xFFE3A008),
    'action' => const Color(0xFF8B92A1),
    'system' => const Color(0xFF6CB6FF),
    _ => const Color(0xFFD7DAE0),
  };

  /// A tab of the panel: the log or the values of variables.
  Widget _tab(String label, String id) {
    final app = widget.app;
    final on = app.settings.bottomTab == id;
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: on ? const Color(0xFFE6E8EC) : const Color(0xFF8B92A1),
        backgroundColor: on ? const Color(0xFF2A2F3A) : null,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 32),
      ),
      onPressed: () {
        if (app.settings.logCollapsed) app.toggleLog();
        app.setBottomTab(id);
      },
      child: Text(label, style: TextStyle(fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
    );
  }

  Widget _varsView(AppController app) {
    const muted = Color(0xFF8B92A1);
    return ValueListenableBuilder<List<VarRow>>(
      valueListenable: app.vars,
      builder: (_, rows, _) {
        if (rows.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              app.isRunning ? tr('log_panel.noVariablesYet') : tr('log_panel.inspectValuesWhileRunningOr'),
              style: const TextStyle(color: muted),
            ),
          );
        }
        final nameW = rows.fold<int>(4, (w, r) => r.name.length > w ? r.name.length : w).clamp(4, 24);
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
          itemCount: rows.length,
          itemExtent: 20,
          itemBuilder: (_, i) {
            final r = rows[i];
            final changed = app.changedVars.contains('${r.scope}|${r.name}');
            final pinned = r.scope.isEmpty && app.pinned.contains(r.name);
            final style = codeStyle.copyWith(fontSize: 12.5, height: 1.4);
            return Tooltip(
              message:
                  '${r.scope.isEmpty ? tr('log_panel.rightClickToPinTo') : ''}${r.name}: ${r.type}'
                  '${r.scope.isEmpty ? tr('log_panel.scriptVariable') : tr('log_panel.inside', {
                          'arg0': r.scope == '<block>' ? tr('log_panel.block977') : tr('log_panel.function', {'arg0': r.scope}),
                        })}'
                  '\n${r.value}',
              waitDuration: const Duration(milliseconds: 600),
              child: GestureDetector(
                onSecondaryTapDown: r.scope.isNotEmpty || app.current == null
                    ? null
                    : (d) async {
                        final v = await showMenu<bool>(
                          context: context,
                          position: RelativeRect.fromLTRB(
                            d.globalPosition.dx,
                            d.globalPosition.dy,
                            d.globalPosition.dx,
                            d.globalPosition.dy,
                          ),
                          items: [
                            PopupMenuItem(
                              value: true,
                              child: Text(
                                pinned ? tr('log_panel.unpinFromMiniPanel') : tr('log_panel.pinToMiniPanel'),
                              ),
                            ),
                          ],
                        );
                        if (v == true) app.togglePinned(r.name);
                      },
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (pinned) TextSpan(text: '📌 ', style: style),
                      TextSpan(
                        text: r.name.padRight(nameW),
                        style: style.copyWith(
                          color: r.scope.isEmpty ? const Color(0xFF6CB6FF) : const Color(0xFFD2A8FF),
                        ),
                      ),
                      TextSpan(
                        text: ' = ',
                        style: style.copyWith(color: muted),
                      ),
                      TextSpan(
                        text: r.value,
                        style: style.copyWith(
                          color: changed ? const Color(0xFFE3A008) : const Color(0xFFD7DAE0),
                          fontWeight: changed ? FontWeight.w700 : null,
                        ),
                      ),
                      if (r.scope.isNotEmpty)
                        TextSpan(
                          text:
                              '   ${r.scope == '<block>' ? tr('log_panel.inBlock') : tr('log_panel.in', {'arg0': r.scope})}',
                          style: style.copyWith(color: muted),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final vars = app.settings.bottomTab == 'vars';
    final files = app.settings.bottomTab == 'files';
    return Container(
      color: const Color(0xFF16181D),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 2, right: 6),
            child: Row(
              children: [
                IconButton(
                  tooltip: app.settings.logCollapsed
                      ? tr('log_panel.expandLog')
                      : tr('log_panel.collapseLog'),
                  icon: Icon(app.settings.logCollapsed ? Icons.expand_less : Icons.expand_more, size: 20),
                  onPressed: app.toggleLog,
                ),
                _tab(tr('log_panel.log'), 'log'),
                const SizedBox(width: 4),
                ValueListenableBuilder<List<VarRow>>(
                  valueListenable: app.vars,
                  builder: (_, v, _) => _tab(
                    v.isEmpty ? tr('log_panel.variables') : tr('log_panel.variables987', {'arg0': v.length}),
                    'vars',
                  ),
                ),
                const SizedBox(width: 4),
                _tab(tr('log_panel.files'), 'files'),
                const Spacer(),
                if (files)
                  ...[]
                else if (vars) ...[
                  IconButton(
                    tooltip: tr('log_panel.copyValues'),
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: app.vars.value.map((r) => '$r').join('\n')));
                      app.notify(
                        tr('block_actions.copied'),
                        tr('log_panel.valuesCopiedToClipboard'),
                        level: 'ok',
                      );
                    },
                  ),
                ] else ...[
                  TextButton(
                    onPressed: () => setState(() => _showActions = !_showActions),
                    child: Text(_showActions ? tr('log_panel.hideActions') : tr('log_panel.showActions')),
                  ),
                  IconButton(
                    tooltip: tr('log_panel.copyLog'),
                    icon: const Icon(Icons.copy, size: 18),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: app.logText()));
                      app.notify(
                        tr('block_actions.copied'),
                        tr('log_panel.logCopiedToClipboard'),
                        level: 'ok',
                      );
                    },
                  ),
                  IconButton(
                    tooltip: tr('log_panel.logFolder'),
                    icon: const Icon(Icons.folder_open, size: 18),
                    onPressed: () => app.openFolder(app.paths.logs),
                  ),
                  IconButton(
                    tooltip: app.clickMap == null
                        ? tr('log_panel.clickMapAvailableAfterA')
                        : tr('log_panel.showWhereTheLastDry'),
                    icon: const Icon(Icons.map_outlined, size: 18),
                    onPressed: app.clickMap == null
                        ? null
                        : () => showClickMap(
                            context,
                            app.clickMap!,
                            onLine: app.current == app.clickMap!.script
                                ? (line) => app.revealLine.value = line
                                : null,
                          ),
                  ),
                  IconButton(
                    tooltip: app.lastProfile == null
                        ? tr('log_panel.runAScriptToSee')
                        : tr('log_panel.showLineAndCommandTimings'),
                    icon: const Icon(Icons.speed, size: 18),
                    onPressed: app.lastProfile == null ? null : () => showProfile(context, app),
                  ),
                  IconButton(
                    tooltip: tr('log_panel.saveReportWithScriptLog'),
                    icon: const Icon(Icons.bug_report_outlined, size: 18),
                    onPressed: app.saveReportNow,
                  ),
                  IconButton(
                    tooltip: tr('history_screen.clear'),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    onPressed: app.clearLog,
                  ),
                ],
              ],
            ),
          ),
          if (!app.settings.logCollapsed && vars) Expanded(child: _varsView(app)),
          if (!app.settings.logCollapsed && files) Expanded(child: FilesView(app: app)),
          if (!app.settings.logCollapsed && !vars && !files)
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: app.logVersion,
                builder: (_, _, _) {
                  final items = _showActions ? app.logs : app.logs.where((e) => e.level != 'action').toList();
                  return ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                    itemCount: items.length,
                    itemExtent: 19,
                    itemBuilder: (_, i) {
                      final e = items[i];
                      // an error of another script: its line is not a line here
                      final own = e.script == null || e.script == app.current;
                      final text = Text(
                        '${e.clock}  ${e.line > 0 && own ? '${e.line}'.padLeft(4) : '    '}  ${e.message}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: codeStyle.copyWith(fontSize: 12.5, height: 1.4, color: _color(e.level)),
                      );
                      final at = e.script;
                      if (at == null || e.line <= 0) return text;
                      return Tooltip(
                        message: tr('log_panel.openAtLine', {'arg0': at, 'arg1': e.line}),
                        waitDuration: const Duration(milliseconds: 600),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(onTap: () => app.showErrorAt(at, e.line), child: text),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
