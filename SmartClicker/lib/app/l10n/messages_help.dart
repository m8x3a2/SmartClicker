// Interface messages for help.
import 'catalog.dart';

const helpMessages = <String, Msg>{
  'help_screen.overview': Msg("Возможности", "Overview", 'help_screen'),
  'help_screen.whatSmartclickerCanDo': Msg(
    "Что умеет программа — коротко",
    "What SmartClicker can do",
    'help_screen',
  ),
  'help_screen.whereToFindThings': Msg("Программа: где что", "Where to find things", 'help_screen'),
  'help_screen.anOverviewOfTheControls': Msg(
    "Где какая кнопка — план для нейросети",
    "An overview of the controls",
    'help_screen',
  ),
  'help_screen.gettingStarted': Msg("Для новичков", "Getting started", 'help_screen'),
  'help_screen.firstStepsRecordingAndShortcuts': Msg(
    "Первые 5 минут, запись, клавиши",
    "First steps, recording and shortcuts",
    'help_screen',
  ),
  'help_screen.blockEditor': Msg("Конструктор блоков", "Block editor", 'help_screen'),
  'help_screen.buildScriptsWithTheMouse': Msg(
    "Собрать скрипт мышью",
    "Build scripts with the mouse",
    'help_screen',
  ),
  'help_screen.picturesAndText': Msg("Картинки и текст", "Pictures and text", 'help_screen'),
  'help_screen.findAButtonOrRead': Msg(
    "Найти кнопку, прочитать надпись",
    "Find a button or read a label",
    'help_screen',
  ),
  'help_screen.regionsCoordinatesAndTimedReads': Msg(
    "Область, координаты, чтение раз в N минут",
    "Regions, coordinates and timed reads",
    'help_screen',
  ),
  'help_screen.aiMessages': Msg("Сообщения от нейросети", "AI messages", 'help_screen'),
  'help_screen.reviewAndSendGeneratedText': Msg(
    "Нейросеть пишет — скрипт отправляет",
    "Review and send generated text",
    'help_screen',
  ),
  'help_screen.usageExamples': Msg("Идеи использования", "Usage examples", 'help_screen'),
  'help_screen.filesAiAndExternalRuns': Msg(
    "Нейросеть, файлы, запуск извне",
    "Files, AI and external runs",
    'help_screen',
  ),
  'help_screen.commonMistakes': Msg("Частые ошибки", "Common mistakes", 'help_screen'),
  'help_screen.troubleshooting': Msg("Почему не работает и что делать", "Troubleshooting", 'help_screen'),
  'help_screen.languageReference': Msg("Справочник по языку", "Language reference", 'help_screen'),
  'help_screen.syntaxAndCommands': Msg("Все команды кратко", "Syntax and commands", 'help_screen'),
  'help_screen.myNotes': Msg("Мои заметки", "My notes", 'help_screen'),
  'help_screen.includedInTheAiPrompt': Msg(
    "Свои записи, входят в промпт",
    "Included in the AI prompt",
    'help_screen',
  ),
  'help_screen.applicationSettingsForSettingsFrom': Msg(
    "\nНАСТРОЙКИ ПРОГРАММЫ — ключи для «Настройки → От ИИ…» (пользователь вставляет JSON вида {\"ключ\": значение}, видит изменения и подтверждает):\n{arg0}\n",
    "\nAPPLICATION SETTINGS for Settings → From AI. Provide a JSON object for review and confirmation.\n{arg0}\n",
    'help_screen',
  ),
  'help_screen.task': Msg(
    "{arg0}\n{arg1}\n{arg2}\n{arg3}\n{arg4}\n{arg5}\n{arg6}{arg7}\nЗАДАЧА: ",
    "{arg0}\n{arg1}\n{arg2}\n{arg3}\n{arg4}\n{arg5}\n{arg6}{arg7}\nTASK: ",
    'help_screen',
  ),
  'help_screen.userNotesScriptsFunctionsCoordinates': Msg(
    "\nЗАМЕТКИ ПОЛЬЗОВАТЕЛЯ (его скрипты, функции, координаты)\n{arg0}",
    "\nUSER NOTES (scripts, functions, coordinates)\n{arg0}",
    'help_screen',
  ),
  'help_screen.aiPromptMd': Msg("Промпт для ИИ.md", "AI prompt.md", 'help_screen'),
  'help_screen.promptCopied': Msg("Промпт скопирован", "Prompt copied", 'help_screen'),
  'help_screen.pasteItIntoAnAi': Msg(
    "Вставьте его в чат с нейросетью и допишите в конце, что должен делать скрипт{arg0}",
    "Paste it into an AI chat and describe what the script should do{arg0}",
    'help_screen',
  ),
  'help_screen.yourNotesAreIncluded': Msg(
    ". Ваши заметки тоже добавлены",
    ". Your notes are included.",
    'help_screen',
  ),
  'help_screen.exportHelp': Msg("Выгрузить справку", "Export help", 'help_screen'),
  'help_screen.smartclickerHelpZip': Msg(
    "SmartClicker-справка-{arg0}-{arg1}-{arg2}.zip",
    "SmartClicker-help-{arg0}-{arg1}-{arg2}.zip",
    'help_screen',
  ),
  'help_screen.helpExported': Msg("Справка выгружена", "Help exported", 'help_screen'),
  'help_screen.files': Msg("Файлов: {arg0}\n{arg1}", "Files: {arg0}\n{arg1}", 'help_screen'),
  'help_screen.couldNotExportHelp': Msg(
    "Не удалось выгрузить справку",
    "Could not export help",
    'help_screen',
  ),
  'help_screen.showSections': Msg("Показать список разделов", "Show sections", 'help_screen'),
  'help_screen.sections': Msg("Разделы", "Sections", 'help_screen'),
  'help_screen.collapseTheListToMake': Msg(
    "Свернуть список — больше места для текста",
    "Collapse the list to make more room for text",
    'help_screen',
  ),
  'help_screen.helpSection': Msg("Раздел справки", "Help section", 'help_screen'),
  'help_screen.copyAiPrompt': Msg("Скопировать промпт для ИИ", "Copy AI prompt", 'help_screen'),
  'help_screen.help': Msg("Справка", "Help", 'help_screen'),
  'help_screen.exportGuidesAndTheAi': Msg(
    "Выгрузить всю справку в ZIP: каждый раздел — файл .md, и промпт для ИИ",
    "Export guides and the AI prompt as Markdown files in a ZIP",
    'help_screen',
  ),
  'help_screen.exportZip': Msg("В ZIP", "Export ZIP", 'help_screen'),
};
