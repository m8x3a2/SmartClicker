// Interface messages for reports.
import 'catalog.dart';

const reportsMessages = <String, Msg>{
  'report.smartclickerReport': Msg("ОТЧЁТ SMARTCLICKER", "SMARTCLICKER REPORT", 'report'),
  'report.time': Msg("Время: {arg0}", "Time: {arg0}", 'report'),
  'report.script': Msg("Скрипт: {arg0}", "Script: {arg0}", 'report'),
  'report.result': Msg("Итог: {arg0}", "Result: {arg0}", 'report'),
  'report.error': Msg("Ошибка: {arg0}", "Error: {arg0}", 'report'),
  'report.screenshotAtTheTimeOf': Msg(
    "Снимок экрана в момент ошибки: screen.png (в этом же архиве)",
    "Screenshot at the time of failure: screen.png (in this archive)",
    'report',
  ),
  'report.environment': Msg("СРЕДА", "ENVIRONMENT", 'report'),
  'report.script2392': Msg("СКРИПТ \"{arg0}\"", "SCRIPT \"{arg0}\"", 'report'),
  'report.runLog': Msg("ЛОГ ЗАПУСКА", "RUN LOG", 'report'),
  'report.variablesAtEndOfRun': Msg(
    "ПЕРЕМЕННЫЕ В КОНЦЕ ЗАПУСКА (в момент ошибки)",
    "VARIABLES AT END OF RUN",
    'report',
  ),
  'report.settings': Msg("НАСТРОЙКИ", "SETTINGS", 'report'),
  'report.recentApplicationErrors': Msg(
    "ОШИБКИ САМОЙ ПРОГРАММЫ (последние)",
    "RECENT APPLICATION ERRORS",
    'report',
  ),
  'report.reportTxtMissingFromArchive': Msg(
    "в архиве нет report.txt",
    "report.txt missing from archive",
    'report',
  ),
};
