import '../../app/l10n/l10n.dart';

/// How things stand for one kind of access.
enum AccessLevel { ok, info, warn, off }

/// One line of the "Access" screen: what the program can do here and what
/// limits it, with an optional fix.
class AccessItem {
  final String title, text;
  final AccessLevel level;

  /// What the button does: 'admin' (restart as administrator), 'ocr' (the
  /// "Pictures" page), 'power' (allow shutdown), 'data' (open the folder).
  final String? action;
  final String? actionLabel;
  const AccessItem(this.title, this.text, this.level, {this.action, this.actionLabel});
}

/// What is known about the computer (gathered by the controller).
class AccessFacts {
  final bool windows;
  final bool elevated;

  /// Open programs that run as administrator (process names).
  final List<String> adminApps;
  final bool paddle;
  final List<String> winOcrLanguages;
  final bool allowPower;
  final String dataDir;

  /// Starts together with Windows (this copy).
  final bool startsWithWindows;
  const AccessFacts({
    this.startsWithWindows = false,
    this.windows = true,
    required this.elevated,
    this.adminApps = const [],
    required this.paddle,
    this.winOcrLanguages = const [],
    required this.allowPower,
    required this.dataDir,
  });
}

List<AccessItem> accessItems(AccessFacts f) {
  if (!f.windows) {
    return [
      AccessItem(tr('access.unsupportedPlatform'), tr('access.inputAndScreenCaptureAre'), AccessLevel.off),
    ];
  }
  final items = <AccessItem>[];

  if (f.elevated) {
    items.add(
      AccessItem(
        tr('access.administratorPrivileges'),
        tr('access.runningAsAdministratorInputCan'),
        AccessLevel.ok,
      ),
    );
  } else if (f.adminApps.isEmpty) {
    items.add(
      AccessItem(
        tr('access.standardPrivileges'),
        tr('access.noElevatedApplicationsDetected'),
        AccessLevel.ok,
        action: 'admin',
        actionLabel: tr('access.restartAsAdministrator'),
      ),
    );
  } else {
    final names = f.adminApps.take(6).join(', ');
    items.add(
      AccessItem(
        tr('access.elevatedApplicationsMayRejectInput'),
        tr('access.windowsBlocksInputFromRegular', {
          'arg0': names,
          'arg1': f.adminApps.length > 6 ? tr('access.andMore', {'arg0': f.adminApps.length - 6}) : '',
        }),
        AccessLevel.warn,
        action: 'admin',
        actionLabel: tr('access.restartAsAdministrator'),
      ),
    );
  }

  items.add(
    AccessItem(
      tr('access.mouseAndKeyboard'),
      tr('access.mostApplicationsAcceptSimulatedInput'),
      AccessLevel.ok,
    ),
  );

  items.add(
    AccessItem(
      tr('access.screenCaptureColorsAndImage'),
      tr('access.noExtraPermissionsRequiredProtected'),
      AccessLevel.ok,
    ),
  );

  final langs = f.winOcrLanguages;
  final ru = langs.any((l) => l.toLowerCase().startsWith('ru'));
  items.add(
    AccessItem(
      tr('reports.textRecognition'),
      [
        f.paddle
            ? tr('access.accuratePaddleocrInstalledForRussian')
            : tr('access.paddleocrUnavailableScriptsWillUse'),
        langs.isEmpty
            ? tr('access.fastWindowsUnavailable')
            : tr('access.fastWindows', {
                'arg0': langs.join(', '),
                'arg1': ru ? '' : tr('access.russianIsMissingAddIt'),
              }),
      ].join(' '),
      f.paddle ? AccessLevel.ok : AccessLevel.warn,
      action: f.paddle ? null : 'ocr',
      actionLabel: f.paddle ? null : tr('access.openPictures'),
    ),
  );

  items.add(
    AccessItem(
      tr('hotkeys.globalShortcuts'),
      tr('access.availableAcrossApplicationsEvenWhen'),
      AccessLevel.ok,
    ),
  );

  items.add(
    AccessItem(
      tr('access.powerControls'),
      f.allowPower ? tr('access.scriptsCanShutDownRestart') : tr('access.powerCommandsSuchAsSystem'),
      f.allowPower ? AccessLevel.warn : AccessLevel.info,
      action: 'power',
      actionLabel: f.allowPower ? tr('access.deny') : tr('access.allow'),
    ),
  );

  items.add(
    AccessItem(
      tr('startup.startWithWindows'),
      f.startsWithWindows
          ? tr('access.enabledSchedulesAndAutomaticRuns')
          : tr('access.disabledSchedulesAndTriggersRequire'),
      AccessLevel.info,
      action: 'startup',
      actionLabel: f.startsWithWindows ? tr('access.disable') : tr('safety_banner.enable'),
    ),
  );

  items.add(AccessItem(tr('access.internet'), tr('access.noConnectionRequiredForNormal'), AccessLevel.ok));

  items.add(
    AccessItem(
      tr('access.cpuTemperature'),
      tr('access.unavailableWithoutAdditionalDriversOr'),
      AccessLevel.off,
    ),
  );

  items.add(
    AccessItem(
      tr('access.yourData'),
      tr('access.scriptsImagesLogsReportsAnd', {'arg0': f.dataDir}),
      AccessLevel.info,
      action: 'data',
      actionLabel: tr('access.openFolder'),
    ),
  );
  return items;
}
