// Interface messages for system.
import 'catalog.dart';

const systemMessages = <String, Msg>{
  'access.unsupportedPlatform': Msg("Эта система пока не поддерживается", "Unsupported platform", 'access'),
  'access.inputAndScreenCaptureAre': Msg(
    "Клики, клавиши и снимки экрана работают только в Windows. Android и Linux — следующие этапы.",
    "Input and screen capture are available on Windows only.",
    'access',
  ),
  'access.administratorPrivileges': Msg("Права администратора", "Administrator privileges", 'access'),
  'access.runningAsAdministratorInputCan': Msg(
    "Программа запущена от имени администратора: клики и клавиши доходят до любых окон, в том числе до программ, запущенных от администратора.",
    "Running as administrator. Input can reach elevated applications.",
    'access',
  ),
  'access.standardPrivileges': Msg("Обычные права", "Standard privileges", 'access'),
  'access.noElevatedApplicationsDetected': Msg(
    "Этого хватает почти всегда. Сейчас нет открытых программ, запущенных от администратора. Если такая появится (некоторые игры и их лаунчеры, Диспетчер задач), клики и клавиши до неё не дойдут — Windows это запрещает. Тогда перезапустите SmartClicker от администратора.",
    "No elevated applications detected.",
    'access',
  ),
  'access.restartAsAdministrator': Msg(
    "Перезапустить от администратора",
    "Restart as administrator",
    'access',
  ),
  'access.elevatedApplicationsMayRejectInput': Msg(
    "Программы администратора: клики не дойдут",
    "Elevated applications may reject input",
    'access',
  ),
  'access.windowsBlocksInputFromRegular': Msg(
    "Эти программы запущены от имени администратора: {arg0}{arg1}. Windows не пускает в них клики и клавиши от обычной программы. Если скрипт должен с ними работать — перезапустите SmartClicker от администратора.",
    "Windows blocks input from regular programs to {arg0}{arg1}. If your script must interact with these windows, restart SmartClicker as administrator.",
    'access',
  ),
  'access.andMore': Msg(" и ещё {arg0}", " and {arg0} more", 'access'),
  'access.mouseAndKeyboard': Msg("Мышь и клавиатура", "Mouse and keyboard", 'access'),
  'access.mostApplicationsAcceptSimulatedInput': Msg(
    "Работают в обычных программах и играх. Некоторые игры с защитой от читов не принимают программный ввод — это не исправить настройками.",
    "Most applications accept simulated input. Some games restrict it.",
    'access',
  ),
  'access.screenCaptureColorsAndImage': Msg(
    "Снимок экрана, цвета, поиск картинок",
    "Screen capture, colors and image search",
    'access',
  ),
  'access.noExtraPermissionsRequiredProtected': Msg(
    "Работают без разрешений. Защищённое видео (фильмы в браузере, некоторые плееры) на снимке может выглядеть чёрным.",
    "No extra permissions required. Protected video may appear black.",
    'access',
  ),
  'access.accuratePaddleocrInstalledForRussian': Msg(
    "Точное (PaddleOCR): установлено — русский и английский.",
    "Accurate (PaddleOCR) installed for Russian and English.",
    'access',
  ),
  'access.paddleocrUnavailableScriptsWillUse': Msg(
    "Точное (PaddleOCR): не найдено — скрипты читают быстрым способом.",
    "PaddleOCR unavailable. Scripts will use Windows OCR.",
    'access',
  ),
  'access.fastWindowsUnavailable': Msg(
    "Быстрое (Windows): недоступно.",
    "Fast (Windows) unavailable.",
    'access',
  ),
  'access.fastWindows': Msg("Быстрое (Windows): {arg0}{arg1}.", "Fast (Windows): {arg0}{arg1}.", 'access'),
  'access.russianIsMissingAddIt': Msg(
    " — русского нет, его можно добавить в Параметры Windows → Время и язык → Язык",
    " — Russian is missing. Add it in Windows language settings.",
    'access',
  ),
  'access.openPictures': Msg("Открыть «Картинки»", "Open Pictures", 'access'),
  'access.availableAcrossApplicationsEvenWhen': Msg(
    "Работают из любой программы, даже когда SmartClicker свёрнут или в трее.",
    "Available across applications, even when minimized.",
    'access',
  ),
  'access.powerControls': Msg("Выключение компьютера", "Power controls", 'access'),
  'access.scriptsCanShutDownRestart': Msg(
    "Скриптам разрешено выключать, перезагружать и усыплять компьютер (system_power).",
    "Scripts can shut down, restart or suspend the computer.",
    'access',
  ),
  'access.powerCommandsSuchAsSystem': Msg(
    "Запрещено: system_power(\"shutdown\") и похожие команды остановят скрипт с ошибкой. Блокировка экрана разрешена всегда.",
    "Power commands such as system_power(\"shutdown\") will fail.",
    'access',
  ),
  'access.deny': Msg("Запретить", "Deny", 'access'),
  'access.allow': Msg("Разрешить", "Allow", 'access'),
  'access.enabledSchedulesAndAutomaticRuns': Msg(
    "Включён: после перезагрузки компьютера расписание и автозапуск по программе продолжат работать.",
    "Enabled. Schedules and automatic runs resume after sign-in.",
    'access',
  ),
  'access.disabledSchedulesAndTriggersRequire': Msg(
    "Выключен: расписание и автозапуск по программе работают, только пока SmartClicker открыт. После перезагрузки его нужно открыть самому.",
    "Disabled. Schedules and triggers require SmartClicker to be open.",
    'access',
  ),
  'access.disable': Msg("Выключить", "Disable", 'access'),
  'access.internet': Msg("Интернет", "Internet", 'access'),
  'access.noConnectionRequiredForNormal': Msg(
    "Не используется: программа ничего не отправляет. Сеть нужна только кнопке загрузки точного распознавания, если его нет.",
    "No connection required for normal use. Optional OCR downloads need a connection.",
    'access',
  ),
  'access.cpuTemperature': Msg("Температура процессора", "CPU temperature", 'access'),
  'access.unavailableWithoutAdditionalDriversOr': Msg(
    "Недоступна: Windows отдаёт её только драйверам и программам с особыми правами.",
    "Unavailable without additional drivers or privileges.",
    'access',
  ),
  'access.yourData': Msg("Ваши данные", "Your data", 'access'),
  'access.scriptsImagesLogsReportsAnd': Msg(
    "Скрипты, картинки, логи, отчёты и настройки лежат в {arg0}. Папку можно сменить в Настройках → «Папка с данными» (например, рядом с программой — для флешки).",
    "Scripts, images, logs, reports and settings are stored in {arg0}. Change the data folder in Settings.",
    'access',
  ),
  'access.openFolder': Msg("Открыть папку", "Open folder", 'access'),
  'safety.windowsStartedMinAgoPower': Msg(
    "Windows включена только {arg0} мин назад, а в первые {arg1} минут скрипты не выключают и не перезагружают компьютер (иначе скрипт из расписания или автозапуска может перезагружать его по кругу)",
    "Windows started {arg0} min ago. Power actions are disabled for the first {arg1} minutes to prevent restart loops.",
    'safety',
  ),
  'safety.aScriptRequestedAPower': Msg(
    "скрипт уже выключал или перезагружал компьютер {arg0} мин назад, а чаще раза в {arg1} минут это не делается (защита от петли перезагрузок)",
    "A script requested a power action {arg0} min ago. Minimum interval is {arg1} minutes.",
    'safety',
  ),
  'safety.thisIsTheSmartclickerData': Msg(
    "это папка данных SmartClicker (скрипты, настройки) — скрипт может писать только в папку files или в другие папки",
    "This is the SmartClicker data folder. Write to files or another location.",
    'safety',
  ),
  'safety.thisIsTheSmartclickerProgram': Msg(
    "это папка самой программы SmartClicker",
    "This is the SmartClicker program folder.",
    'safety',
  ),
};
