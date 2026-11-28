// Texts of the main window: the page rail on the left and the pick banner.

import 'catalog.dart';

const homeStrings = <String, Msg>{
  'nav.scripts': Msg('Скрипты', 'Scripts', 'пункт меню слева: страница скриптов'),
  'nav.tools': Msg('Инструменты', 'Tools', 'пункт меню слева: координаты, цвет, область'),
  'nav.autorun': Msg('Автозапуск', 'Autorun', 'пункт меню слева: расписание и автозапуск'),
  'nav.history': Msg('История', 'History', 'пункт меню слева: история запусков'),
  'nav.help': Msg('Справка', 'Help', 'пункт меню слева: справка'),
  'nav.pictures': Msg('Картинки', 'Pictures', 'пункт меню слева: картинки и текст на экране'),
  'nav.clipboard': Msg('Буфер', 'Clipboard', 'пункт меню слева: история буфера обмена'),
  'nav.settings': Msg('Настройки', 'Settings', 'пункт меню слева: настройки'),
  'nav.quickSettings.tip': Msg('Быстрые настройки: самое нужное в одном месте',
      'Quick settings: the essentials in one place', 'подсказка кнопки внизу меню слева'),
  'nav.palette.tip': Msg('Палитра команд (Ctrl+K): найти и сделать любое действие',
      'Command palette (Ctrl+K): find and run any action', 'подсказка кнопки внизу меню слева'),
  'nav.mini.tip': Msg('Мини-панель поверх всех окон: координаты курсора, запуск, пауза, стоп',
      'Mini panel above all windows: cursor position, run, pause, stop',
      'подсказка кнопки внизу меню слева'),
  'home.pick.live': Msg('Кликните в нужное место:  {x}, {y} px   ·   {px}%, {py}%   ·   {color}',
      'Click the spot you need:  {x}, {y} px   ·   {px}%, {py}%   ·   {color}',
      'полоса над страницей во время «Взять координаты кликом»; {x}, {y} — курсор, {color} — цвет'),
  'home.pick.cancel': Msg('Отмена (Esc)', 'Cancel (Esc)', 'кнопка на полосе выбора точки или области'),
};
