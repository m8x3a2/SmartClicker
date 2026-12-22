// Interface messages for engine.
import 'catalog.dart';

const engineMessages = <String, Msg>{
  'runner.engineFailure': Msg("Сбой движка: {arg0}", "Engine failure: {arg0}", 'runner'),
  'runtime.total': Msg("[{arg0}, … всего {arg1}]", "[{arg0}, … {arg1} total]", 'runtime'),
  'runtime.total2086': Msg("{{arg0}, … всего {arg1}}", "{{arg0}, … {arg1} total}", 'runtime'),
  'runtime.unhandledException': Msg(
    "Необработанное исключение: {arg0}",
    "Unhandled exception: {arg0}",
    'runtime',
  ),
  'runtime.internalError': Msg(
    "Внутренняя ошибка: {arg0}\n{arg1}",
    "Internal error: {arg0}\n{arg1}",
    'runtime',
  ),
  'runtime.timeLimitReachedMin': Msg(
    "Сработал лимит времени: {arg0} мин",
    "Time limit reached: {arg0} min",
    'runtime',
  ),
  'runtime.watchdogTimeoutAfterWithoutActions': Msg(
    "Сторожевой таймер: {arg0} без единого действия — похоже, скрипт завис (ждёт то, что не появится). Настройки → Запуск → «Сторожевой таймер» или set_option(\"watchdog\", …)",
    "Watchdog timeout after {arg0} without actions. Check Settings or set_option(\"watchdog\", …).",
    'runtime',
  ),
  'runtime.loopLimitReachedIterations': Msg(
    "Сработал лимит циклов: {arg0} повторений",
    "Loop limit reached: {arg0} iterations",
    'runtime',
  ),
  'runtime_args.expectedNumberGot': Msg(
    "{arg0}: ожидалось число, получено {arg1}",
    "{arg0}: expected number, got {arg1}",
    'runtime_args',
  ),
  'runtime_args.expectedString': Msg("{arg0}: ожидалась строка", "{arg0}: expected string", 'runtime_args'),
  'runtime_args.missingCoordinate': Msg(
    "{arg0}: не задана координата {arg1}",
    "{arg0}: missing {arg1} coordinate",
    'runtime_args',
  ),
  'runtime_args.expectedXYWidthAnd': Msg(
    "{arg0}: область задаётся четырьмя числами — x, y, ширина, высота",
    "{arg0}: expected x, y, width and height",
    'runtime_args',
  ),
  'runtime_args.paddleocrUnavailableUsingWindowsOcr': Msg(
    "Точное распознавание (PaddleOCR) не установлено — читаю быстрым встроенным в Windows",
    "PaddleOCR unavailable. Using Windows OCR.",
    'runtime_args',
  ),
  'runtime_args.textRecognition': Msg(
    "Распознавание текста: {arg0}",
    "Text recognition: {arg0}",
    'runtime_args',
  ),
  'runtime_args.imageMissingSaveItWith': Msg(
    "{arg0}: картинка \"{arg1}\" не найдена ({arg2}). Сохраните её командой screenshot(\"{arg3}\", x, y, w, h) или кнопкой «Вырезать картинку»",
    "{arg0}: image \"{arg1}\" missing ({arg2}). Save it with screenshot(\"{arg3}\", x, y, w, h) or capture a region.",
    'runtime_args',
  ),
  'runtime_args.modeMustBeAvgMedian': Msg(
    "{arg0}: mode — \"avg\" (среднее), \"median\" (медиана) или \"main\" (основной цвет)",
    "{arg0}: mode must be \"avg\", \"median\" or \"main\"",
    'runtime_args',
  ),
  'runtime_args.byMustBeRgbHue': Msg(
    "{arg0}: by — \"rgb\", \"hue\" (оттенок) или \"bright\" (яркость)",
    "{arg0}: by must be \"rgb\", \"hue\" or \"bright\"",
    'runtime_args',
  ),
  'runtime_args.maxMustBeAtLeast': Msg(
    "{arg0}: max должен быть не меньше 1",
    "{arg0}: max must be at least 1",
    'runtime_args',
  ),
  'runtime_args.scaleMustBePositive': Msg(
    "{arg0}: scale должен быть больше нуля",
    "{arg0}: scale must be positive",
    'runtime_args',
  ),
  'runtime_args.scaleMustBeANumber': Msg(
    "{arg0}: scale — число (1.5), диапазон (0.5..2) или \"auto\"",
    "{arg0}: scale must be a number, range or \"auto\"",
    'runtime_args',
  ),
  'runtime_args.scaleRangeTooWide': Msg(
    "{arg0}: слишком широкий диапазон scale",
    "{arg0}: scale range too wide",
    'runtime_args',
  ),
  'runtime_args.expectedColorRrggbbGot': Msg(
    "Цвет задаётся как \"#RRGGBB\", получено {arg0}",
    "Expected color \"#RRGGBB\", got {arg0}",
    'runtime_args',
  ),
  'runtime_args.expectedCaseIgnoreOrExact': Msg(
    "{arg0}: case может быть \"ignore\" (по умолчанию — регистр не важен) или \"exact\", а не \"{arg1}\"",
    "{arg0}: expected case \"ignore\" or \"exact\", got \"{arg1}\"",
    'runtime_args',
  ),
  'runtime_input.bringingForward': Msg(
    "Окно \"{arg0}\" не спереди — вывожу вперёд",
    "Bringing \"{arg0}\" forward",
    'runtime_input',
  ),
  'runtime_input.dryRunBringForward': Msg(
    "[тест] вывести вперёд окно \"{arg0}\"",
    "[dry run] bring \"{arg0}\" forward",
    'runtime_input',
  ),
  'runtime_input.cannotFocusWaiting': Msg(
    "Окно \"{arg0}\" не удалось вывести вперёд (нет окна?) — жду…",
    "Cannot focus \"{arg0}\". Waiting…",
    'runtime_input',
  ),
  'runtime_input.windowInactiveWaiting': Msg(
    "Окно \"{arg0}\" не активно — жду…",
    "Window \"{arg0}\" inactive. Waiting…",
    'runtime_input',
  ),
  'runtime_input.windowActiveResuming': Msg(
    "Окно \"{arg0}\" снова активно, продолжаю",
    "Window \"{arg0}\" active. Resuming.",
    'runtime_input',
  ),
  'runtime_input.ghostModeInputSkipped': Msg(
    "👻 {arg0} — призрак: не нажато",
    "👻 {arg0} — ghost mode, input skipped",
    'runtime_input',
  ),
  'runtime_input.doubleClick': Msg("двойной клик", "double-click", 'runtime_input'),
  'runtime_input.click': Msg("клик", "click", 'runtime_input'),
  'runtime_input.unknownKeyInTryEnter': Msg(
    "Неизвестная клавиша \"{arg0}\" в \"{arg1}\". Примеры: \"enter\", \"ctrl+c\", \"f5\", \"a\", \"left\"",
    "Unknown key \"{arg0}\" in \"{arg1}\". Try \"enter\" or \"ctrl+c\".",
    'runtime_input',
  ),
  'runtime_input.noWindowTitledUsingTop': Msg(
    "Окно \"{arg0}\" не найдено по заголовку — беру верхнее окно программы {arg1}: \"{arg2}\"",
    "No window titled \"{arg0}\". Using top window of {arg1}: \"{arg2}\"",
    'runtime_input',
  ),
  'runtime_reactions.everyMinimumIntervalIsMs': Msg(
    "every: слишком часто — не меньше 100 мс",
    "every: minimum interval is 100 ms",
    'runtime_reactions',
  ),
  'runtime_reactions.onImageAreaMustBe': Msg(
    "on_image: area — четыре числа [x, y, w, h]",
    "on_image: area must be [x, y, w, h]",
    'runtime_reactions',
  ),
  'runtime_reactions.watchExpectedACallbackFunction': Msg(
    "watch: нужна функция — watch(x, y, w, h, () => { … }, when: \"изменилась\")",
    "watch: expected a callback function",
    'runtime_reactions',
  ),
  'runtime_reactions.watchSpecifyXYWidth': Msg(
    "watch: область задаётся четырьмя числами — x, y, ширина, высота (без области — весь экран)",
    "watch: specify x, y, width and height",
    'runtime_reactions',
  ),
  'runtime_reactions.watchExpectedChangedFfBrighter': Msg(
    "watch: when — \"изменилась\", \"#FF0000\" (стала цветом), \"светлее 120\", \"темнее 80\" или \"не меняется 10s\"",
    "watch: expected \"changed\", \"#FF0000\", \"brighter 120\", \"darker 80\" or \"still 10s\"",
    'runtime_reactions',
  ),
  'runtime_reactions.expectedAFunctionAsThe': Msg(
    "{arg0}: вторым аргументом нужна функция: {arg1}(…, () => { … })",
    "{arg0}: expected a function as the second argument of {arg1}",
    'runtime_reactions',
  ),
  'runtime_reactions.key': Msg("клавиша", "key", 'runtime_reactions'),
  'runtime_reactions.every': Msg("каждые", "every", 'runtime_reactions'),
  'runtime_reactions.reaction': Msg(
    "⚡ Реакция ({arg0} {arg1})",
    "⚡ Reaction ({arg0} {arg1})",
    'runtime_reactions',
  ),
  'runtime_safety.reviewSafeguardsInSettingsRun': Msg(
    "Выключить защиту: Настройки → Запуск → «Защита от самоуничтожения»",
    "Review safeguards in Settings → Run.",
    'runtime_safety',
  ),
  'runtime_safety.safeguardBlocked': Msg(
    "{arg0}: защита от самоуничтожения не дала {arg1} — {arg2}. {arg3}",
    "{arg0}: safeguard blocked {arg1} — {arg2}. {arg3}",
    'runtime_safety',
  ),
  'runtime_safety.killProcessCannotCloseSmartclicker': Msg(
    "kill_process: скрипт не может закрыть сам SmartClicker (остановить скрипт — stop())",
    "kill_process: cannot close SmartClicker from a script. Use stop().",
    'runtime_safety',
  ),
  'runtime_safety.killProcessProtectedWindowsProcess': Msg(
    "kill_process(\"{arg0}\"): «{arg1}» — часть Windows, без неё пропадёт рабочий стол или ввод; защита от самоуничтожения не даёт её завершить. {arg2}",
    "kill_process(\"{arg0}\"): protected Windows process “{arg1}”. {arg2}",
    'runtime_safety',
  ),
  'runtime_safety.blockedBySafeguards': Msg(
    "{arg0}(\"{arg1}\"): {arg2} — защита от самоуничтожения. {arg3}",
    "{arg0}(\"{arg1}\"): {arg2} blocked by safeguards. {arg3}",
    'runtime_safety',
  ),
  'runtime_show.showLabelCannotBeEmpty': Msg(
    "show: подпись не может быть пустой — show(\"Убито\", kills)",
    "show: label cannot be empty",
    'runtime_show',
  ),
  'runtime_show.showLimitOfValuesUse': Msg(
    "show: на панели помещается {arg0} значения — уберите лишнее: show(\"{arg1}\") без значения",
    "show: limit of {arg0} values. Use show(\"{arg1}\") without a value to remove one.",
    'runtime_show',
  ),
  'runtime_use.useTooManyImportedScripts': Msg(
    "use: подключено слишком много скриптов (больше 50)",
    "use: too many imported scripts (limit 50)",
    'runtime_use',
  ),
};
