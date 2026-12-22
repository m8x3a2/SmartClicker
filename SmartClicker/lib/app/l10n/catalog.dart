// All short interface texts: key -> Russian, English and where the string is
// used (for translators). One file per area of the program; long texts (the
// help, the prompt for a neural network) get their own files per language.

import 'messages_services.dart';
import 'messages_state.dart';
import 'messages_templates.dart';
import 'messages_autorun.dart';
import 'messages_blocks.dart';
import 'messages_render.dart';
import 'messages_clipboard.dart';
import 'messages_editor.dart';
import 'messages_help.dart';
import 'messages_history.dart';
import 'messages_home.dart';
import 'messages_new_script.dart';
import 'messages_notes.dart';
import 'messages_scripts.dart';
import 'messages_settings.dart';
import 'messages_tools.dart';
import 'messages_vision.dart';
import 'messages_widgets.dart';
import 'messages_automation.dart';
import 'messages_builtins.dart';
import 'messages_engine.dart';
import 'messages_lang.dart';
import 'messages_reports.dart';
import 'messages_storage.dart';
import 'messages_system.dart';
import 'messages_lib.dart';
import 'messages_platform.dart';
import 'messages_onnx.dart';
import 'messages_windows.dart';
import 'catalog_common.dart';
import 'catalog_home.dart';
import 'catalog_language.dart';
import 'catalog_mini_panel.dart';
import 'catalog_new_script.dart';
import 'catalog_pick.dart';
import 'catalog_templates.dart';
import 'catalog_vision.dart';

/// One interface text: Russian, English, and where it is shown.
class Msg {
  final String ru, en, where;
  const Msg(this.ru, this.en, this.where);
}

/// Every key of every area, in the order of the areas.
final Map<String, Msg> catalog = Map.unmodifiable({
  ...servicesMessages,
  ...stateMessages,
  ...templatesMessages,
  ...autorunMessages,
  ...blocksMessages,
  ...renderMessages,
  ...clipboardMessages,
  ...editorMessages,
  ...helpMessages,
  ...historyMessages,
  ...homeMessages,
  ...newScriptMessages,
  ...notesMessages,
  ...scriptsMessages,
  ...settingsMessages,
  ...toolsMessages,
  ...visionMessages,
  ...widgetsMessages,
  ...automationMessages,
  ...builtinsMessages,
  ...engineMessages,
  ...langMessages,
  ...reportsMessages,
  ...storageMessages,
  ...systemMessages,
  ...applicationMessages,
  ...platformMessages,
  ...onnxMessages,
  ...windowsMessages,
  ...commonStrings,
  ...homeStrings,
  ...miniPanelStrings,
  ...pickStrings,
  ...newScriptStrings,
  ...templateStrings,
  ...visionStrings,
  ...languageStrings,
});

/// The areas, to check that no key is defined twice.
const catalogAreas = <Map<String, Msg>>[
  servicesMessages,
  stateMessages,
  templatesMessages,
  autorunMessages,
  blocksMessages,
  renderMessages,
  clipboardMessages,
  editorMessages,
  helpMessages,
  historyMessages,
  homeMessages,
  newScriptMessages,
  notesMessages,
  scriptsMessages,
  settingsMessages,
  toolsMessages,
  visionMessages,
  widgetsMessages,
  automationMessages,
  builtinsMessages,
  engineMessages,
  langMessages,
  reportsMessages,
  storageMessages,
  systemMessages,
  applicationMessages,
  platformMessages,
  onnxMessages,
  windowsMessages,
  commonStrings,
  homeStrings,
  miniPanelStrings,
  pickStrings,
  newScriptStrings,
  templateStrings,
  visionStrings,
  languageStrings,
];
