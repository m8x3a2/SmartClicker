// Interface messages for storage.
import 'catalog.dart';

const storageMessages = <String, Msg>{
  'backup.scriptsPicturesNotes': Msg(
    "скриптов: {arg0}, картинок: {arg1}, заметок: {arg2}",
    "scripts: {arg0}, pictures: {arg1}, notes: {arg2}",
    'backup',
  ),
  'backup.invalidSmartclickerBackupManifestMissing': Msg(
    "Это не резервная копия SmartClicker (нет описания внутри)",
    "Invalid SmartClicker backup. Manifest missing.",
    'backup',
  ),
  'clip_history.files': Msg("{arg0} файлов: {arg1}{arg2}", "{arg0} files: {arg1}{arg2}", 'clip_history'),
  'clip_history.picture': Msg("Картинка {arg0}×{arg1}", "Picture {arg0}×{arg1}", 'clip_history'),
  'data_location.alreadyUsingThisFolder': Msg(
    "Это и есть текущая папка с данными",
    "Already using this folder",
    'data_location',
  ),
  'data_location.chooseAFolderOutsideThe': Msg(
    "Новая папка не может быть внутри текущей",
    "Choose a folder outside the current folder",
    'data_location',
  ),
  'data_location.cannotWriteToChooseAnother': Msg(
    "В папку {arg0} нельзя записывать. Выберите другую (например, в «Документах»)",
    "Cannot write to {arg0}. Choose another folder.",
    'data_location',
  ),
  'data_location.smartclickerDataAlreadyExistsHere': Msg(
    "В новой папке уже есть данные SmartClicker",
    "SmartClicker data already exists here",
    'data_location',
  ),
  'data_location.onlyOfFilesCopiedOriginal': Msg(
    "Скопировалось не всё ({arg0} из {arg1} файлов). Старые данные не тронуты",
    "Only {arg0} of {arg1} files copied. Original files retained.",
    'data_location',
  ),
  'data_location.unused': Msg("{arg0} (не используется)", "{arg0} (unused)", 'data_location'),
  'data_location.unused2408': Msg(
    "{arg0} (не используется {arg1})",
    "{arg0} (unused {arg1})",
    'data_location',
  ),
  'schedule_task.everyMin': Msg("каждые {arg0} мин", "every {arg0} min", 'schedule_task'),
  'schedule_task.onceOnAt': Msg(
    "один раз {arg0} в {arg1}{arg2}",
    "once on {arg0} at {arg1}{arg2}",
    'schedule_task',
  ),
  'schedule_task.completed': Msg(" — выполнено", " — completed", 'schedule_task'),
  'schedule_task.dailyAt': Msg("каждый день в {arg0}", "daily at {arg0}", 'schedule_task'),
  'script_store.enterAName': Msg("Введите имя", "Enter a name", 'script_store'),
  'script_store.enterASingleNameWithout': Msg(
    "Здесь нужно одно имя, без «/»",
    "Enter a single name without \"/\"",
    'script_store',
  ),
  'script_store.invalidCharactersUseLettersNumbers': Msg(
    "Нельзя использовать: {arg0}\nМожно: буквы, цифры, пробел и _ - . ( )",
    "Invalid characters: {arg0}. Use letters, numbers, spaces or punctuation allowed in file names.",
    'script_store',
  ),
  'script_store.namesCannotConsistOfDots': Msg(
    "Имя не может состоять из точек или заканчиваться точкой",
    "Names cannot consist of dots or end in a dot.",
    'script_store',
  ),
  'script_store.isAReservedWindowsName': Msg(
    "«{arg0}» — служебное имя Windows, выберите другое",
    "“{arg0}” is a reserved Windows name. Choose another.",
    'script_store',
  ),
  'script_store.nameTooLongMaximumCharacters': Msg(
    "Слишком длинное имя (больше 80 символов)",
    "Name too long (maximum 80 characters)",
    'script_store',
  ),
  'settings_patch.coordinatesInPercentagesTrueOr': Msg(
    "Формат координат: проценты (true) или пиксели (false)",
    "Coordinates in percentages (true) or pixels (false)",
    'settings_patch',
  ),
  'settings_patch.markerShapeDotRingOr': Msg(
    "Вид отметки клика: \"dot\", \"ring\", \"cross\"",
    "Marker shape \"dot\", \"ring\" or \"cross\"",
    'settings_patch',
  ),
  'settings_patch.markerColorAsAXrrggbb': Msg(
    "Цвет отметки клика (число 0xRRGGBB, например 15026253)",
    "Marker color as a 0xRRGGBB number",
    'settings_patch',
  ),
  'settings_patch.markerSizeInPixels': Msg(
    "Размер отметки клика, px",
    "Marker size in pixels",
    'settings_patch',
  ),
  'settings_patch.pickCoordinatesRelativeToThe': Msg(
    "«Взять координаты кликом» от окна (with_window)",
    "Pick coordinates relative to the window (with_window)",
    'settings_patch',
  ),
  'settings_patch.freezeScreenDuringSelection': Msg(
    "Стоп-кадр при выборе точки и области",
    "Freeze screen during selection",
    'settings_patch',
  ),
  'settings_patch.pointMarkerColorXrrggbb': Msg(
    "Цвет точек-ориентиров (0xRRGGBB)",
    "Point marker color (0xRRGGBB)",
    'settings_patch',
  ),
  'settings_patch.pointMarkerSizeInPixels': Msg(
    "Размер точек-ориентиров, px",
    "Point marker size in pixels",
    'settings_patch',
  ),
  'settings_patch.wrapLongLinesInThe': Msg(
    "Переносить длинные строки кода (иначе прокрутка вбок)",
    "Wrap long lines in the editor",
    'settings_patch',
  ),
  'settings_patch.toggleMiniPanelShortcut': Msg(
    "Клавиша: свернуть в мини-панель / развернуть",
    "Toggle mini panel shortcut",
    'settings_patch',
  ),
  'settings_patch.useMiniPanelDuringScript': Msg(
    "Сворачивать в мини-панель на время работы скрипта",
    "Use mini panel during script runs",
    'settings_patch',
  ),
  'settings_patch.startInTrayAtWindows': Msg(
    "При запуске с Windows сразу сворачивать в трей",
    "Start in tray at Windows sign-in",
    'settings_patch',
  ),
  'settings_patch.clipboardHistory': Msg("История буфера обмена", "Clipboard history", 'settings_patch'),
  'settings_patch.maximumClipboardEntries': Msg(
    "История буфера: сколько записей хранить",
    "Maximum clipboard entries",
    'settings_patch',
  ),
  'settings_patch.clipboardHistoryLimitInMb': Msg(
    "История буфера: сколько мегабайт хранить",
    "Clipboard history limit in MB",
    'settings_patch',
  ),
  'settings_patch.clipboardHistoryShortcut': Msg(
    "Клавиша истории буфера",
    "Clipboard history shortcut",
    'settings_patch',
  ),
  'settings_patch.pasteInSequence': Msg("Буфер: вставлять по очереди", "Paste in sequence", 'settings_patch'),
  'settings_patch.dailyBackup': Msg("Каждый день — резервная копия", "Daily backup", 'settings_patch'),
  'settings_patch.emergencyStopShortcut': Msg(
    "Аварийная остановка (клавиша)",
    "Emergency stop shortcut",
    'settings_patch',
  ),
  'settings_patch.pauseOrResumeShortcut': Msg(
    "Пауза / продолжить (клавиша)",
    "Pause or resume shortcut",
    'settings_patch',
  ),
  'settings_patch.toggleRecordingShortcut': Msg(
    "Начать / остановить запись (клавиша)",
    "Toggle recording shortcut",
    'settings_patch',
  ),
  'settings_patch.insertPointShortcut': Msg(
    "Вставить точку под курсором (клавиша)",
    "Insert point shortcut",
    'settings_patch',
  ),
  'settings_patch.ghostModeShortcut': Msg("Призрак (клавиша)", "Ghost mode shortcut", 'settings_patch'),
  'settings_patch.pointMarkerShortcut': Msg(
    "Точка-ориентир под курсором (клавиша)",
    "Point marker shortcut",
    'settings_patch',
  ),
  'settings_patch.runCurrentScriptShortcut': Msg(
    "Запустить открытый скрипт (клавиша)",
    "Run current script shortcut",
    'settings_patch',
  ),
  'settings_patch.blockShortcutsInOtherApplications': Msg(
    "Не пропускать горячие клавиши в другие программы",
    "Block shortcuts in other applications",
    'settings_patch',
  ),
  'settings_patch.timeLimitInMinutesUnlimited': Msg(
    "Остановить скрипт через, мин (0 — без ограничения)",
    "Time limit in minutes (0 unlimited)",
    'settings_patch',
  ),
  'settings_patch.maximumIterationsUnlimited': Msg(
    "Остановить после N повторений циклов (0 — без ограничения)",
    "Maximum iterations (0 unlimited)",
    'settings_patch',
  ),
  'settings_patch.watchdogInMinutesDisabled': Msg(
    "Сторожевой таймер, мин (0 — выключен)",
    "Watchdog in minutes (0 disabled)",
    'settings_patch',
  ),
  'settings_patch.allowExternalRunsRun': Msg(
    "Разрешить запуск скриптов извне (--run)",
    "Allow external runs (--run)",
    'settings_patch',
  ),
  'settings_patch.writeStatusToFilesState': Msg(
    "Писать состояние скрипта в files\\state.json",
    "Write status to files/state.json",
    'settings_patch',
  ),
  'settings_patch.dryRunForAllScripts': Msg(
    "Тест без кликов (все запуски только показывают действия)",
    "Dry run for all scripts",
    'settings_patch',
  ),
  'settings_patch.mouseRecordingModeClicksHover': Msg(
    "Что записывать от мыши: \"clicks\", \"hover\", \"full\"",
    "Mouse recording mode \"clicks\", \"hover\" or \"full\"",
    'settings_patch',
  ),
  'settings_patch.cursorStopThresholdInMs': Msg(
    "Считать остановкой курсора, мс",
    "Cursor stop threshold in ms",
    'settings_patch',
  ),
  'settings_patch.restrictRecordedClicksToThe': Msg(
    "Запись: клики только в своё окно",
    "Restrict recorded clicks to the target window",
    'settings_patch',
  ),
  'settings_patch.recordTypingWithType': Msg(
    "Записывать набранный текст как type()",
    "Record typing with type()",
    'settings_patch',
  ),
  'settings_patch.smartRecordingDelays': Msg(
    "Умные паузы при записи",
    "Smart recording delays",
    'settings_patch',
  ),
  'settings_patch.typingDelayInMs': Msg(
    "Пауза между буквами type(), мс",
    "Typing delay in ms",
    'settings_patch',
  ),
  'settings_patch.saveErrorReports': Msg(
    "При ошибке сохранять отчёт",
    "Save error reports",
    'settings_patch',
  ),
  'settings_patch.ocrEnginePaddleAccurateOr': Msg(
    "Распознавание текста: \"paddle\" (точное) или \"windows\" (быстрое)",
    "OCR engine \"paddle\" (accurate) or \"windows\" (fast)",
    'settings_patch',
  ),
  'settings_patch.invalidJsonTryRundelaysec': Msg(
    "Это не JSON. Нужно вида {\"runDelaySec\": 5}",
    "Invalid JSON. Try {\"runDelaySec\": 5}.",
    'settings_patch',
  ),
  'settings_patch.expectedAnObjectSuchAs': Msg(
    "Нужен объект в фигурных скобках: {\"ключ\": значение}",
    "Expected an object such as {\"runDelaySec\": 5}",
    'settings_patch',
  ),
  'settings_patch.cannotChangeThisOptionHere': Msg(
    "эту настройку так не меняют",
    "cannot change this option here",
    'settings_patch',
  ),
  'settings_patch.unknownSetting': Msg("нет такой настройки", "unknown setting", 'settings_patch'),
  'settings_patch.invalidValue': Msg("неверное значение: {arg0}", "invalid value {arg0}", 'settings_patch'),
  'settings_patch.invalidValueWouldBecome': Msg(
    "неверное значение: {arg0} (будет {arg1})",
    "invalid value {arg0} (would become {arg1})",
    'settings_patch',
  ),
  'settings_patch.currently': Msg(
    "  {arg0} — {arg1} (сейчас {arg2})",
    "  {arg0} — {arg1} (currently {arg2})",
    'settings_patch',
  ),
  'share_pack.runsArbitraryWindowsCommands': Msg(
    "выполняет любую команду Windows",
    "runs arbitrary Windows commands",
    'share_pack',
  ),
  'share_pack.canShutDownRestartOr': Msg(
    "может выключить, перезагрузить или усыпить компьютер",
    "can shut down, restart or suspend your computer",
    'share_pack',
  ),
  'share_pack.closesPrograms': Msg("закрывает программы", "closes programs", 'share_pack'),
  'share_pack.writesFilesToDisk': Msg("записывает файлы на диск", "writes files to disk", 'share_pack'),
  'share_pack.appendsToFilesOnDisk': Msg(
    "дописывает в файлы на диске",
    "appends to files on disk",
    'share_pack',
  ),
  'share_pack.writesJsonFiles': Msg("записывает JSON-файлы на диске", "writes JSON files", 'share_pack'),
  'share_pack.opensProgramsFilesOrLinks': Msg(
    "запускает программы, файлы или ссылки",
    "opens programs, files or links",
    'share_pack',
  ),
  'share_pack.import': Msg("{arg0} (импорт)", "{arg0} (import)", 'share_pack'),
  'share_pack.import2474': Msg("{arg0} (импорт {arg1})", "{arg0} (import {arg1})", 'share_pack'),
  'trash.allScripts': Msg("Все скрипты ({arg0})", "All scripts ({arg0})", 'trash'),
  'trash.folder': Msg("Папка «{arg0}» ({arg1})", "Folder “{arg0}” ({arg1})", 'trash'),
  'trash.picture': Msg("Картинка «{arg0}»", "Picture “{arg0}”", 'trash'),
  'trash.script': Msg("Скрипт «{arg0}»", "Script “{arg0}”", 'trash'),
  'zip.invalidZipArchive': Msg("это не ZIP-архив", "invalid ZIP archive", 'zip'),
  'zip.corruptArchive': Msg("архив повреждён", "corrupt archive", 'zip'),
  'zip.unsupportedCompressionIn': Msg(
    "неподдерживаемое сжатие в файле {arg0}",
    "unsupported compression in {arg0}",
    'zip',
  ),
};
