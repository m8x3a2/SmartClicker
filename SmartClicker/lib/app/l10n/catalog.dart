// All short interface texts: key -> Russian, English and where the string is
// used (for translators). One file per area of the program; long texts (the
// help, the prompt for a neural network) get their own files per language.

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
  commonStrings,
  homeStrings,
  miniPanelStrings,
  pickStrings,
  newScriptStrings,
  templateStrings,
  visionStrings,
  languageStrings,
];
