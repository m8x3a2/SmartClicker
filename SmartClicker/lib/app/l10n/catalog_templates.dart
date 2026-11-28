// Texts of the script templates ("New script"): names, descriptions, fields.
// The code a template generates is ClickScript and is not translated here.

import 'catalog.dart';

const _list = 'окно «Новый скрипт»: шаблон в списке слева';
const _sub = 'окно «Новый скрипт»: строка под названием шаблона';
const _desc = 'окно «Новый скрипт»: описание шаблона над полями';
const _label = 'окно «Новый скрипт»: подпись поля шаблона';
const _help = 'окно «Новый скрипт»: подсказка под полем шаблона';

const templateStrings = <String, Msg>{
  'template.error.empty': Msg('Заполните поле', 'Fill in the field', 'окно «Новый скрипт»: ошибка поля'),
  'template.error.number': Msg('Нужно число, 0 или больше', 'A number, 0 or more', 'окно «Новый скрипт»: ошибка поля'),
  'template.error.color': Msg('Цвет в виде #RRGGBB', 'A colour as #RRGGBB', 'окно «Новый скрипт»: ошибка поля'),

  // fields shared by several templates
  'param.point.label': Msg('Куда нажимать (x, y)', 'Where to click (x, y)', _label),
  'param.point.help': Msg('Пиксели или проценты экрана. Точные координаты покажет F6 в редакторе',
      'Pixels or percent of the screen. F6 in the editor shows exact coordinates', _help),
  'param.region.label': Msg('Область (x, y, ширина, высота)', 'Region (x, y, width, height)', _label),
  'param.region.help': Msg('Пиксели или проценты экрана. Кнопка «Выделить область» — обвести её мышью',
      'Pixels or percent of the screen. The “Select region” button — draw it with the mouse', _help),
  'param.image.label': Msg('Картинка', 'Picture', _label),
  'param.image.help': Msg('Имя сохранённой картинки (раздел «Картинки»). Её можно вырезать и потом',
      'The name of a saved picture (the “Pictures” page). It can be cut out later too', _help),

  'template.empty.title': Msg('Пустой скрипт', 'Empty script', _list),
  'template.empty.subtitle': Msg('Начать с чистого листа', 'Start from scratch', _sub),
  'template.empty.description': Msg(
      'Пара строк для начала. Действия удобнее всего записать: кнопка «Запись» (F9).',
      'A couple of lines to start with. Actions are easiest to record: the “Record” button (F9).',
      _desc),

  'template.clicker.title': Msg('Автокликер', 'Auto clicker', _list),
  'template.clicker.subtitle': Msg('Клик в одну точку с паузой', 'Clicks one point with a pause', _sub),
  'template.clicker.description': Msg(
      'Нажимает в одну и ту же точку снова и снова. Можно задать, сколько раз, '
          'или оставить 0 — тогда до остановки.',
      'Clicks the same point again and again. Set how many times, or leave 0 — then until stopped.',
      _desc),
  'param.clicker.pause.label': Msg('Пауза между кликами, мс', 'Pause between clicks, ms', _label),
  'param.clicker.pause.help': Msg('1000 мс = 1 секунда', '1000 ms = 1 second', _help),
  'param.clicker.count.label': Msg('Сколько раз (0 — без конца)', 'How many times (0 — endless)', _label),

  'template.afk.title': Msg('Нажимать клавишу', 'Press a key', _list),
  'template.afk.subtitle': Msg('Анти-AFK: клавиша через случайные паузы', 'Anti-AFK: a key after random pauses', _sub),
  'template.afk.description': Msg(
      'Время от времени нажимает клавишу, чтобы игра или программа не считала '
          'вас отошедшим. Пауза каждый раз случайная — в заданных пределах.',
      'Presses a key now and then so that a game or a program does not think you are away. '
          'The pause is random each time, within the limits you set.',
      _desc),
  'param.afk.key.label': Msg('Клавиша', 'Key', _label),
  'param.afk.key.help': Msg('space, enter, w, f5, ctrl+s …', 'space, enter, w, f5, ctrl+s …', _help),
  'param.afk.min.label': Msg('Пауза от, с', 'Pause from, s', _label),
  'param.afk.max.label': Msg('Пауза до, с', 'Pause up to, s', _label),

  'template.watch_area.title': Msg('Следить за областью', 'Watch a region', _list),
  'template.watch_area.subtitle': Msg('Изменилась или стала цветом — нажать', 'Changed or turned a colour — click', _sub),
  'template.watch_area.description': Msg(
      'Смотрит на область экрана и, когда она изменилась (или стала нужного цвета, светлее, '
          'темнее, замерла), нажимает в точку. После срабатывания может отдохнуть, '
          'чтобы не нажимать снова и снова. Остальное время скрипт просто ждёт.',
      'Looks at a region of the screen and clicks a point when it changes (or turns a given colour, '
          'gets lighter, darker, freezes). After firing it can rest so as not to click again and again. '
          'The rest of the time the script just waits.',
      _desc),
  'param.watch_area.when.label': Msg('Когда сработать', 'When to fire', _label),
  'param.watch_area.when.help': Msg(
      'изменилась · #FF0000 (стала цветом; цвет — пипеткой) · светлее 120 · темнее 80 · не меняется 10s',
      'changed · #FF0000 (turned that colour; take it with the pipette) · brighter 120 · darker 80 · still 10s',
      _help),
  'param.watch_area.every.label': Msg('Как часто смотреть, с', 'How often to look, s', _label),
  'param.watch_area.pause.label': Msg('Отдых после срабатывания, мин (0 — без отдыха)',
      'Rest after firing, min (0 — no rest)', _label),

  'template.wait_click.title': Msg('Дождаться кнопки и нажать', 'Wait for a button and click', _list),
  'template.wait_click.subtitle': Msg('Один раз, когда появится', 'Once, when it appears', _sub),
  'template.wait_click.description': Msg(
      'Ждёт, пока на экране появится картинка (например, кнопка «Играть» после '
          'загрузки), и нажимает на неё.',
      'Waits until a picture appears on the screen (for example, the “Play” button after loading) and clicks it.',
      _desc),
  'param.wait_click.timeout.label': Msg('Ждать не дольше, с', 'Wait no longer than, s', _label),

  'template.keep_clicking.title': Msg('Нажимать кнопку, когда появится', 'Click a button whenever it appears', _list),
  'template.keep_clicking.subtitle': Msg('Следить за экраном без конца', 'Watch the screen endlessly', _sub),
  'template.keep_clicking.description': Msg(
      'Постоянно смотрит на экран и нажимает картинку каждый раз, когда она '
          'появляется: «Продолжить», «Принять», крестик всплывающего окна.',
      'Keeps looking at the screen and clicks the picture every time it appears: '
          '“Continue”, “Accept”, the cross of a pop-up.',
      _desc),
  'param.keep_clicking.pause.label': Msg('Проверять раз в, мс', 'Check every, ms', _label),

  'template.reward.title': Msg('Собирать награду каждые N минут', 'Collect a reward every N minutes', _list),
  'template.reward.subtitle': Msg('Раз в N минут нажать картинку', 'Click a picture once in N minutes', _sub),
  'template.reward.description': Msg(
      'Раз в несколько минут пытается нажать картинку (например, «Собрать»). '
          'Если её нет — пишет в лог и ждёт следующего раза.',
      'Every few minutes tries to click a picture (for example, “Collect”). '
          'If it is not there, writes to the log and waits for the next time.',
      _desc),
  'param.reward.minutes.label': Msg('Каждые, мин', 'Every, min', _label),

  'template.while_visible.title': Msg('Кликать, пока видна картинка', 'Click while a picture is visible', _list),
  'template.while_visible.subtitle': Msg('Например, пока не кончатся предметы', 'For example, until the items run out', _sub),
  'template.while_visible.description': Msg(
      'Нажимает картинку снова и снова, пока она есть на экране. Когда пропадёт — '
          'скрипт закончится.',
      'Clicks the picture again and again while it is on the screen. When it disappears, the script ends.',
      _desc),
  'param.while_visible.pause.label': Msg('Пауза между нажатиями, мс', 'Pause between clicks, ms', _label),

  'template.wait_text.title': Msg('Дождаться надписи и нажать', 'Wait for a text and click', _list),
  'template.wait_text.subtitle': Msg('Текст на экране → клик', 'Text on the screen → click', _sub),
  'template.wait_text.description': Msg(
      'Ждёт, пока в области экрана появится нужный текст (например, «Готово»), '
          'и нажимает в указанную точку.',
      'Waits until a text (for example, “Done”) appears in a region of the screen and clicks the given point.',
      _desc),
  'param.wait_text.text.label': Msg('Текст', 'Text', _label),
  'param.wait_text.text.help': Msg('Достаточно части слова; регистр не важен',
      'A part of a word is enough; the case does not matter', _help),
  'param.wait_text.timeout.label': Msg('Ждать не дольше, мин', 'Wait no longer than, min', _label),

  'template.pixel.title': Msg('Ждать цвет и нажать клавишу', 'Wait for a colour and press a key', _list),
  'template.pixel.subtitle': Msg('Индикатор загорелся → действие', 'An indicator lit up → action', _sub),
  'template.pixel.description': Msg(
      'Следит за одной точкой экрана. Когда она становится нужного цвета '
          '(полоска заполнилась, индикатор позеленел), нажимает клавишу. '
          'Точку и цвет покажет F6 в редакторе.',
      'Watches one point of the screen. When it turns the given colour (a bar filled up, an indicator '
          'went green), presses a key. F6 in the editor shows the point and the colour.',
      _desc),
  'param.pixel.color.label': Msg('Цвет', 'Colour', _label),
  'param.pixel.key.label': Msg('Клавиша', 'Key', _label),

  'template.number.title': Msg('Фармить, пока число меньше N', 'Farm while a number is below N', _list),
  'template.number.subtitle': Msg('Читает счётчик на экране', 'Reads a counter on the screen', _sub),
  'template.number.description': Msg(
      'Читает число в области экрана (золото, опыт, счётчик) и нажимает картинку, '
          'пока число не дойдёт до нужного.',
      'Reads a number in a region of the screen (gold, experience, a counter) and clicks a picture '
          'until the number reaches the goal.',
      _desc),
  'param.number.limit.label': Msg('Остановиться на', 'Stop at', _label),

  'template.repeat.title': Msg('Повторить действия N раз', 'Repeat actions N times', _list),
  'template.repeat.subtitle': Msg('Цикл для записанных действий', 'A loop for recorded actions', _sub),
  'template.repeat.description': Msg(
      'Заготовка цикла: запишите свои действия (кнопка «Запись», F9) и '
          'перенесите строки внутрь фигурных скобок.',
      'A loop to fill in: record your actions (the “Record” button, F9) and move the lines inside the curly braces.',
      _desc),
  'param.repeat.count.label': Msg('Сколько раз', 'How many times', _label),
  'param.repeat.pause.label': Msg('Пауза после каждого раза, с', 'Pause after each time, s', _label),

  'template.ai_message.title': Msg('Сообщение из файла', 'Message from a file', _list),
  'template.ai_message.subtitle': Msg('Нейросеть пишет файл — скрипт отправляет',
      'A neural network writes a file — the script sends it', _sub),
  'template.ai_message.description': Msg(
      'Ждёт задание в JSON-файле (его пишет нейросеть или вы), вставляет текст в поле ввода '
          'чата и отправляет; может дождаться нужного времени. Подробно — справка '
          '«Сообщения от нейросети».',
      'Waits for a task in a JSON file (written by a neural network or by you), pastes the text into the '
          'input box of a chat and sends it; can wait for a given time. Details — the help section '
          '“Messages from a neural network”.',
      _desc),
  'param.ai_message.window.label': Msg('Окно чата (процесс)', 'Chat window (process)', _label),
  'param.ai_message.window.help': Msg(
      'Имя процесса окна, куда писать: chrome.exe, msedge.exe, claude.exe, telegram.exe …',
      'The process name of the window to write to: chrome.exe, msedge.exe, claude.exe, telegram.exe …',
      _help),
  'param.ai_message.point.label': Msg('Поле ввода (x, y от окна)', 'Input box (x, y from the window)', _label),
  'param.ai_message.point.help': Msg(
      'Инструменты → «от окна» → «Взять координаты кликом» — щёлкните по полю ввода',
      'Tools → “from window” → “Take coordinates with a click” — click the input box',
      _help),
  'param.ai_message.file.label': Msg('Файл задания', 'Task file', _label),
  'param.ai_message.file.help': Msg(
      'В папке files (или полный путь). В нём: {"prompt": "текст", "time": "05:00", "ready": true}',
      'In the files folder (or a full path). Inside: {"prompt": "text", "time": "05:00", "ready": true}',
      _help),
  'param.ai_message.send.label': Msg('Клавиша «Отправить»', 'The “Send” key', _label),
  'param.ai_message.send.help': Msg('Обычно enter; в некоторых чатах ctrl+enter',
      'Usually enter; ctrl+enter in some chats', _help),

  'template.library.title': Msg('Библиотека функций', 'Function library', _list),
  'template.library.subtitle': Msg('Общие действия для нескольких скриптов', 'Shared actions for several scripts', _sub),
  'template.library.description': Msg(
      'Скрипт с функциями, которые подключаются в другие скрипты строкой use("Имя"). '
          'Исправили функцию здесь — исправилось во всех скриптах. Код внизу — проверка: '
          'при use он не выполняется, а сам по себе скрипт его запустит.',
      'A script with functions that other scripts include with the line use("Name"). '
          'Fix a function here and it is fixed in all scripts. The code at the bottom is a check: '
          'it does not run with use, only when the script runs on its own.',
      _desc),
  'param.library.key.label': Msg('Клавиша атаки (для примера)', 'Attack key (an example)', _label),
  'param.library.key.help': Msg('Пример функции нажимает её — замените на свои действия',
      'The example function presses it — replace with your own actions', _help),
};
