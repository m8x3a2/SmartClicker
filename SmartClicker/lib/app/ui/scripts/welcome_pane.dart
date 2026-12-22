// Shown instead of the editor when no script is open: how to start and the
// features worth knowing (the ghost first).

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../new_script/new_script_dialog.dart';

class WelcomePane extends StatelessWidget {
  final AppController app;
  const WelcomePane(this.app, {super.key});

  Widget _feature(IconData? icon, String emoji, String title, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 32,
          child: icon == null ? Text(emoji, style: const TextStyle(fontSize: 20)) : Icon(icon, size: 22),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 2),
              Text(text, style: const TextStyle(color: Color(0xFFA0A7B5), fontSize: 13)),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ghost = app.settings.ghostKey.isEmpty ? '👻' : app.settings.ghostKey.toUpperCase();
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('welcome_pane.startWithAScript'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              Text(tr('welcome_pane.chooseATemplateOrRecord'), style: TextStyle(color: Color(0xFFA0A7B5))),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => showNewScript(context, app),
                icon: const Icon(Icons.add),
                label: Text(builtinTr('new_script_dialog.newScript')),
              ),
              const SizedBox(height: 24),
              _feature(
                null,
                '👻',
                tr('welcome_pane.previewWithGhostMode'),
                tr('welcome_pane.pressDuringARunTo', {'arg0': ghost}),
              ),
              _feature(
                Icons.ads_click,
                '',
                tr('welcome_pane.freezeTheScreen'),
                tr('welcome_pane.useToolsToPickA'),
              ),
              _feature(
                Icons.smart_toy_outlined,
                '',
                tr('welcome_pane.askAiToWriteA'),
                tr('welcome_pane.openHelpCopyTheAi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
