// Interface messages for widgets.
import 'catalog.dart';

const widgetsMessages = <String, Msg>{
  'hotkey_dialog.whichKeyShouldBePressed': Msg(
    "Какую клавишу нажимать?",
    "Which key should be pressed?",
    'hotkey_dialog',
  ),
  'hotkey_dialog.assignShortcut': Msg("Назначить клавишу", "Assign shortcut", 'hotkey_dialog'),
  'hotkey_dialog.pressAKeyOrShortcut': Msg(
    "Нажмите клавишу или сочетание: например F12, Ctrl+Alt+S, Shift+F5.",
    "Press a key or shortcut, e.g. Ctrl+Alt+S",
    'hotkey_dialog',
  ),
  'hotkey_dialog.waitingForInput': Msg("Жду нажатия…", "Waiting for input…", 'hotkey_dialog'),
  'hotkey_dialog.theBlockWillUseThe': Msg(
    "Клавиша попадёт в блок как текст, например \"ctrl+c\".",
    "The block will use the key name as text.",
    'hotkey_dialog',
  ),
  'hotkey_dialog.chooseAnEmergencyStopKey': Msg(
    "Совет: для аварийной остановки выбирайте одну клавишу, которую легко нажать вслепую.",
    "Choose an emergency stop key you can reach quickly.",
    'hotkey_dialog',
  ),
  'name_dialog.name': Msg("Имя", "Name", 'name_dialog'),
};
