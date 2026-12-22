// The "Tools" page: cursor coordinates and colour, take a point or a region with a click.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_controller.dart';
import 'landmarks_row.dart';
import '../../../platform/backend.dart';
import '../editor/code_editor.dart';
import '../widgets/page_parts.dart';

class ToolsPage extends StatefulWidget {
  final AppController app;
  const ToolsPage({super.key, required this.app});

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  List<WindowInfo> _windows = [];
  String _system = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    final b = widget.app.backend;
    final s = b.screenSize();
    final battery = b.batteryLevel();
    final charging = b.isCharging();
    setState(() {
      _windows = b.windows();
      _system = [
        tr('tools_screen.screen', {'arg0': s.w, 'arg1': s.h}),
        tr('tools_screen.battery', {'arg0': battery == null ? tr('reports.no') : '$battery%'}),
        tr('tools_screen.acPower', {
          'arg0': charging == null
              ? tr('tools_screen.unknown')
              : (charging ? tr('reports.yes') : tr('reports.no')),
        }),
        tr('tools_screen.network', {
          'arg0': b.networkConnected() ? tr('tools_screen.connected') : tr('reports.no'),
        }),
        tr('tools_screen.platform', {'arg0': b.name}),
      ].join('   ·   ');
    });
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    widget.app.notify(tr('block_actions.copied'), text, level: 'ok');
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final pick = app.settings.pickKey.toUpperCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageHeader(
          tr('command_palette.tools'),
          actions: [
            OutlinedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: Text(tr('search_dialog.refresh')),
            ),
          ],
        ),
        // The whole page scrolls: the list of windows is long, a box of its
        // own was too small.
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ValueListenableBuilder<CursorInfo?>(
                      valueListenable: app.cursor,
                      builder: (_, c, _) => Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Color(0xFF000000 | (c?.color ?? 0)),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white24),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c == null
                                      ? tr('tools_screen.cursor')
                                      : tr('tools_screen.cursorPxColor', {
                                          'arg0': c.x,
                                          'arg1': c.y,
                                          'arg2': c.px.toStringAsFixed(2),
                                          'arg3': c.py.toStringAsFixed(2),
                                          'arg4': c.hex,
                                        }),
                                  style: codeStyle.copyWith(fontSize: 15),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tr('tools_screen.pointAtALocationIn', {'arg0': pick}),
                                  style: const TextStyle(color: mutedText, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 20, 0),
                child: Row(
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: app.busy ? null : app.startPick,
                      icon: const Icon(Icons.ads_click),
                      label: Text(tr('command_palette.pickCoordinates')),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: tr('tools_screen.clickToCopyRrggbbAnd'),
                      onPressed: app.busy ? null : () => app.startPick('color'),
                      icon: const Icon(Icons.colorize_outlined),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(tr('tools_screen.freezeScreen')),
                      tooltip: tr('tools_screen.pickFromAStillImage'),
                      selected: app.settings.pickFreeze,
                      onSelected: (v) {
                        app.settings.pickFreeze = v;
                        app.saveSettings();
                      },
                    ),
                    const SizedBox(width: 8),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: Text(tr('tools_screen.screen1434')),
                          tooltip: tr('tools_screen.copyScreenCoordinatesOnly'),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text(tr('tools_screen.window')),
                          tooltip: tr('tools_screen.copyWithWindowWindowClick'),
                        ),
                      ],
                      selected: {app.settings.pickFromWindow},
                      onSelectionChanged: (v) {
                        app.settings.pickFromWindow = v.first;
                        app.saveSettings();
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        app.settings.pickFromWindow
                            ? tr('tools_screen.clickAPointToCopy', {'arg0': _clickNote(app)})
                            : tr('tools_screen.clickAPointToCopy1439', {
                                'arg0': app.settings.recPercent
                                    ? tr('tools_screen.percentages')
                                    : tr('tools_screen.pixels'),
                                'arg1': _clickNote(app),
                              }),
                        style: const TextStyle(color: mutedText, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 20, 0),
                child: Row(
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: app.busy ? null : () => app.startPick('region'),
                      icon: const Icon(Icons.crop_free),
                      label: Text(tr('command_palette.selectRegion')),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      onPressed: () => app.openPage('vision'),
                      icon: const Icon(Icons.image_search),
                      label: Text(tr('help_screen.picturesAndText')),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tr('tools_screen.dragToSelectARegion'),
                        style: TextStyle(color: mutedText, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              LandmarksRow(app: app),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 20, 2),
                child: Text(_system, style: const TextStyle(color: mutedText)),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 4, 20, 6),
                child: Text(
                  tr('tools_screen.windowsMayBlockInputTo'),
                  style: TextStyle(color: mutedText, fontSize: 12.5),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 20, 4),
                child: Text(
                  tr('tools_screen.openWindowsClickToCopy', {'arg0': _windows.length}),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              for (final w in _windows)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.web_asset, size: 18),
                    title: Text(w.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${w.process}   ·   ${w.x}, ${w.y}   ${w.w} × ${w.h}',
                      style: const TextStyle(color: mutedText),
                    ),
                    onTap: () => _copy(w.process),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ schedule

/// Whether the pick click reaches the program under the cursor.
String _clickNote(AppController app) => app.settings.pickFreeze
    ? tr('tools_screen.theScreenFreezesWhilePicking')
    : tr('tools_screen.theTargetProgramWillAlso');
