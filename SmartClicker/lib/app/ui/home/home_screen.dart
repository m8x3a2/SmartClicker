// Main window: navigation rail, pages, the "pick a point" banner and toasts.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/l10n.dart';
import '../../state/app_controller.dart';
import '../editor/code_editor.dart';
import '../mini_panel/mini_panel.dart';
import '../tools/tools_screen.dart';
import '../autorun/autorun_screen.dart';
import '../history/history_screen.dart';
import '../help/help_screen.dart';
import '../settings/quick_settings.dart';
import '../settings/settings_screen.dart';
import '../vision/vision_screen.dart';
import '../widgets/status_colors.dart';
import '../scripts/ask_dialog.dart';
import '../scripts/batch_summary.dart';
import '../scripts/run_script_fix_dialog.dart';
import '../scripts/scripts_screen.dart';
import 'external_change_banner.dart';
import '../clipboard/clipboard_screen.dart';
import 'file_ask_banner.dart';
import 'external_run_banner.dart';
import 'command_palette.dart';
import '../scripts/search_dialog.dart';
import 'safety_banner.dart';

class HomePage extends StatefulWidget {
  final AppController app;
  const HomePage({super.key, required this.app});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _page = 0;

  @override
  void initState() {
    super.initState();
    widget.app.pageRequest.addListener(_onPageRequest);
    widget.app.batchSummary.addListener(_onBatchSummary);
    widget.app.askHandler =
        (script, asks, initial) => showAskDialog(context, script, asks, initial);
    widget.app.runScriptFixHandler = (fixes) => showRunScriptFixDialog(context, fixes);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  bool _dialogOpen = false;

  /// Ctrl+K — the command palette, Ctrl+Shift+F — search in all scripts:
  /// they work whatever has the keyboard focus (after a deleted script or a
  /// closed window nothing may have it, and Shortcuts would not hear them).
  bool _onKey(KeyEvent e) {
    if (e is! KeyDownEvent || _dialogOpen || widget.app.compact) return false;
    final k = HardwareKeyboard.instance;
    if (!k.isControlPressed || k.isAltPressed || k.isMetaPressed) return false;
    if (ModalRoute.of(context)?.isCurrent == false) return false;
    // On Windows a Russian layout can report И instead of B. Keep Latin
    // layouts (including non-QWERTY ones) logical and fall back for Cyrillic.
    final cyrillic = e.logicalKey.keyId >= 0x400 && e.logicalKey.keyId <= 0x52f;
    bool matches(LogicalKeyboardKey logical, PhysicalKeyboardKey physical) =>
        e.logicalKey == logical || (cyrillic && e.physicalKey == physical);
    final app = widget.app;
    if (_page == 0 && !k.isShiftPressed && app.current != null) {
      if (matches(LogicalKeyboardKey.keyB, PhysicalKeyboardKey.keyB)) {
        app.setEditorView(switch (app.settings.editorView) {
          'code' => 'blocks',
          'blocks' => 'split',
          _ => 'code',
        });
        return true;
      }
      if (matches(LogicalKeyboardKey.keyS, PhysicalKeyboardKey.keyS)) {
        app.save();
        return true;
      }
    }
    final Future<void> Function()? open = switch (k.isShiftPressed) {
      false when matches(LogicalKeyboardKey.keyK, PhysicalKeyboardKey.keyK) => () =>
          showCommandPalette(context, widget.app, (i) => setState(() => _page = i)),
      true when matches(LogicalKeyboardKey.keyF, PhysicalKeyboardKey.keyF) => () => showScriptSearch(context, widget.app),
      _ => null,
    };
    if (open == null) return false;
    _dialogOpen = true;
    open().whenComplete(() => _dialogOpen = false);
    return true;
  }

  @override
  void dispose() {
    widget.app.pageRequest.removeListener(_onPageRequest);
    widget.app.batchSummary.removeListener(_onBatchSummary);
    widget.app.askHandler = null;
    widget.app.runScriptFixHandler = null;
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  static const _visionPage = 5;
  static const _clipboardPage = 6;

  /// A dry run of a folder is over: show its summary.
  void _onBatchSummary() {
    final s = widget.app.batchSummary.value;
    if (s == null || !mounted) return;
    widget.app.batchSummary.value = null;
    if (widget.app.compact) widget.app.setCompact(false);
    widget.app.restoreFromTray();
    showBatchSummary(context, widget.app, s);
  }

  /// E.g. a region has just been selected on the screen: show it.
  void _onPageRequest() {
    final p = widget.app.pageRequest.value;
    if (p == null || !mounted) return;
    widget.app.pageRequest.value = null;
    if (p == 'vision') setState(() => _page = _visionPage);
    if (p == 'scripts') setState(() => _page = 0);
    if (p == 'clipboard') setState(() => _page = _clipboardPage);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    app.trackCursor = _page == 1;
    final full = _full(app);
    return Scaffold(
      body: ListenableBuilder(
        listenable: app,
        child: full,
        // In mini-panel mode the normal interface stays alive (editor state,
        // scroll positions) but is hidden and laid out at a fixed size.
        builder: (context, child) {
          final compact = app.compact;
          return Stack(
            children: [
              Positioned.fill(
                child: Offstage(
                  offstage: compact,
                  child: ExcludeFocus(
                    excluding: compact,
                    child: OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: compact ? 1120 : null,
                      maxWidth: compact ? 1120 : null,
                      minHeight: compact ? 640 : null,
                      maxHeight: compact ? 640 : null,
                      child: child,
                    ),
                  ),
                ),
              ),
              if (compact)
                Positioned.fill(
                  child: Overlay.wrap(
                    clipBehavior: Clip.none,
                    child: MiniPanel(app: app),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// How many strips are shown above the pages (see SafetyBanner,
  /// ExternalChangeBanner, FileAskBanner, ExternalRunBanner).
  static int _strips(AppController app) => [
        app.safeMode || app.automationOff || app.automationWaitSec > 0,
        app.externalText != null && app.current != null,
        app.fileAsk != null,
        app.runFromOutside,
      ].where((v) => v).length;

  void _palette(AppController app) {
    if (_dialogOpen) return;
    _dialogOpen = true;
    showCommandPalette(context, app, (i) => setState(() => _page = i))
        .whenComplete(() => _dialogOpen = false);
  }

  Widget _full(AppController app) {
    return Stack(
        children: [
          Row(
            children: [
              NavigationRail(
                selectedIndex: _page,
                onDestinationSelected: (i) => setState(() => _page = i),
                labelType: NavigationRailLabelType.all,
                minWidth: 96,
                destinations: [
                  NavigationRailDestination(
                      icon: const Icon(Icons.code), label: Text(tr('nav.scripts'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.my_location), label: Text(tr('nav.tools'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.schedule), label: Text(tr('nav.autorun'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.history), label: Text(tr('nav.history'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.menu_book), label: Text(tr('nav.help'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.image_search), label: Text(tr('nav.pictures'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.content_paste), label: Text(tr('nav.clipboard'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.settings), label: Text(tr('nav.settings'))),
                ],
                trailingAtBottom: true,
                trailing: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                          tooltip: tr('nav.quickSettings.tip'),
                          icon: const Icon(Icons.tune),
                          onPressed: () => showQuickSettings(context, app),
                        ),
                        IconButton(
                          tooltip: tr('nav.palette.tip'),
                          icon: const Icon(Icons.bolt),
                          onPressed: () => _palette(app),
                        ),
                      ]),
                      IconButton(
                        tooltip: tr('nav.mini.tip'),
                        icon: const Icon(Icons.picture_in_picture_alt),
                        onPressed: () => app.setCompact(true),
                      ),
                    ],
                  ),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    SafetyBanner(app: app),
                    ExternalChangeBanner(app: app),
                    FileAskBanner(app: app),
                    ExternalRunBanner(app: app),
                    Expanded(
                      child: IndexedStack(
                        index: _page,
                        children: [
                          // Keep tooltip and other overlay semantics with
                          // their page when the IndexedStack hides the page.
                          // Flutter's Windows bridge can crash on orphaned
                          // nodes (flutter/flutter#175041).
                          for (final page in [
                            ScriptsPage(app: app),
                            ToolsPage(app: app),
                            SchedulePage(app: app),
                            HistoryPage(app: app),
                            HelpPage(app: app),
                            VisionPage(app: app),
                            ClipboardPage(app: app),
                            SettingsPage(app: app),
                          ])
                            Overlay.wrap(clipBehavior: Clip.none, child: page),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 10,
            left: 110,
            right: 390,
            child: ListenableBuilder(
              listenable: app,
              builder: (_, _) => app.picking
                  ? Center(child: _PickBanner(app))
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: ListenableBuilder(
              listenable: app,
              // Below the strips with buttons (safe mode, a file asks to run…):
              // a toast must not cover them — when it disappears by itself, a
              // click meant for its cross would hit a button of the strip.
              builder: (_, _) => Padding(
                padding: EdgeInsets.only(top: 54.0 * _strips(app)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final t in app.toasts.reversed.take(4)) _Toast(app, t),
                  ],
                ),
              ),
            ),
          ),
        ],
    );
  }
}

class _PickBanner extends StatelessWidget {
  final AppController app;
  const _PickBanner(this.app);

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(8),
      color: const Color(0xFF2B3A55),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.ads_click, size: 18),
            const SizedBox(width: 10),
            Flexible(
              child: ValueListenableBuilder<CursorInfo?>(
                valueListenable: app.cursor,
                builder: (_, c, _) => Text(
                  c == null
                      ? app.pickHint
                      : app.pickMode != 'point'
                          ? '${app.pickHint}   ·   ${c.x}, ${c.y}'
                          : tr('home.pick.live', {
                              'x': c.x,
                              'y': c.y,
                              'px': c.px.toStringAsFixed(2),
                              'py': c.py.toStringAsFixed(2),
                              'color': c.hex,
                            }),
                  style: codeStyle.copyWith(fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
                onPressed: app.cancelPick, child: Text(tr('home.pick.cancel'))),
          ],
        ),
      ),
    );
  }
}

class _Toast extends StatelessWidget {
  final AppController app;
  final AppNotification n;
  const _Toast(this.app, this.n);

  @override
  Widget build(BuildContext context) {
    final color = levelColor(n.level);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF2A2D36),
        child: Container(
          width: 360,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border(left: BorderSide(color: color, width: 4)),
          ),
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (n.body.isNotEmpty)
                      Text(n.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 12.5, color: Color(0xFFB4B9C5))),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16),
                visualDensity: VisualDensity.compact,
                onPressed: () => app.dismissToast(n),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
