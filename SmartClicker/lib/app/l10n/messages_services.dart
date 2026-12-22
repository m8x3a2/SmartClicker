// Interface messages for services.
import 'catalog.dart';

const servicesMessages = <String, Msg>{
  'ocr_install.serverReturned': Msg("сервер ответил {arg0}", "server returned {arg0}", 'ocr_install'),
  'ocr_install.checksumMismatchFor': Msg(
    "файл {arg0} скачался с ошибкой (не сошлась контрольная сумма)",
    "checksum mismatch for {arg0}",
    'ocr_install',
  ),
  'ocr_install.couldNotDownloadCheckYour': Msg(
    "не удалось скачать {arg0} — проверьте интернет и нажмите ещё раз (уже скачанное сохранится). Причина: {arg1}",
    "Could not download {arg0}. Check your connection and retry. Existing downloads will be kept. {arg1}",
    'ocr_install',
  ),
  'ocr_install.packageIsMissing': Msg("в пакете нет {arg0}", "Package is missing {arg0}", 'ocr_install'),
  'script_check.scriptNotFoundInScripts': Msg(
    "Скрипт «{arg0}» не найден в папке scripts",
    "Script “{arg0}” not found in scripts",
    'script_check',
  ),
  'script_check.scriptPassed': Msg(
    "Скрипт «{arg0}»: ошибок не найдено",
    "Script “{arg0}” passed",
    'script_check',
  ),
  'script_check.scriptHasErrorsAndWarnings': Msg(
    "Скрипт «{arg0}»: ошибок {arg1}, предупреждений {arg2}",
    "Script “{arg0}” has {arg1} errors and {arg2} warnings",
    'script_check',
  ),
  'script_check.line': Msg("{arg0}, строка {arg1}: {arg2}", "{arg0}, line {arg1}: {arg2}", 'script_check'),
  'script_check.error': Msg("ошибка", "error", 'script_check'),
  'script_check.warning': Msg("предупреждение", "warning", 'script_check'),
};
