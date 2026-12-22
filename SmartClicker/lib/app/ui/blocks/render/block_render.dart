// Draws blocks: colours, headers, words, drag handles, calls of functions.
part of '../blocks_editor.dart';

/// Text of a comment after a statement, without `//` or `/* */`.
String tailText(String tail) => tail
    .split('\n')
    .map((l) {
      var t = l.trim();
      if (t.startsWith('//')) t = t.substring(2);
      if (t.startsWith('/*')) t = t.substring(2);
      if (t.endsWith('*/')) t = t.substring(0, t.length - 2);
      return t.trim();
    })
    .where((t) => t.isNotEmpty)
    .join(' ');

/// A value that reads as a condition: dropped among the blocks it becomes
/// `if (value) { }`.
bool _isCondition(XShape s) => switch (s) {
  XOp(op: final op) => op != '??' && (opLevels[op] ?? 9) <= 3,
  XNot() || XBool() => true,
  XCall(name: final n) => specFor(n)?.condition ?? false,
  _ => false,
};

String _opLabel(String op) => switch (op) {
  '==' || '===' => '=',
  '!=' || '!==' => '≠',
  '<=' => '≤',
  '>=' => '≥',
  '&&' => tr('block_render.and'),
  '||' => tr('block_render.or'),
  '*' => '×',
  '/' => '÷',
  '-' => '−',
  '%' => tr('block_render.mod'),
  _ => op,
};

const _opGroups = [
  ['==', '!=', '>', '<', '>=', '<='],
  ['&&', '||'],
  ['+', '-', '*', '/', '%'],
];

// ------------------------------------------------------------------- render

/// Builds the widgets of blocks. [edit] — blocks can be changed;
/// [palette] — a sample in the palette or under the mouse while dragging
/// (no drop places, no marks).
class _R {
  final _BlocksEditorState ed;
  final bool edit;
  final bool palette;
  const _R(this.ed, {required this.edit, this.palette = false});

  bool get live => edit && !palette;

  /// Labels as code (click(x, y)) instead of phrases.
  bool get code => ed.widget.asCode;
  TextStyle get _ws => code ? _codeWordStyle : _wordStyle;

  /// [phrase] — the label in words, [asCode] — the same as code.
  String say(String phrase, String asCode) => code ? asCode : phrase;

  Color _catColor(String id) => Color(catById(id).color);

  Color colorOf(BNode n) {
    switch (n.kind) {
      case BK.call:
        final spec = specFor(n.text);
        if (spec != null) return _catColor(spec.cat);
        return _catColor(ed._userFns.containsKey(n.text) ? 'funcs' : 'system');
      case BK.let || BK.set:
        return _catColor('vars');
      case BK.func:
        return _catColor('funcs');
      default:
        return _catColor('control');
    }
  }

  // ---- statements

  Widget stmt(BNode n, List<int> path) {
    final Widget w;
    if (n.kind == BK.comment) {
      w = _comment(n, path);
    } else if (n.kind == BK.code) {
      w = _code(n, path);
    } else if (n.isContainer) {
      w = _container(n, path);
    } else {
      w = _drop(
        path,
        _before(path),
        _after(path),
        header(n, path, colorOf(n), _pieces(n, path), radius: BorderRadius.circular(7)),
      );
    }
    if (palette) return w;
    final dragged = ed._dragging?.path;
    return Opacity(opacity: dragged != null && listEquals(dragged, path) ? 0.35 : 1, child: w);
  }

  Widget _drop(List<int> path, _Pos? before, _Pos? after, Widget child, {double indent = 0}) {
    if (!live) return child;
    return _Drop(ed: ed, before: before, after: after, indent: indent, child: child);
  }

  Widget word(String text, BNode n, List<int> path) => grab(n, path, Text(text, style: _ws));

  Widget small(String text) =>
      Text(text, style: code ? _codeWordStyle.copyWith(fontWeight: FontWeight.w500) : _smallStyle);

  /// Makes [child] a handle to drag the block by.
  Widget grab(BNode n, List<int> path, Widget child) {
    if (!live) return child;
    final drag = _Drag.move(path, n);
    return Draggable<_Drag>(
      data: drag,
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: Builder(builder: (_) => ed._feedback(_R(ed, edit: false, palette: true).stmtPreview(n))),
      onDragStarted: () => ed._dragStart(drag),
      onDragUpdate: (d) => ed._dragMove(d.globalPosition),
      onDragEnd: (_) => ed._dragEnd(),
      child: MouseRegion(cursor: SystemMouseCursors.grab, child: child),
    );
  }

  /// A block without its inner blocks (shown under the mouse).
  Widget stmtPreview(BNode n) {
    if (!n.isContainer) return stmt(n, const [0]);
    final color = colorOf(n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        header(
          n,
          const [0],
          color,
          _pieces(n, const [0]),
          radius: const BorderRadius.vertical(top: Radius.circular(7)),
        ),
        Container(
          width: 120,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(7)),
          ),
          alignment: Alignment.center,
          child: const Text('…', style: TextStyle(color: Colors.white70, fontSize: 11, height: 1)),
        ),
      ],
    );
  }

  /// The colored part of a block with its words and slots.
  Widget header(
    BNode n,
    List<int> path,
    Color color,
    List<Widget> pieces, {
    required BorderRadius radius,
    double minWidth = 0,
    bool lineNo = true,
  }) {
    final content = Container(
      constraints: BoxConstraints(minHeight: 30, minWidth: minWidth),
      padding: const EdgeInsets.fromLTRB(4, 3, 6, 3),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        runSpacing: 4,
        children: [
          grab(n, path, const Icon(Icons.drag_indicator, size: 15, color: Color(0x99FFFFFF))),
          ...pieces,
          if (lineNo && n.tail != null) _tail(n.tail!),
          if (lineNo && !palette && n.line > 0) _line(n),
        ],
      ),
    );
    if (palette) return content;
    final marked = ListenableBuilder(
      listenable: ed._marks,
      builder: (context, child) {
        final run = identical(ed._runNode.value, n);
        final err = identical(ed._errNode.value, n);
        final caret = identical(ed._caretNode.value, n);
        final sel = listEquals(ed._sel, path);
        final reveal = ed._reveal;
        if (reveal != null && listEquals(reveal, path)) {
          ed._reveal = null;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            Scrollable.ensureVisible(
              context,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
            );
            Scrollable.ensureVisible(
              context,
              alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
            );
          });
        }
        final Color? ring = err
            ? const Color(0xFFFF5A5F)
            : run
            ? Colors.white
            : sel
            ? _accent
            : caret
            ? const Color(0x996CB6FF)
            : null;
        // The glow goes under the block, the ring over it.
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: run
                ? const [BoxShadow(color: Color(0xAA6CB6FF), blurRadius: 12, spreadRadius: 2)]
                : null,
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: radius,
              border: ring == null ? null : Border.all(color: ring, width: run || err ? 2.5 : 2),
            ),
            child: child,
          ),
        );
      },
      child: content,
    );
    return _HintRegion(
      ed: ed,
      content: () => ed._blockHint(n),
      child: Listener(
        onPointerDown: (e) => ed._onRightClick(e, (at) => ed._blockMenu(n, path, at)),
        child: GestureDetector(
          onTap: () {
            ed._select(path);
            ed._lastSlot = null;
            ed._focus.requestFocus();
          },
          child: marked,
        ),
      ),
    );
  }

  /// The comment written after the statement on its line.
  Widget _tail(String tail) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Text(
      tailText(tail),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: Color(0xD9FFF4C2),
        fontSize: 12,
        fontStyle: FontStyle.italic,
        height: 1.25,
      ),
    ),
  );

  /// Line number at the end of a block; a click sets a breakpoint.
  Widget _line(BNode n) {
    final onBreak = ed.widget.onBreakpoint;
    final bps = ed.widget.breakpoints;
    Widget build(bool on) => Tooltip(
      message: tr('block_render.line', {
        'arg0': n.line,
        'arg1': onBreak == null
            ? ''
            : on
            ? tr('block_render.breakpointClickToRemove')
            : tr('block_render.clickToSetABreakpoint'),
      }),
      waitDuration: const Duration(milliseconds: 700),
      child: InkWell(
        onTap: onBreak == null ? null : () => onBreak(n.line),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
          decoration: on
              ? BoxDecoration(color: const Color(0xFFE5484D), borderRadius: BorderRadius.circular(8))
              : null,
          child: Text(
            '${n.line}',
            style: TextStyle(
              fontSize: 10.5,
              color: on ? Colors.white : const Color(0x80FFFFFF),
              fontWeight: on ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
    if (bps == null) return build(false);
    return ValueListenableBuilder<Set<int>>(
      valueListenable: bps,
      builder: (_, set, _) => build(set.contains(n.line)),
    );
  }

  List<Widget> _pieces(BNode n, List<int> path) {
    final id = path.join('.');
    Widget w(String t) => word(t, n, path);
    ValueChanged<String>? setArg(int i) => live ? (v) => ed._setArg(path, i, v) : null;
    Widget arg(int i, PSpec? p, {VoidCallback? remove}) =>
        slot(n.args[i], spec: p, id: '$id/a$i', set: setArg(i), remove: remove);
    switch (n.kind) {
      case BK.call:
        return _call(n, path);
      case BK.let:
        return [
          w(
            n.extra == 'const'
                ? say(tr('block_render.constant'), 'const')
                : say(tr('hints.variable563'), 'let'),
          ),
          _nameField(n, path, 'text', n.text, isIdentifier, look: _Look.variable),
          if (n.args.isNotEmpty) ...[
            w('='),
            arg(0, PSpec('value', tr('block_render.initialValueNumberTextOr'))),
          ] else if (live)
            _plus([
              (tr('block_render.value'), tr('block_render.setInitialValue'), () => ed._setArg(path, 0, '0')),
            ]),
        ];
      case BK.set:
        final op = n.extra;
        final (first, mid) = switch (op) {
          '+=' => (tr('block_render.increase'), tr('block_render.by')),
          '-=' => (tr('block_render.decrease'), tr('block_render.by')),
          '*=' => (tr('block_render.multiply'), tr('block_render.by')),
          '/=' => (tr('block_render.divide'), tr('block_render.by')),
          '%=' => (tr('block_render.remainder'), tr('block_render.dividedBy')),
          '++' => (tr('block_render.increase'), tr('block_render.by592')),
          '--' => (tr('block_render.decrease'), tr('block_render.by592')),
          _ => (tr('block_render.set'), '='),
        };
        final value = op != '++' && op != '--' && n.args.isNotEmpty
            ? arg(0, PSpec('value', tr('block_render.numberTextVariableOrCommand')))
            : null;
        if (code) {
          // x += 5: the name first, the operator is the menu
          return [
            _nameField(n, path, 'text', n.text, isValidExpr, look: _Look.variable),
            _opWord(n, path, op.isEmpty ? '=' : op),
            ?value,
          ];
        }
        return [
          _opWord(n, path, first),
          _nameField(n, path, 'text', n.text, isValidExpr, look: _Look.variable),
          small(mid),
          ?value,
        ];
      case BK.ret:
        return [
          w(
            n.args.isEmpty
                ? say(tr('block_render.exitFunction'), 'return')
                : say(tr('hints.return'), 'return'),
          ),
          if (n.args.isNotEmpty) arg(0, PSpec('value', tr('block_render.returnValue'))),
        ];
      case BK.brk:
        return [w(say(tr('hints.break'), 'break'))];
      case BK.cont:
        return [w(say(tr('block_render.nextIteration'), 'continue'))];
      case BK.thr:
        return [
          w(say(tr('script_check.error'), 'throw')),
          arg(0, PSpec('value', tr('block_render.errorMessage'))),
        ];
      default:
        return [w(n.kind)];
    }
  }

  Widget _opWord(BNode n, List<int> path, String text) {
    if (!live) return Text(text, style: _ws);
    return _menuWord(text, style: _ws, () async {
      final at = _lastTap;
      final v = await ed._menu<String>(at, [
        for (final (op, label) in [
          ('=', tr('block_render.setToValue')),
          ('+=', tr('block_render.increaseBy')),
          ('-=', tr('block_render.decreaseBy')),
          ('*=', tr('block_render.multiplyBy')),
          ('/=', tr('block_render.divideBy')),
          ('++', tr('block_render.increaseBy604')),
          ('--', tr('block_render.decreaseBy605')),
        ])
          ed._item(op, code ? op : label, keys: code ? label : op),
      ]);
      if (v == null) return;
      ed._change(path, (x) {
        x.extra = v;
        if (v == '++' || v == '--') {
          x.args.clear();
        } else if (x.args.isEmpty) {
          x.args.add('1');
        }
      });
    });
  }

  static Offset _lastTap = Offset.zero;

  Widget _menuWord(String text, VoidCallback onTap, {TextStyle style = _wordStyle}) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTapDown: (d) => _lastTap = d.globalPosition,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: style),
          Icon(Icons.arrow_drop_down, size: 16, color: style.color),
        ],
      ),
    ),
  );

  List<Widget> _call(BNode n, List<int> path) {
    final id = path.join('.');
    final spec = specFor(n.text);
    final user = ed._userFns[n.text];
    Widget w(String t) => word(t, n, path);
    ValueChanged<String>? setArg(int i) => live ? (v) => ed._setArg(path, i, v) : null;
    final out = <Widget>[];
    if (code) {
      out.addAll(
        codePieces(
          n.text,
          spec,
          n.args,
          w,
          (i, p) => slot(
            i < n.args.length ? n.args[i] : '',
            spec: p,
            id: '$id/a$i',
            set: setArg(i),
            remove: live && (p.optional || (p.rest && i > 0) || spec == null)
                ? () => ed._removeArgsFrom(path, i)
                : null,
          ),
          [
            for (final e in n.named.entries)
              (
                e.key,
                slot(
                  e.value,
                  spec: namedSpec(e.key),
                  id: '$id/n:${e.key}',
                  set: live ? (v) => ed._setNamed(path, e.key, v) : null,
                  remove: live ? () => ed._setNamed(path, e.key, null) : null,
                ),
              ),
          ],
          user: user,
        ),
      );
      if (live && spec == null && user != null && n.args.length < user.length) {
        out.add(
          _plus([
            for (var i = n.args.length; i < user.length; i++)
              (user[i], tr('block_render.parameterOf', {'arg0': n.text}), () => ed._addArgs(path, i)),
          ]),
        );
      }
    } else if (spec == null) {
      out.add(w(n.text));
      for (var i = 0; i < n.args.length; i++) {
        final name = user != null && i < user.length ? user[i] : null;
        if (name != null) out.add(small(name));
        out.add(
          slot(
            n.args[i],
            spec: PSpec(
              name ?? tr('block_render.value607', {'arg0': i + 1}),
              name != null
                  ? tr('block_render.parameterOf608', {'arg0': name, 'arg1': n.text})
                  : tr('block_render.valueFor', {'arg0': n.text}),
            ),
            id: '$id/a$i',
            set: setArg(i),
            remove: live ? () => ed._removeArgsFrom(path, i) : null,
          ),
        );
      }
      if (live && user != null && n.args.length < user.length) {
        out.add(
          _plus([
            for (var i = n.args.length; i < user.length; i++)
              (user[i], tr('block_render.parameterOf', {'arg0': n.text}), () => ed._addArgs(path, i)),
          ]),
        );
      }
    } else {
      out.addAll(
        labelPieces(spec, n.args, w, (i, p) {
          return slot(
            i < n.args.length ? n.args[i] : '',
            spec: p,
            id: '$id/a$i',
            set: setArg(i),
            remove: live && (p.optional || (p.rest && i > 0)) ? () => ed._removeArgsFrom(path, i) : null,
          );
        }),
      );
    }
    for (final e in code ? const <MapEntry<String, String>>[] : n.named.entries) {
      final p = namedSpec(e.key);
      out.add(small(p.label.isEmpty ? e.key : p.label));
      out.add(
        slot(
          e.value,
          spec: p,
          id: '$id/n:${e.key}',
          set: live ? (v) => ed._setNamed(path, e.key, v) : null,
          remove: live ? () => ed._setNamed(path, e.key, null) : null,
        ),
      );
      if (live) {
        out.add(_close(() => ed._setNamed(path, e.key, null), tr('block_render.remove', {'arg0': p.label})));
      }
    }
    if (spec != null && live) {
      out.addAll(_pickButtons(n, path, spec));
      final plus = _plusFor(n, path, spec);
      if (plus != null) out.add(plus);
    }
    return out;
  }

  static final _hole = RegExp(r'\{(\w+)\}');

  /// The call as code: `name(` slots separated by commas, `key:` slots of
  /// the named arguments, `)`. The same slots as in the phrase: positional
  /// ones that are given or required, then the extra ones (log).
  List<Widget> codePieces(
    String name,
    FSpec? spec,
    List<String> args,
    Widget Function(String) word,
    Widget Function(int i, PSpec p) slotAt,
    List<(String, Widget)> named, {
    List<String>? user,
  }) {
    final items = <Widget>[];
    if (spec != null) {
      final rest = spec.params.isNotEmpty && spec.params.last.rest ? spec.params.last : null;
      final count = math.max(args.length, spec.params.length);
      for (var i = 0; i < count; i++) {
        final p = i < spec.params.length ? spec.params[i] : rest;
        if (p == null) {
          items.add(
            slotAt(
              i,
              PSpec(
                tr('block_render.value607', {'arg0': i + 1}),
                tr('block_render.extraValueUnexpectedByThis'),
              ),
            ),
          );
        } else if (i < args.length || (!p.optional && i < spec.params.length)) {
          items.add(slotAt(i, p));
        }
      }
    } else {
      for (var i = 0; i < args.length; i++) {
        final pn = user != null && i < user.length ? user[i] : null;
        items.add(
          slotAt(
            i,
            PSpec(
              pn ?? tr('block_render.value607', {'arg0': i + 1}),
              pn != null
                  ? tr('block_render.parameterOf608', {'arg0': pn, 'arg1': name})
                  : tr('block_render.valueFor', {'arg0': name}),
            ),
          ),
        );
      }
    }
    final out = <Widget>[word('$name(')];
    for (var i = 0; i < items.length; i++) {
      out.add(items[i]);
      if (i < items.length - 1 || named.isNotEmpty) out.add(small(','));
    }
    for (var i = 0; i < named.length; i++) {
      out.add(small('${named[i].$1}:'));
      out.add(named[i].$2);
      if (i < named.length - 1) out.add(small(','));
    }
    out.add(word(')'));
    return out;
  }

  /// Words and slots of [spec] in the order of its label; arguments that
  /// are not in the label follow with their short names.
  List<Widget> labelPieces(
    FSpec spec,
    List<String> args,
    Widget Function(String) word,
    Widget Function(int i, PSpec p) slotAt,
  ) {
    final out = <Widget>[];
    final used = <int>{};
    var last = 0;
    for (final m in _hole.allMatches(spec.label)) {
      final before = spec.label.substring(last, m.start).trim();
      if (before.isNotEmpty) out.add(word(before));
      last = m.end;
      final i = spec.params.indexWhere((p) => p.name == m[1]);
      if (i < 0) continue;
      used.add(i);
      final p = spec.params[i];
      if (i < args.length || !p.optional) out.add(slotAt(i, p));
    }
    final tail = spec.label.substring(last).trim();
    if (tail.isNotEmpty) out.add(word(tail));
    for (var i = 0; i < args.length; i++) {
      if (used.contains(i)) continue;
      final rest = spec.params.isNotEmpty && spec.params.last.rest ? spec.params.last : null;
      final p = i < spec.params.length ? spec.params[i] : rest;
      if (p == null) {
        out.add(
          slotAt(
            i,
            PSpec(
              tr('block_render.value607', {'arg0': i + 1}),
              tr('block_render.extraValueUnexpectedByThis'),
            ),
          ),
        );
        continue;
      }
      if (p.label.isNotEmpty && i < spec.params.length) out.add(small(p.label));
      out.add(slotAt(i, p));
    }
    return out;
  }

  /// Buttons to take a point, a region or a colour from the screen.
  List<Widget> _pickButtons(BNode n, List<int> path, FSpec spec) {
    final ps = spec.params;
    final out = <Widget>[];
    final colorIdx = ps.indexWhere((p) => p.kind == PK.color);
    final hasColor = colorIdx >= 0 && colorIdx < n.args.length;
    var i = 0;
    var pickedColor = false;
    while (i + 1 < ps.length) {
      if (ps[i].kind == PK.coord && ps[i + 1].kind == PK.coord && i + 1 < n.args.length) {
        final area =
            i + 3 < ps.length &&
            ps[i + 2].kind == PK.size &&
            ps[i + 3].kind == PK.size &&
            i + 3 < n.args.length;
        if (area) {
          final idx = [i, i + 1, i + 2, i + 3];
          out.add(
            _tool(
              Icons.highlight_alt,
              tr('block_render.dragToSelectAScreen'),
              () => ed._pick(path, n.line, 'region', idx, null),
            ),
          );
          i += 4;
        } else {
          final idx = [i, i + 1];
          final withColor = hasColor && !pickedColor;
          pickedColor = pickedColor || withColor;
          final what = ps[i].name == 'x1'
              ? tr('block_render.startPoint')
              : ps[i].name == 'x2'
              ? tr('block_render.endPoint')
              : tr('block_render.point');
          out.add(
            _tool(
              Icons.my_location,
              tr('block_render.clickOnTheScreenTo', {
                'arg0': what,
                'arg1': withColor ? tr('block_render.andItsColor') : '',
              }),
              () => ed._pick(path, n.line, 'point', idx, withColor ? colorIdx : null),
            ),
          );
          i += 2;
        }
      } else {
        i++;
      }
    }
    if (hasColor && !pickedColor) {
      out.add(
        _tool(
          Icons.colorize,
          tr('block_render.clickOnTheScreenTo620'),
          () => ed._pick(path, n.line, 'point', const [], colorIdx),
        ),
      );
    }
    return out;
  }

  Widget? _plusFor(BNode n, List<int> path, FSpec spec) {
    final entries = <(String, String, VoidCallback)>[];
    final ps = spec.params;
    var i = n.args.length;
    while (i < ps.length && ps[i].optional) {
      var j = i;
      if (ps[i].kind == PK.coord) {
        while (j + 1 < ps.length && j - i < 3 && (ps[j + 1].kind == PK.coord || ps[j + 1].kind == PK.size)) {
          j++;
        }
      }
      final group = ps.sublist(i, j + 1);
      final names = group.map((p) => p.name).join(', ');
      final title = group.length > 1
          ? '${group.first.label.isNotEmpty ? group.first.label : (group.length == 4 ? tr('block_render.region') : tr('block_render.point622'))} ($names)'
          : (group.first.label.isNotEmpty ? '${group.first.label} (${group.first.name})' : group.first.name);
      final upTo = j;
      entries.add((title, group.first.hint, () => ed._addArgs(path, upTo)));
      i = j + 1;
    }
    if (ps.isNotEmpty && ps.last.rest && n.args.length >= ps.length) {
      entries.add((tr('block_render.anotherValue'), ps.last.hint, () => ed._addArgs(path, n.args.length)));
    }
    for (final name in spec.named) {
      if (n.named.containsKey(name)) continue;
      final p = namedSpec(name);
      entries.add(('${p.label} ($name)', p.hint, () => ed._setNamed(path, name, p.def)));
    }
    return entries.isEmpty ? null : _plus(entries);
  }

  Widget _plus(List<(String, String, VoidCallback)> entries) =>
      _tool(Icons.add_circle_outline, tr('block_render.addParameter'), () async {
        final v = await ed._menu<int>(_lastTap, [
          for (var i = 0; i < entries.length; i++)
            PopupMenuItem(
              value: i,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(entries[i].$1, style: const TextStyle(fontSize: 13.5)),
                    Text(
                      entries[i].$2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: _muted),
                    ),
                  ],
                ),
              ),
            ),
        ]);
        if (v != null) entries[v].$3();
      });

  Widget _tool(IconData icon, String tip, VoidCallback onTap) => Tooltip(
    message: tip,
    waitDuration: const Duration(milliseconds: 400),
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (d) => _lastTap = d.globalPosition,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(color: const Color(0x33000000), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
      ),
    ),
  );

  Widget _close(VoidCallback onTap, String tip) => Tooltip(
    message: tip,
    waitDuration: const Duration(milliseconds: 500),
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: const Icon(Icons.close, size: 13, color: Color(0xAAFFFFFF)),
      ),
    ),
  );

  static String? _explain(String src, PSpec? p) {
    final s = src.trim();
    if (s.isEmpty) return null;
    if (RegExp(r'^-?[\d.]+%$').hasMatch(s)) return tr('block_render.currentPercent', {'arg0': s});
    if (s.contains('..') && !s.startsWith('"')) {
      return tr('block_render.currentRandomWithinThisRange', {'arg0': s});
    }
    final unit = RegExp(r'^[\d.]+(ms|s|sec|m|min|h)$').firstMatch(s)?[1];
    if (unit != null) {
      return tr('block_render.current', {
        'arg0': s,
        'arg1': switch (unit) {
          'ms' => tr('block_render.milliseconds'),
          's' || 'sec' => tr('block_render.seconds'),
          'm' || 'min' => tr('block_render.minutes'),
          _ => tr('block_render.hours'),
        },
      });
    }
    if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(s)) {
      return switch (p?.kind) {
        PK.ms => tr('block_render.currentMilliseconds', {'arg0': s}),
        PK.coord || PK.size => tr('block_render.currentPixels', {'arg0': s}),
        _ => null,
      };
    }
    return null;
  }
}
