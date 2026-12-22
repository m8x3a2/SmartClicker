// The "Pictures" page: cut a region of the screen, save pictures, check text
// recognition, ready commands.

import 'dart:io';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../state/app_controller.dart';
import '../../services/ocr_install.dart';
import '../../../core/engine/runtime.dart' show ScriptRuntime;
import '../../../core/storage/storage.dart';
import '../../../core/vision/area_color.dart';
import '../../../core/vision/image.dart';
import '../../../core/vision/paddle_ocr.dart';
import '../../../core/vision/ocr.dart';
import '../../../core/vision/picture_origin.dart';
import '../editor/code_editor.dart';
import 'picture_actions.dart';

const _muted = Color(0xFF8B92A1);

String _paddleRead(String dir, int w, int h, Uint8List bgra) => PaddleOcr.open(dir).read(Bitmap(w, h, bgra));

/// Top-level on purpose: the closure sent to the isolate must hold nothing
/// but these values.
Future<String> _paddleInIsolate(String dir, int w, int h, Uint8List bgra) =>
    Isolate.run(() => _paddleRead(dir, w, h, bgra));

/// "Pictures and text": shows what was just selected on the screen and the
/// saved picture samples; lets the user rename them, try the text
/// recognition and copy ready-made commands.
class VisionPage extends StatelessWidget {
  final AppController app;
  const VisionPage({super.key, required this.app});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ScreenCapture?>(
    valueListenable: app.captured,
    // A new selection starts the page afresh.
    builder: (_, cap, _) => _Vision(app, cap, key: ObjectKey(cap)),
  );
}

class _Vision extends StatefulWidget {
  final AppController app;
  final ScreenCapture? capture;
  const _Vision(this.app, this.capture, {super.key});

  @override
  State<_Vision> createState() => _VisionState();
}

class _VisionState extends State<_Vision> {
  static const _fresh = '\u0000fresh';
  List<String> _names = [];
  String? _sel; // _fresh, a saved picture name or null
  Bitmap? _bitmap;
  Uint8List? _png;
  late final int? _captureAverage;

  /// Where the shown picture was cut from (screen px), if known.
  ({int x, int y, int w, int h})? _origin;
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _want = TextEditingController();
  String? _nameError;
  String _text = '';
  String _ocrNote = '';
  bool _busy = false;
  int _job = 0;
  double? _install; // download progress
  String _installNote = '';

  AppController get app => widget.app;
  String get _dir => app.paths.files;
  String get _ocrDir => app.paths.ocr;
  File _file(String name) => File('$_dir${Platform.pathSeparator}$name.png');
  bool get _isFresh => _sel == _fresh;
  bool get _paddleReady => PaddleOcr.installed(_ocrDir);

  @override
  void initState() {
    super.initState();
    final pixels = widget.capture?.image.bgra;
    _captureAverage = pixels != null && pixels.length >= 4 ? areaColor(pixels) : null;
    app.picturesChanged.addListener(_onPicturesChanged);
    _reload();
    _select(widget.capture != null ? _fresh : (_names.isEmpty ? null : _names.first));
  }

  @override
  void dispose() {
    app.picturesChanged.removeListener(_onPicturesChanged);
    _nameFocus.dispose();
    _name.dispose();
    _want.dispose();
    super.dispose();
  }

  /// Renamed / replaced / deleted (also from the controller): show the
  /// list and the selected picture anew.
  void _onPicturesChanged() {
    if (!mounted) return;
    _reload();
    final keep = _sel == _fresh || _names.contains(_sel);
    _select(keep ? _sel : (widget.capture != null ? _fresh : (_names.isEmpty ? null : _names.first)));
  }

  void _reload() {
    final dir = Directory(_dir)..createSync(recursive: true);
    _names = dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.png')).map((f) {
      final n = f.path.replaceAll('\\', '/').split('/').last;
      return n.substring(0, n.length - 4);
    }).toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  String _freeName() {
    var n = 1;
    while (_names.any((x) => x.toLowerCase() == builtinTr('vision_screen.picture', {'arg0': n}))) {
      n++;
    }
    return builtinTr('vision_screen.picture', {'arg0': n});
  }

  void _select(String? sel) {
    _sel = sel;
    _nameError = null;
    _text = '';
    _ocrNote = '';
    _want.text = '';
    _bitmap = null;
    _png = null;
    _origin = null;
    try {
      if (sel == _fresh) {
        final cap = widget.capture!;
        _bitmap = cap.image;
        _origin = (x: cap.x, y: cap.y, w: cap.w, h: cap.h);
        _png = pngEncode(_bitmap!, text: originText(cap.x, cap.y, cap.w, cap.h));
        _name.text = _freeName();
      } else if (sel != null) {
        _png = _file(sel).readAsBytesSync();
        _bitmap = pngDecode(_png!);
        _origin = pictureOrigin(_png!);
        _name.text = sel;
      }
    } catch (e) {
      _ocrNote = tr('vision_screen.cannotOpenPicture', {'arg0': e});
    }
    if (mounted) setState(() {});
    _recognize();
  }

  Future<void> _recognize() async {
    final img = _bitmap;
    if (img == null) return;
    final engine = app.settings.ocrEngine;
    if (engine == 'paddle' && !_paddleReady) {
      setState(() {
        _text = '';
        _ocrNote = tr('vision_screen.accurateOcrIsNotInstalled');
      });
      return;
    }
    final job = ++_job;
    setState(() {
      _busy = true;
      _ocrNote = '';
    });
    final sw = Stopwatch()..start();
    String text, note;
    try {
      if (engine == 'paddle') {
        text = await _paddleInIsolate(_ocrDir, img.w, img.h, img.bgra);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        text = ocrBitmap(app.backend, img);
      }
      note = text.isEmpty
          ? tr('vision_screen.noTextFoundMs', {'arg0': sw.elapsedMilliseconds})
          : tr('vision_screen.recognizedInMs', {'arg0': sw.elapsedMilliseconds});
    } catch (e) {
      text = '';
      note = '$e';
    }
    if (!mounted || job != _job) return;
    setState(() {
      _busy = false;
      _text = text;
      _ocrNote = note;
      if (_want.text.isEmpty && text.isNotEmpty) {
        _want.text = text.split('\n').first.trim();
      }
    });
  }

  void _setEngine(String e) {
    app.settings.ocrEngine = e;
    app.settings.ocrChosen = true;
    app.saveSettings();
    setState(() {});
    _recognize();
  }

  Future<void> _installPaddle() async {
    setState(() {
      _install = 0;
      _installNote = '';
    });
    try {
      await installPaddle(_ocrDir, (done, file) {
        if (mounted) setState(() => _install = done);
      });
      _installNote = tr('vision_screen.installedWorksOffline');
    } catch (e) {
      _installNote = tr('clipboard.failed', {'arg0': e});
    }
    if (!mounted) return;
    setState(() => _install = null);
    _recognize();
  }

  void _importPaddle() {
    final path = app.backend.pickFile(
      save: false,
      title: tr('vision_screen.paddleocrPackageForSmartclickerZip'),
      ext: 'zip',
    );
    if (path == null) return;
    try {
      final lost = importPaddleZip(_ocrDir, path);
      _installNote = lost.isEmpty
          ? tr('vision_screen.installedFromFile')
          : tr('vision_screen.missingFromArchive', {'arg0': lost.join(', ')});
    } catch (e) {
      _installNote = tr('vision_screen.cannotReadFile', {'arg0': e});
    }
    setState(() {});
    _recognize();
  }

  String? _checkName(String raw, {String? except}) {
    final err = ScriptStore.validateName(raw, allowPath: false);
    if (err != null) return err;
    final n = raw.trim().toLowerCase();
    if (_names.any((x) => x.toLowerCase() == n && x != except)) {
      return tr('vision_screen.nameAlreadyTaken');
    }
    return null;
  }

  Future<void> _saveOrRename() async {
    final fresh = _isFresh;
    final old = fresh ? null : _sel;
    final name = _name.text.trim();
    if (!fresh && name == old) return;
    final err = _checkName(_name.text, except: old);
    if (err != null) {
      setState(() => _nameError = err);
      return;
    }
    if (!fresh) {
      // Scripts that use the picture are fixed only after confirmation.
      final text = _text, note = _ocrNote, want = _want.text;
      if (!await renamePictureWithScripts(context, app, old!, name) || !mounted) return;
      _reload();
      _sel = name;
      setState(() {
        _text = text;
        _ocrNote = note;
        _want.text = want;
      });
      return;
    }
    try {
      _file(name).writeAsBytesSync(_png!);
    } catch (e) {
      setState(() => _nameError = '$e');
      return;
    }
    _reload();
    final text = _text, note = _ocrNote, want = _want.text;
    _sel = name;
    _nameError = null;
    setState(() {
      _text = text;
      _ocrNote = note;
      _want.text = want;
    });
    _copy(
      'click_image("$name")',
      fresh ? tr('vision_screen.pictureSaved') : tr('picture_actions.pictureRenamed'),
    );
  }

  /// Deleting warns which scripts use the picture; the list is refreshed by
  /// [_onPicturesChanged].
  Future<void> _delete(String name) => deletePictureAsk(context, app, name);

  /// Right click on a saved picture.
  Future<void> _menu(String n, Offset at) async {
    final choice = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy),
      items: [
        PopupMenuItem(value: 'uses', child: Text(tr('vision_screen.findReferences'))),
        PopupMenuItem(value: 'rename', child: Text(tr('notes_pane.rename'))),
        PopupMenuItem(value: 'replace', child: Text(tr('vision_screen.replaceWithCapture'))),
        PopupMenuItem(value: 'delete', child: Text(tr('guard_tab.delete'))),
      ],
    );
    if (!mounted) return;
    switch (choice) {
      case 'uses':
        showPictureUses(context, app, n);
      case 'rename':
        _select(n);
        _nameFocus.requestFocus();
        _name.selection = TextSelection(baseOffset: 0, extentOffset: _name.text.length);
      case 'replace':
        app.replacePicture(n);
      case 'delete':
        _delete(n);
    }
  }

  void _copy(String code, [String? title]) {
    title ??= tr('block_actions.copied');
    Clipboard.setData(ClipboardData(text: code));
    app.notify(title, tr('vision_screen.copied', {'arg0': code}), level: 'ok');
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('vision_screen.picturesAndTextOnScreen'),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ),
              FilledButton.icon(
                icon: const Icon(Icons.crop_free, size: 18),
                label: Text(tr('command_palette.selectRegion')),
                onPressed: () => app.startPick('region'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: 230, child: _list()),
              const VerticalDivider(width: 1),
              Expanded(child: _sel == null ? _empty() : _details()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _empty() => Center(
    child: Padding(
      padding: EdgeInsets.all(32),
      child: Text(
        tr('vision_screen.selectAScreenRegionTo'),
        textAlign: TextAlign.center,
        style: TextStyle(color: _muted, height: 1.45),
      ),
    ),
  );

  Widget _list() => ListView(
    padding: const EdgeInsets.symmetric(vertical: 6),
    children: [
      if (widget.capture != null)
        ListTile(
          dense: true,
          selected: _isFresh,
          leading: const Icon(Icons.crop_free, size: 18),
          title: Text(tr('vision_screen.latestSelection')),
          subtitle: Text(
            '${widget.capture!.w} × ${widget.capture!.h} px',
            style: const TextStyle(fontSize: 11.5),
          ),
          onTap: () => _select(_fresh),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                tr('vision_screen.savedPictures', {'arg0': _names.length}),
                style: const TextStyle(fontSize: 11.5, color: _muted, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.folder_open, size: 18),
              tooltip: tr('vision_screen.openPicturesFolder'),
              visualDensity: VisualDensity.compact,
              onPressed: () => app.openFolder(_dir),
            ),
          ],
        ),
      ),
      if (_names.isEmpty)
        Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 12, 0),
          child: Text(
            tr('vision_screen.selectAButtonOrIcon'),
            style: TextStyle(color: _muted, fontSize: 12, height: 1.35),
          ),
        ),
      for (final n in _names)
        GestureDetector(
          onSecondaryTapDown: (d) => _menu(n, d.globalPosition),
          child: ListTile(
            dense: true,
            selected: _sel == n,
            leading: const Icon(Icons.image_outlined, size: 18),
            title: Text(n, overflow: TextOverflow.ellipsis),
            onTap: () => _select(n),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              tooltip: tr('guard_tab.delete'),
              visualDensity: VisualDensity.compact,
              onPressed: () => _delete(n),
            ),
          ),
        ),
    ],
  );

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      t,
      style: const TextStyle(fontSize: 11.5, color: _muted, fontWeight: FontWeight.w600),
    ),
  );

  Widget _cmd(String code, String hint) => Tooltip(
    message: hint,
    child: ActionChip(
      label: Text(code, style: codeStyle.copyWith(fontSize: 12.5), overflow: TextOverflow.ellipsis),
      avatar: const Icon(Icons.copy, size: 15),
      onPressed: () => _copy(code),
    ),
  );

  Widget _averageColorRow(int rgb) {
    final hex = ScriptRuntime.hex(rgb);
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: Color(0xFF000000 | rgb),
            border: Border.all(color: Colors.white38),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Text(tr('vision.averageColor'), style: const TextStyle(color: _muted, fontSize: 12.5)),
        Text(hex, style: codeStyle.copyWith(fontSize: 12.5)),
        TextButton.icon(
          icon: const Icon(Icons.copy, size: 16),
          label: Text(tr('vision.copyColor')),
          onPressed: () => _copy(hex, tr('vision.colorCopied')),
        ),
      ],
    );
  }

  /// same / region_diff for the picture [name] at the place it was cut from,
  /// and a line for a neural network: the name, the place and the size.
  List<Widget> _compareCommands(String name) {
    final o = _origin;
    if (o == null) {
      return [_cmd('same("$name", x, y)', tr('vision_screen.originalLocationUnknownEnterX'))];
    }
    final xy = app.formatXY(o.x, o.y);
    final s = app.backend.screenSize();
    return [
      _cmd('same("$name", $xy)', tr('vision_screen.trueForAMatchFalse')),
      _cmd('if (!same("$name", $xy)) {  }', tr('vision_screen.runAnActionIfThe')),
      _cmd('region_diff("$name", $xy)', tr('vision_screen.percentageOfPixelsThatDiffer')),
      _cmd(
        tr('vision_screen.picturePxCapturedAtX', {
          'arg0': name,
          'arg1': o.w,
          'arg2': o.h,
          'arg3': o.x,
          'arg4': o.y,
          'arg5': o.w,
          'arg6': o.h,
          'arg7': s.w,
          'arg8': s.h,
        }),
        tr('vision_screen.copyThisIntoAnAi'),
      ),
    ];
  }

  Widget _details() {
    final cap = widget.capture;
    final fresh = _isFresh;
    final img = _bitmap;
    final average = fresh ? _captureAverage : null;
    final engine = app.settings.ocrEngine;
    final area = fresh ? app.formatRegion(cap!.x, cap.y, cap.w, cap.h) : '';
    final want = _want.text.trim().replaceAll('"', "'");
    final name = _name.text.trim();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF14161B),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white12),
            ),
            padding: const EdgeInsets.all(8),
            child: _png == null
                ? const Center(
                    child: Text('—', style: TextStyle(color: _muted)),
                  )
                : Image.memory(
                    _png!,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    filterQuality: FilterQuality.medium,
                  ),
          ),
          const SizedBox(height: 6),
          Text(
            img == null
                ? ''
                : fresh
                ? tr('vision_screen.screenRegionXYWidth', {
                    'arg0': cap!.x,
                    'arg1': cap.y,
                    'arg2': cap.w,
                    'arg3': cap.h,
                  })
                : tr('vision_screen.savedImagePx', {'arg0': img.w, 'arg1': img.h}),
            style: const TextStyle(color: _muted, fontSize: 12.5),
          ),
          if (average != null) _averageColorRow(average),
          _label(fresh ? tr('vision_screen.saveAsSearchTemplate') : tr('vision_screen.pictureName')),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 280,
                child: TextField(
                  controller: _name,
                  focusNode: _nameFocus,
                  decoration: InputDecoration(
                    isDense: true,
                    border: const OutlineInputBorder(),
                    errorText: _nameError,
                    hintText: tr('vision_screen.eGStartButton'),
                  ),
                  onChanged: (_) => setState(() => _nameError = null),
                  onSubmitted: (_) => _saveOrRename(),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: (!fresh && name == _sel) || name.isEmpty ? null : _saveOrRename,
                child: Text(fresh ? tr('autorun_screen.save') : tr('notes_pane.rename')),
              ),
            ],
          ),
          if (!fresh && _sel != null) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.manage_search, size: 18),
                  label: Text(tr('vision_screen.references', {'arg0': app.pictureUses(_sel!).length})),
                  onPressed: () => showPictureUses(context, app, _sel!),
                ),
                Tooltip(
                  message: tr('vision_screen.dragToSelectAReplacement'),
                  child: TextButton.icon(
                    icon: const Icon(Icons.crop_free, size: 18),
                    label: Text(tr('vision_screen.replaceWithCapture')),
                    onPressed: app.busy ? null : () => app.replacePicture(_sel!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _cmd('click_image("$_sel")', tr('vision_screen.clickImageIfVisible')),
                _cmd('click_image("$_sel", timeout: 10s)', tr('vision_screen.waitUpToSecondsAnd')),
                _cmd('wait_image("$_sel", timeout: 10s)', tr('vision_screen.waitForImage')),
                _cmd('find_image("$_sel")', tr('vision_screen.imageLocationXYOr')),
                _cmd('click_image("$_sel", scale: "auto")', tr('vision_screen.findEvenAtADifferent')),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              tr('vision_screen.compareInPlace'),
              style: TextStyle(color: _muted.withValues(alpha: 0.9), fontSize: 12),
            ),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 6, children: _compareCommands(_sel!)),
          ],
          _label(tr('vision_screen.textRecognition')),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final e in ocrEngineLabels.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: engine == e.key,
                  onSelected: (_) => _setEngine(e.key),
                ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 18),
                tooltip: tr('vision_screen.recognizeAgain'),
                onPressed: _busy ? null : _recognize,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              tr('vision_screen.scriptsAlsoUseThisMethod'),
              style: TextStyle(color: _muted, fontSize: 12, height: 1.35),
            ),
          ),
          if (engine == 'paddle' && !_paddleReady) _installBox(),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 54, maxHeight: 130),
            decoration: BoxDecoration(color: const Color(0xFF1B1D23), borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.all(10),
            child: _busy
                ? Row(
                    children: [
                      SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                      SizedBox(width: 10),
                      Text(tr('vision_screen.reading'), style: TextStyle(color: _muted)),
                    ],
                  )
                : SingleChildScrollView(
                    child: SelectableText(
                      _text.isEmpty ? tr('ask_dialog.empty') : _text,
                      style: codeStyle.copyWith(fontSize: 13.5, color: _text.isEmpty ? _muted : null),
                    ),
                  ),
          ),
          if (_ocrNote.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_ocrNote, style: const TextStyle(color: _muted, fontSize: 12)),
            ),
          if (fresh) ...[
            _label(tr('vision_screen.clickACommandToCopy')),
            SizedBox(
              width: 420,
              child: TextField(
                controller: _want,
                decoration: InputDecoration(
                  isDense: true,
                  border: OutlineInputBorder(),
                  labelText: tr('vision_screen.textToFindInThis'),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (want.isNotEmpty) ...[
                  _cmd('text_in($area, "$want")', tr('vision_screen.trueIfTextIsVisible')),
                  _cmd('wait_text($area, "$want", timeout: 30s)', tr('vision_screen.waitUpToSecondsFor')),
                ],
                _cmd('read_text($area)', tr('vision_screen.allTextInRegion')),
                _cmd('read_number($area)', tr('vision_screen.numberInRegionEG')),
                if (average != null) _cmd('avg_color($area)', tr('vision.averageColorCommand')),
                _cmd(area, tr('vision_screen.coordinatesOnlyXYWidth')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _installBox() => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: const Color(0xFF2B3A55), borderRadius: BorderRadius.circular(8)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('vision_screen.installPaddleocrOnceAboutMb', {'arg0': paddleDownloadMb(_ocrDir)}),
          style: const TextStyle(fontSize: 12.5, height: 1.35),
        ),
        const SizedBox(height: 8),
        if (_install != null) ...[
          LinearProgressIndicator(value: _install),
          const SizedBox(height: 4),
          Text(
            tr('vision_screen.downloading', {'arg0': (_install! * 100).round()}),
            style: const TextStyle(fontSize: 12),
          ),
        ] else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.download, size: 18),
                label: Text(tr('vision_screen.downloadAndInstall')),
                onPressed: _installPaddle,
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.folder_zip_outlined, size: 18),
                label: Text(tr('vision_screen.fromZipOffline')),
                onPressed: _importPaddle,
              ),
            ],
          ),
        if (_installNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(_installNote, style: const TextStyle(fontSize: 12.5)),
          ),
      ],
    ),
  );
}
