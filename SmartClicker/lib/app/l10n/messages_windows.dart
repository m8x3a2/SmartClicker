// Interface messages for windows.
import 'catalog.dart';

const windowsMessages = <String, Msg>{
  'windows_backend.captureFailed': Msg(
    'Не удалось получить снимок экрана Windows',
    'Could not capture the Windows screen',
    'windows_backend',
  ),
  'ocr.internalOcrErrorQi': Msg(
    "OCR: внутренняя ошибка (QI {arg0})",
    "Internal OCR error (QI {arg0})",
    'ocr',
  ),
  'ocr.ocrIsUnavailableOnThis': Msg(
    "распознавание текста недоступно в этой версии Windows ({arg0})",
    "OCR is unavailable on this version of Windows ({arg0})",
    'ocr',
  ),
  'ocr.installAnOcrLanguageIn': Msg(
    "в Windows не установлен ни один язык распознавания текста (Параметры → Время и язык → Язык → добавить язык с «Оптическим распознаванием»)",
    "Install an OCR language in Windows language settings.",
    'ocr',
  ),
  'ocr.ocrLanguageIsMissingInstall': Msg(
    "язык распознавания \"{arg0}\" не установлен в Windows (Параметры → Время и язык → Язык; примеры: \"ru\", \"en-US\")",
    "OCR language \"{arg0}\" is missing. Install it in Windows language settings.",
    'ocr',
  ),
  'ocr.insufficientMemoryForOcr': Msg("OCR: нет памяти", "Insufficient memory for OCR", 'ocr'),
  'ocr.cannotPrepareXImageFor': Msg(
    "OCR: не удалось подготовить картинку {arg0}x{arg1}",
    "Cannot prepare {arg0}x{arg1} image for OCR",
    'ocr',
  ),
  'ocr.unsupportedImageDimensionsX': Msg(
    "OCR: картинка {arg0}x{arg1} не подходит (слишком большая?)",
    "Unsupported image dimensions {arg0}x{arg1}",
    'ocr',
  ),
  'ocr.recognitionFailed': Msg("OCR: распознавание не удалось", "Recognition failed", 'ocr'),
  'ocr.noOcrResult': Msg("OCR: нет результата", "No OCR result", 'ocr'),
  'system_windows.clipboardBusy': Msg("буфер обмена занят", "Clipboard busy", 'system_windows'),
  'windows_backend.sentOfKeyEventsWindows': Msg(
    "Не удалось отправить клавиши: {arg0} из {arg1}, код Windows {arg2}",
    "Sent {arg0} of {arg1} key events. Windows error {arg2}.",
    'windows_backend',
  ),
  'windows_backend.unknownMouseButtonLeftRight': Msg(
    "неизвестная кнопка мыши \"{arg0}\" (left, right, middle)",
    "unknown mouse button \"{arg0}\" (left, right, middle)",
    'windows_backend',
  ),
  'windows_backend.unknownKey': Msg(
    "неизвестная клавиша \"{arg0}\"",
    "unknown key \"{arg0}\"",
    'windows_backend',
  ),
};
