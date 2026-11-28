// The "New script" dialog: empty script or a template with its fields.
// "Select region" closes the dialog for the pick and opens it again with the
// same fields (new_script_draft.dart).

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../platform/backend.dart' show Rect4;
import '../../l10n/l10n.dart';
import '../../state/app_controller.dart';
import '../../templates/script_templates.dart';
import '../editor/code_editor.dart';
import 'new_script_draft.dart';

const _muted = Color(0xFF8B92A1);

/// A wizard closed for "Select region" and waiting for the rectangle.
class _PickWait {
  final done = Completer<void>();
  bool cancelled = false;
}

_PickWait? _waiting;

/// "New script": pick a template, fill in its blanks, see the code.
Future<void> showNewScript(BuildContext context, AppController app,
    {String where = ''}) async {
  // The wizard is already open, only hidden for a region: cancel the pick,
  // it comes back with its fields.
  final waiting = _waiting;
  if (waiting != null) {
    waiting.cancelled = true;
    app.cancelPick();
    return waiting.done.future;
  }
  final nav = Navigator.of(context, rootNavigator: true);
  final draft = NewScriptDraft();
  try {
    while (nav.mounted) {
      final ctx = nav.context;
      if (!ctx.mounted) break;
      final route = DialogRoute<RegionPickRequest>(
        context: ctx,
        // Keep the editor and its popup semantics inside this route as the
        // wizard closes for capture and opens again.
        builder: (_) => Overlay.wrap(
          clipBehavior: Clip.none,
          child: _NewScriptDialog(app: app, where: where, draft: draft),
        ),
      );
      final request = await nav.push(route);
      if (request == null) {
        await route.completed;
        break; // created or closed
      }
      final wait = _waiting = _PickWait();
      Rect4? rect;
      try {
        await route.completed;
        if (!wait.cancelled && nav.mounted) rect = await app.pickScreenRegion();
      } finally {
        _waiting = null;
        wait.done.complete();
      }
      if (rect != null) {
        draft.applyRegion(request, app.formatRegion(rect.x, rect.y, rect.w, rect.h));
      }
      // Another pick may have replaced ours: the wizard comes back after it.
      while (app.picking && nav.mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (app.compact) app.setCompact(false);
    }
  } finally {
    draft.dispose();
  }
}

class _NewScriptDialog extends StatefulWidget {
  final AppController app;
  final String where;
  final NewScriptDraft draft;
  const _NewScriptDialog({required this.app, required this.where, required this.draft});

  @override
  State<_NewScriptDialog> createState() => _NewScriptDialogState();
}

class _NewScriptDialogState extends State<_NewScriptDialog> {
  final _code = CodeController();
  final _noLine = ValueNotifier<int>(0);
  late final List<String> _pictures = widget.app.pictureNames();

  NewScriptDraft get _d => widget.draft;
  int get _index => _d.index;
  TextEditingController get _name => _d.name;
  Map<String, TextEditingController> get _fields => _d.fields;

  ScriptTemplate get _t => _d.template;

  @override
  void initState() {
    super.initState();
    _update();
  }

  @override
  void dispose() {
    _code.dispose();
    _noLine.dispose();
    super.dispose();
  }

  void _select(int i) {
    _d.select(i);
    _update();
  }

  Map<String, String> get _values => _d.values;

  /// "Select region": the dialog closes, the screen is free for the pick;
  /// the same dialog comes back with the coordinates in the field.
  void _pickRegion(TemplateParam p) =>
      Navigator.pop(context, RegionPickRequest(_t.id, p.id));

  void _update() {
    final bad = _t.validate(_values);
    if (bad.isEmpty) _code.text = _t.build(_values);
    setState(() {});
  }

  void _create() {
    if (_t.validate(_values).isNotEmpty) return;
    var source = _t.build(_values);
    if (_t.id == 'empty' && _name.text.trim().isNotEmpty) {
      source = source.replaceFirst('Новый скрипт', _name.text.trim());
    }
    final err = widget.app.create(_name.text, source: source);
    if (err != null) {
      setState(() => _d.nameError = err);
    } else {
      Navigator.pop(context);
    }
  }

  Widget _list(ColorScheme cs) => ListView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
        children: [
          for (var i = 0; i < scriptTemplates.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: ListTile(
                dense: true,
                selected: i == _index,
                selectedTileColor: cs.secondaryContainer,
                selectedColor: cs.onSecondaryContainer,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                leading: Icon(scriptTemplates[i].icon),
                title: Text(scriptTemplates[i].title),
                subtitle: Text(scriptTemplates[i].subtitle,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => setState(() => _select(i)),
              ),
            ),
        ],
      );

  Widget _field(TemplateParam p, String? error) {
    final c = _fields[p.id]!;
    Widget? suffix;
    if (p.kind == ParamKind.image && _pictures.isNotEmpty) {
      suffix = PopupMenuButton<String>(
        tooltip: tr('newScript.fromSaved'),
        icon: const Icon(Icons.arrow_drop_down),
        onSelected: (v) {
          c.text = v;
          _update();
        },
        itemBuilder: (_) => [
          for (final n in _pictures) PopupMenuItem(value: n, child: Text(n)),
        ],
      );
    }
    final wide = p.kind == ParamKind.point ||
        p.kind == ParamKind.region ||
        p.kind == ParamKind.image ||
        p.kind == ParamKind.text;
    final field = SizedBox(
      width: wide ? 300 : 240,
      child: TextField(
        controller: c,
        onChanged: (_) => _update(),
        decoration: InputDecoration(
          labelText: p.label,
          helperText: p.help.isEmpty ? null : p.help,
          helperMaxLines: 3,
          errorText: error,
          isDense: true,
          border: const OutlineInputBorder(),
          suffixIcon: suffix,
        ),
      ),
    );
    if (p.kind != ParamKind.region) return field;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        const SizedBox(width: 8),
        ListenableBuilder(
          listenable: widget.app,
          builder: (_, _) {
            final app = widget.app;
            final format = tr(app.settings.recPercent ? 'common.coords.percent' : 'common.coords.pixels');
            return Tooltip(
              message: app.busy
                  ? tr('newScript.pickRegion.busy')
                  : tr('newScript.pickRegion.tip', {'format': format}),
              child: OutlinedButton.icon(
                key: const ValueKey('pick-region'),
                onPressed: app.busy || app.picking ? null : () => _pickRegion(p),
                icon: const Icon(Icons.crop_free, size: 18),
                label: Text(tr('newScript.pickRegion')),
              ),
            );
          },
        ),
      ],
    );
  }

  static final _picture = RegExp(r'^картинки "([^"]*)" нет');

  /// What the check of the generated code says.
  Widget _issues() {
    final bad = _t.validate(_values);
    if (bad.isNotEmpty) {
      return Text(tr('newScript.fixFields'),
          style: const TextStyle(color: Color(0xFFFF7B72)));
    }
    final issues = widget.app.checkSource(_code.text);
    if (issues.isEmpty) {
      return Text(tr('newScript.checkOk'), style: const TextStyle(color: Color(0xFF4CC38A)));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final i in issues.take(3))
          Text(
            _picture.hasMatch(i.message)
                ? tr('newScript.missingPicture', {'name': _picture.firstMatch(i.message)![1]})
                : '• $i',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: _picture.hasMatch(i.message) || !i.error
                    ? const Color(0xFFE3A008)
                    : const Color(0xFFFF7B72)),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final screen = MediaQuery.sizeOf(context);
    final width = math.min(1000.0, screen.width - 48);
    final height = math.min(640.0, screen.height - 48);
    final narrow = width < 760;
    final bad = _t.validate(_values);

    final form = Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (narrow)
            DropdownButtonFormField<int>(
              initialValue: _index,
              isExpanded: true,
              decoration: InputDecoration(
                  labelText: tr('newScript.template'), border: const OutlineInputBorder(), isDense: true),
              items: [
                for (var i = 0; i < scriptTemplates.length; i++)
                  DropdownMenuItem(value: i, child: Text(scriptTemplates[i].title)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _select(v));
              },
            ),
          if (narrow) const SizedBox(height: 10),
          Text(_t.description, style: const TextStyle(color: _muted)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 300,
                child: TextField(
                  controller: _name,
                  autofocus: true,
                  onSubmitted: (_) => _create(),
                  onChanged: (_) => setState(() => _d.nameError = null),
                  decoration: InputDecoration(
                    labelText: tr('newScript.name', {'where': widget.where}),
                    errorText: _d.nameError,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              for (final p in _t.params) _field(p, bad[p.id]),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CodeEditor(
                key: ValueKey(_index),
                controller: _code,
                currentLine: _noLine,
                errorLine: _noLine,
                readOnly: true,
                suggestions: false,
                wrap: widget.app.settings.codeWrap,
                hoverHints: false,
                imagePath: widget.app.imagePath,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _issues(),
        ],
      ),
    );

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Text(tr('newScript.title'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: narrow
                  ? form
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(width: 290, child: _list(cs)),
                        VerticalDivider(width: 1, color: cs.outlineVariant),
                        Expanded(child: form),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(tr('newScript.footer'),
                        style: const TextStyle(color: _muted, fontSize: 12)),
                  ),
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(tr('common.cancel'))),
                  const SizedBox(width: 8),
                  FilledButton(
                      onPressed: bad.isEmpty ? _create : null,
                      child: Text(tr('newScript.create'))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
