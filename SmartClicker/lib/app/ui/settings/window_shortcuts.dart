// Keys that work inside the program window (not changeable): the list shown
// on the settings page, so they are all written in one place.

import 'package:flutter/material.dart';

/// Sections of window keys: title → (keys, what they do). Keys of one entry
/// are separated by " / " (alternatives).
const windowShortcuts = <(String, List<(String, String)>)>[
  ('Везде', [
    ('Ctrl+S', 'сохранить скрипт'),
    ('Ctrl+K', 'палитра команд: найти любое действие или раздел по названию'),
    ('Ctrl+Shift+F', 'поиск по всем скриптам'),
    ('Ctrl+B', 'вид скрипта по кругу: код → блоки → блоки рядом с кодом'),
  ]),
  ('Редактор кода', [
    ('Ctrl+Z / Ctrl+Y', 'отменить / вернуть (и Ctrl+Shift+Z)'),
    ('Ctrl+F / Ctrl+H', 'поиск / замена'),
    ('F3 / Shift+F3', 'следующее / предыдущее совпадение (в поле поиска — Enter / Shift+Enter)'),
    ('Alt+Z', 'переносить длинные строки или листать вбок'),
    ('Tab / Enter', 'вставить подсказку из списка; без списка Tab — 4 пробела'),
    ('Esc', 'закрыть подсказку или поиск'),
    ('Shift+колесо', 'листать вбок, когда перенос выключен'),
  ]),
  ('Конструктор блоков', [
    ('↑ / ↓', 'выбрать соседний блок'),
    ('Alt+↑ / Alt+↓', 'передвинуть выбранный блок выше / ниже'),
    ('Ctrl+C / Ctrl+X / Ctrl+V', 'копировать / вырезать / вставить блок'),
    ('Ctrl+D', 'дублировать блок'),
    ('Delete', 'удалить блок'),
    ('Ctrl+Z / Ctrl+Y', 'отменить / вернуть'),
    ('Esc', 'снять выделение'),
  ]),
  ('Выбор точки, цвета, области', [
    ('Щелчок', 'взять точку или цвет; область — обвести мышью'),
    ('Ctrl', 'отметить угол области, ничего не нажимая'),
    ('Esc / правая кнопка', 'отменить выбор'),
  ]),
];

/// One key entry: keys as small chips, then the explanation.
class ShortcutLine extends StatelessWidget {
  final String keys;
  final String what;
  const ShortcutLine(this.keys, this.what, {super.key});

  @override
  Widget build(BuildContext context) {
    final parts = keys.split(' / ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 230,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < parts.length; i++) ...[
                  if (i > 0)
                    const Text('/', style: TextStyle(color: Color(0xFF8B92A1))),
                  _chip(parts[i]),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 2), child: Text(what))),
        ],
      ),
    );
  }

  static Widget _chip(String k) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF1E2128),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: const Color(0xFF454B58)),
        ),
        child: Text(k, style: const TextStyle(fontFamily: 'Consolas', fontSize: 12.5)),
      );
}

/// The rows of the card: a small heading for every section.
List<Widget> windowShortcutRows() => [
      for (final (title, items) in windowShortcuts) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF8B92A1))),
        ),
        for (final (keys, what) in items) ShortcutLine(keys, what),
      ],
    ];
