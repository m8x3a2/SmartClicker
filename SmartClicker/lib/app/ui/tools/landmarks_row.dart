// "Landmarks" on the Tools page: how many dots there are, show / hide,
// remove all, their colour and size.

import '../../l10n/l10n.dart';

import 'package:flutter/material.dart';

import '../../state/app_controller.dart';
import '../widgets/page_parts.dart';

/// Colours to choose from (0xRRGGBB): pink, green, yellow, cyan, orange.
const landmarkColors = [0xFF2BD6, 0x2FE05A, 0xFFE11A, 0x22D3EE, 0xFF7A1A];

class LandmarksRow extends StatelessWidget {
  final AppController app;
  const LandmarksRow({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        final s = app.settings;
        final key = s.markKey.isEmpty ? tr('landmarks_row.noShortcutAssigned') : s.markKey.toUpperCase();
        final n = app.landmarks.length;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 20, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                tr('landmarks_row.markers', {'arg0': n}),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              OutlinedButton(
                onPressed: n == 0 ? null : () => app.setLandmarksHidden(!app.landmarksHidden),
                child: Text(app.landmarksHidden ? tr('landmarks_row.show') : tr('landmarks_row.hide')),
              ),
              OutlinedButton(
                onPressed: n == 0 ? null : app.clearLandmarks,
                child: Text(tr('landmarks_row.clearAll')),
              ),
              for (final c in landmarkColors)
                Tooltip(
                  message: tr('landmarks_row.markerColor'),
                  child: InkWell(
                    onTap: () => app.setLandmarkStyle(color: c),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: Color(0xFF000000 | c),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: s.markColor == c ? Colors.white : Colors.white24,
                          width: s.markColor == c ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Text(tr('landmarks_row.size'), style: TextStyle(color: mutedText)),
              SizedBox(
                width: 140,
                // The value indicator stays in the slider's semantics
                // subtree even when Tools is offstage (flutter/flutter#190357).
                child: Overlay.wrap(
                  alwaysSizeToContent: true,
                  clipBehavior: Clip.none,
                  child: Slider(
                    min: 6,
                    max: 40,
                    divisions: 17,
                    value: s.markSize.clamp(6, 40).toDouble(),
                    label: '${s.markSize} px',
                    onChanged: (v) => app.setLandmarkStyle(size: v.round()),
                  ),
                ),
              ),
              Text(
                tr('landmarks_row.placesOrRemovesAVisual', {'arg0': key}),
                style: const TextStyle(color: mutedText, fontSize: 12.5),
              ),
            ],
          ),
        );
      },
    );
  }
}
