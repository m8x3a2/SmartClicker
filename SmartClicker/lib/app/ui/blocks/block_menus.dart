// Right-click menus of blocks and slots, "edit as code" dialog.
part of 'blocks_editor.dart';

/// Asks for code; [validate] returns an error message or null.
Future<String?> _askCode(
  BuildContext context, {
  required String title,
  required String initial,
  required String? Function(String) validate,
  bool multiline = false,
}) {
  final c = TextEditingController(text: initial);
  String? err;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        void submit() {
          final e = validate(c.text);
          if (e != null) {
            setLocal(() => err = e);
            return;
          }
          Navigator.pop(ctx, c.text);
        }

        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: multiline ? 560 : 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: c,
                  autofocus: true,
                  minLines: multiline ? 4 : 1,
                  maxLines: multiline ? 14 : 1,
                  style: _mono.copyWith(color: _text, fontSize: 13.5),
                  onSubmitted: multiline ? null : (_) => submit(),
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    errorText: err,
                    errorMaxLines: 3,
                    helperText: multiline
                        ? tr('block_menus.clickscriptCodeRecognizedCommandsBecome')
                        : tr('block_menus.expressionEGTextX'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('autorun_screen.cancel'))),
            FilledButton(onPressed: submit, child: Text(tr('block_menus.apply'))),
          ],
        );
      },
    ),
  );
}

extension _BlocksEditorStateBlockMenus on _BlocksEditorState {
  Future<T?> _menu<T>(Offset at, List<PopupMenuEntry<T>> items) {
    // showMenu pushes a route into the Navigator's overlay.
    final overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    return showMenu<T>(
      context: context,
      position: RelativeRect.fromRect(overlay.globalToLocal(at) & Size.zero, Offset.zero & overlay.size),
      items: items,
    );
  }

  PopupMenuItem<String> _item(String value, String text, {String? keys, bool enabled = true}) =>
      PopupMenuItem(
        value: value,
        enabled: enabled,
        height: 36,
        child: Row(
          children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
            if (keys != null)
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Text(keys, style: const TextStyle(fontSize: 12, color: _muted)),
              ),
          ],
        ),
      );

  Future<void> _blockMenu(BNode n, List<int> path, Offset at) async {
    _select(path);
    final edit = _editable;
    final bp = widget.breakpoints?.value.contains(n.line) ?? false;
    final v = await _menu<String>(at, [
      _item('dup', tr('block_menus.duplicate'), keys: 'Ctrl+D', enabled: edit),
      _item('copy', tr('block_menus.copyCode'), keys: 'Ctrl+C'),
      _item('cut', tr('block_menus.cut'), keys: 'Ctrl+X', enabled: edit),
      _item('paste', tr('block_menus.pasteAfter'), keys: 'Ctrl+V', enabled: edit),
      const PopupMenuDivider(),
      if (n.kind == BK.ifs) ...[
        _item('elseif', tr('block_menus.addElseIf'), enabled: edit),
        if (!n.hasElse) _item('else', tr('block_menus.addElse'), enabled: edit),
        if (n.hasElse) _item('noelse', tr('block_menus.removeElseAndItsContents'), enabled: edit),
      ],
      if (n.kind == BK.repeat)
        n.args.isEmpty
            ? _item('count', tr('block_menus.repeatNTimes'), enabled: edit)
            : _item('forever', tr('block_menus.repeatForever'), enabled: edit),
      if (n.kind == BK.ret)
        n.args.isEmpty
            ? _item('retval', tr('block_menus.returnAValue'), enabled: edit)
            : _item('noretval', tr('block_menus.noReturnValue'), enabled: edit),
      if (n.kind == BK.tryc)
        n.hasFinally
            ? _item('nofinally', tr('block_menus.removeFinally'), enabled: edit)
            : _item('finally', tr('block_menus.addFinally'), enabled: edit),
      _item('note', tr('block_menus.addCommentAbove'), enabled: edit),
      _item('code', tr('block_menus.editAsCode'), enabled: edit),
      if (widget.onBreakpoint != null && n.line > 0)
        _item('break', bp ? tr('block_menus.removeBreakpoint') : tr('block_menus.setBreakpoint')),
      const PopupMenuDivider(),
      _item('delete', tr('guard_tab.delete'), keys: 'Del', enabled: edit),
    ]);
    if (!mounted || v == null) return;
    switch (v) {
      case 'dup':
        _duplicate(path);
      case 'copy':
        _copy(n);
      case 'cut':
        _copy(n, cut: true);
      case 'paste':
        await _paste();
      case 'elseif':
        _change(path, (x) {
          x.args.add('true');
          x.bodies.insert(x.args.length - 1, []);
        });
      case 'else':
        _change(path, (x) => x.bodies.add([]));
      case 'noelse':
        _change(path, (x) => x.bodies.removeLast());
      case 'count':
        _change(path, (x) => x.args.add('10'));
      case 'forever':
        _change(path, (x) => x.args.clear());
      case 'retval':
        _change(path, (x) => x.args.add('0'));
      case 'noretval':
        _change(path, (x) => x.args.clear());
      case 'finally':
        _change(path, (x) {
          x.extra = '${x.extra}f';
          x.bodies.add([]);
        });
      case 'nofinally':
        _change(path, (x) {
          x.extra = x.extra.replaceAll('f', '');
          x.bodies.removeLast();
        });
      case 'note':
        final note = BNode(BK.comment, text: tr('block_menus.comment'));
        _apply((d) {
          final x = d.resolve(path);
          if (x == null) return;
          final (owner, body, index) = _where(d, x);
          d.insert(owner, body, index, [note]);
        }, select: (_) => note);
      case 'code':
        await _editAsCode(path);
      case 'break':
        widget.onBreakpoint?.call(n.line);
      case 'delete':
        _deletePath(path);
    }
  }

  Future<void> _editAsCode(List<int> path) async {
    final doc = _doc;
    final n = doc?.resolve(path);
    if (doc == null || n == null) return;
    final res = await _askCode(
      context,
      title: tr('block_menus.blockCode'),
      initial: generateNodes([n], unit: doc.unit),
      multiline: true,
      validate: (s) => s.trim().isEmpty ? null : codeError(s),
    );
    if (res == null || !mounted) return;
    List<BNode> nodes = const [];
    _apply((d) {
      final x = d.resolve(path);
      if (x == null) return;
      final (owner, body, index) = _where(d, x);
      d.remove(x);
      nodes = res.trim().isEmpty ? const [] : parseSnippet(res);
      d.insert(owner, body, index, nodes);
    }, select: (_) => nodes.firstOrNull);
  }

  Future<void> _slotMenu(
    Offset at,
    String src,
    PSpec? spec,
    ValueChanged<String> set,
    VoidCallback? remove,
  ) async {
    final vars = _doc == null ? const <String>[] : variableNames(_doc!);
    final v = await _menu<String>(at, [
      _item('code', tr('block_menus.editAsCode')),
      if (spec != null && spec.def != src) _item('def', tr('block_menus.revertTo', {'arg0': spec.def})),
      if (vars.isNotEmpty) const PopupMenuDivider(),
      for (final name in vars.take(12)) _item('var:$name', tr('block_menus.variable', {'arg0': name})),
      if (remove != null) ...[const PopupMenuDivider(), _item('remove', tr('block_menus.removeParameter'))],
    ]);
    if (!mounted || v == null) return;
    if (v == 'code') {
      final res = await _askCode(
        context,
        title: spec == null ? tr('block_menus.value') : (spec.label.isNotEmpty ? spec.label : spec.name),
        initial: src,
        validate: exprError,
      );
      if (res != null) set(res.trim());
    } else if (v == 'def') {
      set(spec!.def);
    } else if (v.startsWith('var:')) {
      set(v.substring(4));
    } else if (v == 'remove') {
      remove!();
    }
  }
}
