// What the user has filled in the "New script" wizard. Lives longer than the
// dialog: for "Select region" the dialog closes and comes back with it.

import 'package:flutter/widgets.dart';

import '../../templates/script_templates.dart';

/// The wizard asks for a rectangle on the screen for the field [paramId]
/// of the template [templateId]; the dialog closes with this request.
class RegionPickRequest {
  final String templateId, paramId;
  const RegionPickRequest(this.templateId, this.paramId);
}

/// The chosen template, the script name and the fields of the template.
class NewScriptDraft {
  final List<ScriptTemplate> templates;
  int index = 0;
  final name = TextEditingController();
  final Map<String, TextEditingController> fields = {};
  String? nameError;

  NewScriptDraft([List<ScriptTemplate>? templates])
      : templates = templates ?? scriptTemplates {
    select(0);
  }

  ScriptTemplate get template => templates[index];

  Map<String, String> get values =>
      {for (final e in fields.entries) e.key: e.value.text};

  /// Another template: its fields with their initial values.
  void select(int i) {
    index = i;
    for (final c in fields.values) {
      c.dispose();
    }
    fields
      ..clear()
      ..addAll({for (final p in template.params) p.id: TextEditingController(text: p.initial)});
    name.text = template.id == 'empty' ? '' : template.title;
    nameError = null;
  }

  /// The rectangle for [r] arrived as [text] ("x, y, w, h"): it goes into
  /// the field if the same template is still chosen and has that field.
  /// False — nothing changed (another template by now).
  bool applyRegion(RegionPickRequest r, String text) {
    if (template.id != r.templateId) return false;
    final c = fields[r.paramId];
    if (c == null) return false;
    c.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    return true;
  }

  void dispose() {
    name.dispose();
    for (final c in fields.values) {
      c.dispose();
    }
  }
}
