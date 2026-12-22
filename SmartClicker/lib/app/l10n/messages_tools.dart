// Interface messages for tools.
import 'catalog.dart';

const toolsMessages = <String, Msg>{
  'landmarks_row.noShortcutAssigned': Msg("клавиша не назначена", "no shortcut assigned", 'landmarks_row'),
  'landmarks_row.markers': Msg("Точки-ориентиры: {arg0}", "Markers: {arg0}", 'landmarks_row'),
  'landmarks_row.show': Msg("Показать", "Show", 'landmarks_row'),
  'landmarks_row.hide': Msg("Скрыть", "Hide", 'landmarks_row'),
  'landmarks_row.clearAll': Msg("Убрать все", "Clear all", 'landmarks_row'),
  'landmarks_row.markerColor': Msg("Цвет точек", "Marker color", 'landmarks_row'),
  'landmarks_row.size': Msg("размер", "size", 'landmarks_row'),
  'landmarks_row.placesOrRemovesAVisual': Msg(
    "{arg0} — поставить точку под курсором поверх всех окон (или убрать ту, что под курсором). Только метка для глаз: на клики и скрипты не влияет, держится до выхода из программы.",
    "{arg0} places or removes a visual marker at the cursor. Markers do not affect clicks or scripts and disappear on exit.",
    'landmarks_row',
  ),
  'tools_screen.screen': Msg("Экран: {arg0} × {arg1}", "Screen: {arg0} × {arg1}", 'tools_screen'),
  'tools_screen.battery': Msg("Батарея: {arg0}", "Battery: {arg0}", 'tools_screen'),
  'tools_screen.acPower': Msg("Питание от сети: {arg0}", "AC power: {arg0}", 'tools_screen'),
  'tools_screen.unknown': Msg("неизвестно", "unknown", 'tools_screen'),
  'tools_screen.network': Msg("Сеть: {arg0}", "Network: {arg0}", 'tools_screen'),
  'tools_screen.connected': Msg("есть", "connected", 'tools_screen'),
  'tools_screen.platform': Msg("Платформа: {arg0}", "Platform: {arg0}", 'tools_screen'),
  'tools_screen.cursor': Msg("Курсор: —", "Cursor: —", 'tools_screen'),
  'tools_screen.cursorPxColor': Msg(
    "Курсор: {arg0}, {arg1} px    {arg2}%, {arg3}%    цвет {arg4}",
    "Cursor: {arg0}, {arg1} px    {arg2}%, {arg3}%    color {arg4}",
    'tools_screen',
  ),
  'tools_screen.pointAtALocationIn': Msg(
    "Наведите курсор на нужное место в любой программе и нажмите {arg0} — в открытый скрипт вставится click(...) с координатами и цветом.",
    "Point at a location in any program and press {arg0} to insert click(...) with coordinates and color in the open script.",
    'tools_screen',
  ),
  'tools_screen.clickToCopyRrggbbAnd': Msg(
    "Взять цвет кликом — в буфер обмена: #RRGGBB, точка в пикселях и в процентах",
    "Click to copy #RRGGBB and the point in pixels and percent",
    'tools_screen',
  ),
  'tools_screen.freezeScreen': Msg("Стоп-кадр", "Freeze screen", 'tools_screen'),
  'tools_screen.pickFromAStillImage': Msg(
    "Выбор по замороженному снимку экрана: клик никуда не попадёт,\nкнопки под мышью не подсвечиваются, рядом с курсором — лупа.\nОкно программы на это время становится мини-панелью",
    "Pick from a still image with a magnifier. Clicks do not reach the target window and hover effects stay unchanged.",
    'tools_screen',
  ),
  'tools_screen.screen1434': Msg("от экрана", "Screen", 'tools_screen'),
  'tools_screen.copyScreenCoordinatesOnly': Msg(
    "В буфер — только координаты экрана",
    "Copy screen coordinates only",
    'tools_screen',
  ),
  'tools_screen.window': Msg("от окна", "Window", 'tools_screen'),
  'tools_screen.copyWithWindowWindowClick': Msg(
    "В буфер — готовая строка with_window(\"окно\") { click(…) }:\nкоординаты от окна под курсором, попадут, даже если окно сдвинуть",
    "Copy with_window(\"window\") { click(…) } using window-relative coordinates.",
    'tools_screen',
  ),
  'tools_screen.clickAPointToCopy': Msg(
    "Нажмите кнопку и кликните в нужное место программы — в буфер обмена попадёт строка with_window(\"окно\") { click(…) }: координаты от окна, клик только в него. Над рабочим столом — координаты экрана. {arg0}",
    "Click a point to copy a with_window block that targets the window even if it moves. The desktop uses screen coordinates. {arg0}",
    'tools_screen',
  ),
  'tools_screen.clickAPointToCopy1439': Msg(
    "Нажмите кнопку и кликните в нужное место любой программы — координаты скопируются в буфер обмена ({arg0}; формат меняется в настройках). {arg1}",
    "Click a point to copy coordinates ({arg0}, configurable in Settings). {arg1}",
    'tools_screen',
  ),
  'tools_screen.percentages': Msg("в процентах", "percentages", 'tools_screen'),
  'tools_screen.pixels': Msg("в пикселях", "pixels", 'tools_screen'),
  'tools_screen.dragToSelectARegion': Msg(
    "Выделить область: обведите её мышью (или отметьте два угла клавишей Ctrl). Откроется раздел «Картинки»: что вырезано, какой текст там читается и готовые команды. Там же сохранённые картинки-образцы и выбор способа распознавания.",
    "Drag to select a region or mark its corners with Ctrl. Pictures shows the capture, recognized text and commands to copy.",
    'tools_screen',
  ),
  'tools_screen.windowsMayBlockInputTo': Msg(
    "Если нужное окно запущено от имени администратора, запустите SmartClicker тоже от администратора — иначе Windows не пропустит клики в это окно.",
    "Windows may block input to an elevated window unless SmartClicker also runs as administrator.",
    'tools_screen',
  ),
  'tools_screen.openWindowsClickToCopy': Msg(
    "Открытые окна ({arg0}) — нажмите, чтобы скопировать имя процесса",
    "Open windows ({arg0}) — click to copy the process name",
    'tools_screen',
  ),
  'tools_screen.theScreenFreezesWhilePicking': Msg(
    "Экран на время выбора замораживается: клик никуда не попадёт. Отмена — Esc или правая кнопка.",
    "The screen freezes while picking. Cancel with Esc or right-click.",
    'tools_screen',
  ),
  'tools_screen.theTargetProgramWillAlso': Msg(
    "Клик при этом дойдёт и до самой программы.",
    "The target program will also receive your click.",
    'tools_screen',
  ),
};
