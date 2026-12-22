// Interface messages for editor.
import 'catalog.dart';

const editorMessages = <String, Msg>{
  'code_editor.findCtrlF': Msg("Поиск (Ctrl+F)", "Find (Ctrl+F)", 'code_editor'),
  'code_editor.clickALineNumberTo': Msg(
    "Щелчок по номеру строки — точка останова: скрипт остановится перед этой строкой",
    "Click a line number to pause execution at that line.",
    'code_editor',
  ),
  'editor_hints.captureItInToolsSelect': Msg(
    "Вырежьте её: Инструменты → Выделить область",
    "Capture it in Tools → Select region",
    'editor_hints',
  ),
  'editor_search.replaced': Msg("заменено: {arg0}", "Replaced: {arg0}", 'editor_search'),
  'editor_search.noMatches': Msg("не найдено", "No matches", 'editor_search'),
  'editor_search.of': Msg("{arg0} из {arg1}", "{arg0} of {arg1}", 'editor_search'),
  'editor_search.find': Msg("Найти", "Find", 'editor_search'),
  'editor_search.previousShiftEnter': Msg(
    "Предыдущее (Shift+Enter)",
    "Previous (Shift+Enter)",
    'editor_search',
  ),
  'editor_search.nextEnter': Msg("Следующее (Enter)", "Next (Enter)", 'editor_search'),
  'editor_search.replaceCtrlH': Msg("Замена (Ctrl+H)", "Replace (Ctrl+H)", 'editor_search'),
  'editor_search.closeEsc': Msg("Закрыть (Esc)", "Close (Esc)", 'editor_search'),
  'editor_search.replaceWith': Msg("Заменить на", "Replace with", 'editor_search'),
  'editor_search.replace': Msg("Заменить", "Replace", 'editor_search'),
  'editor_search.replaceAll': Msg("Заменить все", "Replace all", 'editor_search'),
};
