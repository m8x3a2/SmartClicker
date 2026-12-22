// Texts of Settings → "Language" and of loading / saving a translation file.

import 'catalog.dart';

const _err = 'ошибка при загрузке файла перевода (после «Перевод не загружен»)';

const languageStrings = <String, Msg>{
  'language.card': Msg('Язык', 'Language', 'Настройки: заголовок блока'),
  'language.row': Msg('Язык интерфейса', 'Interface language', 'Настройки → Язык: строка с выбором языка'),
  'language.row.hint': Msg(
    'При смене языка команды и файлы скриптов сохраняются. '
        'Новые примеры и справка открываются на выбранном языке',
    'Changing languages keeps ClickScript commands and script files intact. '
        'New examples and help follow the selected language.',
    'Настройки → Язык: пояснение под выбором языка',
  ),
  'language.missing': Msg(
    'Без перевода строк: {count} — вместо них английский',
    'Untranslated strings: {count} — English is shown instead',
    'Настройки → Язык: для загруженного языка',
  ),
  'language.file': Msg(
    'Свой перевод',
    'Your own translation',
    'Настройки → Язык: строка с кнопками перевода',
  ),
  'language.file.hint': Msg(
    '«Выгрузить» сохраняет английский образец JSON. Переведите значения "text", впишите название '
        'языка в "_language" и выберите «Загрузить». Подстановки в фигурных скобках, например {name}, '
        'оставьте как есть',
    '“Export” saves an English JSON sample. Translate the "text" values, put the name of your language '
        'into "_language" and choose “Load”. Keep the placeholders in curly braces, such as {name}, as they are',
    'Настройки → Язык: пояснение к кнопкам перевода',
  ),
  'language.export': Msg('Выгрузить перевод…', 'Export translation…', 'Настройки → Язык: кнопка'),
  'language.import': Msg('Загрузить перевод…', 'Load translation…', 'Настройки → Язык: кнопка'),
  'language.remove': Msg(
    'Удалить этот перевод',
    'Remove this translation',
    'Настройки → Язык: кнопка для загруженного языка',
  ),
  'language.remove.ask': Msg(
    'Удалить перевод «{language}»? Интерфейс станет английским.',
    'Remove the translation “{language}”? The interface becomes English.',
    'вопрос перед удалением перевода',
  ),

  'language.export.dialog': Msg('Выгрузить перевод', 'Export translation', 'заголовок окна сохранения файла'),
  'language.export.done': Msg('Образец перевода сохранён', 'Translation sample saved', 'уведомление'),
  'language.export.done.body': Msg('Строк: {count}\n{path}', 'Strings: {count}\n{path}', 'текст уведомления'),
  'language.export.failed': Msg('Не удалось сохранить образец', 'Could not save the sample', 'уведомление'),
  'language.import.dialog': Msg(
    'Загрузить перевод (.json)',
    'Load translation (.json)',
    'заголовок окна выбора файла',
  ),
  'language.import.done': Msg(
    'Перевод загружен: {language}',
    'Translation loaded: {language}',
    'уведомление',
  ),
  'language.import.done.body': Msg(
    'Переведено строк: {done} из {total}. Без перевода (будет английский): {missing}',
    'Translated strings: {done} of {total}. Untranslated (English is shown): {missing}',
    'текст уведомления после загрузки',
  ),
  'language.import.broken': Msg(
    '\nИспорчены подстановки в строках: {count} (будет английский): {keys}',
    '\nBroken placeholders in strings: {count} (English is shown): {keys}',
    'продолжение уведомления: строки, где пропали или появились {…}',
  ),
  'language.import.unknown': Msg(
    '\nНезнакомых ключей пропущено: {count}',
    '\nUnknown keys skipped: {count}',
    'продолжение уведомления: ключи, которых нет в программе',
  ),
  'language.import.failed': Msg('Перевод не загружен', 'Translation not loaded', 'уведомление'),
  'language.import.failed.body': Msg(
    '{error}\nОстался прежний язык: {language}',
    '{error}\nThe language stays: {language}',
    'текст уведомления; {error} — причина',
  ),
  'language.load.failed': Msg(
    'Перевод «{language}» не загрузился',
    'The translation “{language}” did not load',
    'уведомление при запуске программы',
  ),
  'language.load.failed.body': Msg(
    '{error}\nПока интерфейс на английском',
    '{error}\nThe interface is in English for now',
    'текст уведомления при запуске',
  ),

  'language.error.read': Msg(
    'Не удалось прочитать файл: {detail}',
    'Could not read the file: {detail}',
    _err,
  ),
  'language.error.tooBig': Msg(
    'Файл слишком большой для перевода (больше 5 МБ)',
    'The file is too big for a translation (over 5 MB)',
    _err,
  ),
  'language.error.notJson': Msg('Это не JSON: {detail}', 'This is not JSON: {detail}', _err),
  'language.error.notObject': Msg(
    'Нужен объект JSON в фигурных скобках, как в выгруженном образце',
    'A JSON object in curly braces is needed, as in the exported sample',
    _err,
  ),
  'language.error.noName': Msg(
    'Не указано название языка: заполните "_language"',
    'The language has no name: fill in "_language"',
    _err,
  ),
  'language.error.badName': Msg(
    'Название языка в "_language" — до 40 символов, без кавычек и слэшей',
    'The language name in "_language" — up to 40 characters, no quotes or slashes',
    _err,
  ),
  'language.error.builtinName': Msg(
    '«{language}» уже есть в программе — назовите свой язык иначе',
    '“{language}” is built in — give your language another name',
    _err,
  ),
  'language.error.badValue': Msg(
    'Строка «{key}»: нужен объект с полем "text"',
    'String “{key}”: an object with a "text" field is needed',
    _err,
  ),
  'language.error.empty': Msg(
    'В файле нет ни одной переведённой строки',
    'The file has no translated strings',
    _err,
  ),
};
