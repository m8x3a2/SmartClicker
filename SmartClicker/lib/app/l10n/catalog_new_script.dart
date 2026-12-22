// Texts of the "New script" dialog.

import 'catalog.dart';

const newScriptStrings = <String, Msg>{
  'newScript.title': Msg('Новый скрипт', 'New script', 'заголовок окна «Новый скрипт»'),
  'newScript.template': Msg('Шаблон', 'Template', 'окно «Новый скрипт»: список шаблонов в узком окне'),
  'newScript.name': Msg(
    'Имя скрипта{where}',
    'Script name{where}',
    'окно «Новый скрипт»: поле имени; {where} — « в папке …» или пусто',
  ),
  'newScript.fromSaved': Msg(
    'Выбрать из сохранённых',
    'Choose a saved one',
    'окно «Новый скрипт»: меню у поля картинки',
  ),
  'newScript.pickRegion': Msg(
    'Выделить область',
    'Select region',
    'окно «Новый скрипт»: кнопка рядом с полем области',
  ),
  'newScript.pickRegion.tip': Msg(
    'Обведите область мышью на экране — координаты экрана ({format}, формат меняется в настройках) встанут в поле.\n'
        'Окно на это время уступит место. Esc или правая кнопка — отмена',
    'Draw the region with the mouse on the screen — screen coordinates ({format}, the format is set in the settings) go into the field.\n'
        'The window steps aside meanwhile. Esc or the right button — cancel',
    'подсказка кнопки «Выделить область»; {format} — «в процентах» / «в пикселях»',
  ),
  'newScript.pickRegion.busy': Msg(
    'Сначала остановите скрипт',
    'Stop the script first',
    'подсказка кнопки «Выделить область», пока работает скрипт',
  ),
  'newScript.fixFields': Msg(
    'Исправьте поля, отмеченные красным',
    'Fix the fields marked in red',
    'окно «Новый скрипт»: под кодом',
  ),
  'newScript.checkOk': Msg('Проверка: ошибок нет', 'Check: no errors', 'окно «Новый скрипт»: под кодом'),
  'newScript.missingPicture': Msg(
    '• Картинки «{name}» пока нет — вырежьте её до запуска: Инструменты → Выделить область',
    '• There is no picture “{name}” yet — cut it out before the run: Tools → Select region',
    'окно «Новый скрипт»: под кодом',
  ),
  'newScript.footer': Msg(
    'Код можно поменять после создания. Наведите мышь на имя картинки — увидите её',
    'The code can be changed after creating. Point at a picture name to see it',
    'окно «Новый скрипт»: внизу слева',
  ),
  'newScript.create': Msg('Создать', 'Create', 'окно «Новый скрипт»: кнопка'),
};
