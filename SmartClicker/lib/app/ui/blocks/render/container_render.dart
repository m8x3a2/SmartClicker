// Draws blocks with blocks inside: if, loops, functions, try, switch.
part of '../blocks_editor.dart';

extension _RenderContainerRender on _R {
  Widget _container(BNode n, List<int> path) {
    final color = colorOf(n);
    final id = path.join('.');
    final children = <Widget>[];
    Widget w(String t) => word(t, n, path);
    ValueChanged<String>? setArg(int i) => live ? (v) => ed._setArg(path, i, v) : null;
    Widget arg(int i, PSpec p) => slot(n.args[i], spec: p, id: '$id/a$i', set: setArg(i));
    final cond = PSpec('condition', tr('container_render.dragAComparisonOrScreen'), def: 'true');
    const top = BorderRadius.only(
      topLeft: Radius.circular(7),
      topRight: Radius.circular(7),
      bottomRight: Radius.circular(7),
    );
    const mid = BorderRadius.only(topRight: Radius.circular(7), bottomRight: Radius.circular(7));
    final hat = n.kind == BK.func
        ? const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(7),
          )
        : top;

    void head(List<Widget> pieces, _Pos? before, _Pos after, {bool first = false}) {
      children.add(
        _drop(
          path,
          before,
          after,
          header(n, path, color, pieces, radius: first ? hat : mid, minWidth: 130, lineNo: first),
          indent: 16,
        ),
      );
    }

    void body(int b) => children.add(_body(n, path, b, color));
    _Pos endOf(int b) => _Pos(path, b, n.bodies[b].length);

    switch (n.kind) {
      case BK.ifs:
        for (var i = 0; i < n.args.length; i++) {
          head(
            code
                ? [w(i == 0 ? 'if (' : 'else if ('), arg(i, cond), w(')')]
                : [
                    w(i == 0 ? tr('hints.if') : tr('container_render.elseIf')),
                    arg(i, cond),
                    if (i == 0) small(tr('container_render.then')),
                  ],
            i == 0 ? _before(path) : endOf(i - 1),
            _Pos(path, i, 0),
            first: i == 0,
          );
          body(i);
        }
        if (n.hasElse) {
          final b = n.bodies.length - 1;
          head([w(say(tr('container_render.else'), 'else'))], endOf(b - 1), _Pos(path, b, 0));
          body(b);
        }
      case BK.repeat:
        head(
          n.args.isEmpty
              ? [w(say(tr('hints.forever'), 'repeat'))]
              : [
                  w(say(tr('hints.repeat'), 'repeat (')),
                  arg(
                    0,
                    PSpec(
                      'count',
                      tr('container_render.numberOfRepetitionsSkipsThe'),
                      kind: PK.number,
                      def: '10',
                    ),
                  ),
                  code ? w(')') : small(tr('container_render.times')),
                ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.withWin:
        head(
          [
            w(say(tr('hints.inWindow'), 'with_window(')),
            if (n.args.isEmpty)
              small('?')
            else
              arg(
                0,
                PSpec(
                  'window',
                  tr('container_render.partOfAWindowTitle'),
                  kind: PK.window,
                  def: builtinTr('container_render.notepad'),
                ),
              ),
            if (n.named['focus'] == 'false')
              small(say(tr('container_render.waitWithoutBringingToFront'), ', focus: false')),
            if (code) w(')'),
          ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.whiles:
        head(
          code ? [w('while ('), arg(0, cond), w(')')] : [w(tr('hints.while')), arg(0, cond)],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.doWhile:
        head([w(say(tr('container_render.do'), 'do'))], _before(path), _Pos(path, 0, 0), first: true);
        body(0);
      case BK.forIn:
        head(
          [
            w(say(tr('hints.forEach'), 'for (')),
            _nameField(n, path, 'text', n.text, isIdentifier, look: _Look.variable),
            code ? w('in') : small(tr('container_render.in')),
            arg(0, PSpec('values', tr('container_render.forTheNumbersThroughOr'), def: '1..10')),
            if (code) w(')'),
          ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.forC:
        head(
          [
            w(say(tr('hints.loop'), 'for (')),
            _nameField(n, path, 'extra', n.extra, (s) => codeError('for ($s) {}') == null, look: _Look.code),
            if (code) w(')'),
          ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.func:
        head(
          [
            w(say(tr('hints.function'), 'function')),
            _nameField(n, path, 'text', n.text, isIdentifier, look: _Look.name),
            code ? w('(') : small(tr('container_render.parameters')),
            _nameField(
              n,
              path,
              'extra',
              n.extra,
              (s) => s.trim().isEmpty || s.split(',').every((p) => isIdentifier(p.trim())),
              look: _Look.variable,
              placeholder: code ? '…' : tr('reports.no'),
            ),
            if (code) w(')'),
          ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        body(0);
      case BK.tryc:
        head([w(say(tr('hints.try'), 'try'))], _before(path), _Pos(path, 0, 0), first: true);
        body(0);
        var b = 1;
        if (n.hasCatch) {
          head(
            [
              w(say(tr('container_render.onError'), 'catch (')),
              if (!code) small(tr('container_render.storeErrorIn')),
              _nameField(
                n,
                path,
                'text',
                n.text,
                (s) => s.isEmpty || isIdentifier(s),
                look: _Look.variable,
                placeholder: '—',
              ),
              if (code) w(')'),
            ],
            endOf(b - 1),
            _Pos(path, b, 0),
          );
          body(b++);
        }
        if (n.hasFinally) {
          head([w(say(tr('container_render.finallyAlways'), 'finally'))], endOf(b - 1), _Pos(path, b, 0));
          body(b);
        }
      case BK.sw:
        head(
          [
            w(say(tr('container_render.switchOn'), 'switch (')),
            arg(0, PSpec('value', tr('container_render.valueToMatch'))),
            if (code) w(')'),
          ],
          _before(path),
          _Pos(path, 0, 0),
          first: true,
        );
        for (var b = 0; b < n.bodies.length; b++) {
          final test = b + 1 < n.args.length ? n.args[b + 1] : '';
          head(
            test.isEmpty
                ? [w(say(tr('container_render.else'), 'default'))]
                : [
                    w(say(tr('container_render.case'), 'case')),
                    arg(b + 1, PSpec('case', tr('container_render.valueForThisCase'))),
                  ],
            b == 0 ? _Pos(path, 0, 0) : endOf(b - 1),
            _Pos(path, b, 0),
          );
          body(b);
        }
    }
    // Bottom of the block.
    final last = n.bodies.isEmpty ? null : n.bodies.length - 1;
    final footerPieces = n.kind == BK.doWhile
        ? (code ? [w('while ('), arg(0, cond), w(')')] : [w(tr('hints.while')), arg(0, cond)])
        : <Widget>[];
    final footer = footerPieces.isEmpty
        ? Container(
            width: 120,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(7),
                bottomRight: Radius.circular(7),
                topRight: Radius.circular(7),
              ),
            ),
          )
        : header(
            n,
            path,
            color,
            footerPieces,
            radius: const BorderRadius.only(
              bottomLeft: Radius.circular(7),
              bottomRight: Radius.circular(7),
              topRight: Radius.circular(7),
            ),
            minWidth: 130,
            lineNo: false,
          );
    children.add(_drop(path, last == null ? null : endOf(last), _after(path), footer));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _body(BNode n, List<int> path, int b, Color color) {
    final list = n.bodies[b];
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 14)),
      ),
      padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
      child: list.isEmpty
          ? _drop(
              path,
              null,
              _Pos(path, b, 0),
              Container(
                height: 26,
                width: 170,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0x33FFFFFF)),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  palette ? '' : tr('container_render.dragBlocksHere'),
                  style: const TextStyle(fontSize: 11, color: _muted),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var j = 0; j < list.length; j++)
                  Padding(
                    padding: EdgeInsets.only(top: j == 0 ? 0 : 4.0 + 8 * list[j].blank.clamp(0, 2)),
                    child: stmt(list[j], [...path, b, j]),
                  ),
              ],
            ),
    );
  }
}
