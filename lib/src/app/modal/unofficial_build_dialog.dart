import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/app_checkbox_tile.dart';
import 'package:oronbox/src/core/constants/app_constants.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/core/services/build_info_service.dart';
import 'package:oronbox/src/core/services/shared_prefs_service.dart';
import 'package:url_launcher/url_launcher.dart';

enum OfficialFeature {
  bandBbsLogin,
  bandBbsPublish,
  gitHubLogin,
  oplusCloud;

  bool get available => switch (this) {
    bandBbsLogin ||
    bandBbsPublish ||
    gitHubLogin => BuildCapabilities.current.oronBoxServer,
    oplusCloud => BuildCapabilities.current.oplusCloud,
  };

  String label(AppLocalizations l10n) => switch (this) {
    bandBbsLogin => l10n.unofficialFeatureBandBbsLogin,
    bandBbsPublish => l10n.unofficialFeatureBandBbsPublish,
    gitHubLogin => l10n.creatorGitHubLogin,
    oplusCloud => l10n.unofficialFeatureOPlus,
  };
}

/// Returns whether [feature] can be used, explaining why when it cannot.
Future<bool> ensureOfficialFeature(
  BuildContext context,
  OfficialFeature feature,
) async {
  if (feature.available) return true;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(l10n.unofficialBuildTitle),
        content: Text(l10n.unofficialFeatureOfficialOnly(feature.label(l10n))),
        actions: [
          TextButton(
            onPressed: () => _openOfficialDownload(dialogContext),
            child: Text(l10n.unofficialBuildGetOfficial),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.understood),
          ),
        ],
      );
    },
  );
  return false;
}

Future<void> _openOfficialDownload(BuildContext context) async {
  final english = Localizations.localeOf(context).languageCode == 'en';
  Navigator.of(context).pop();
  await launchUrl(
    Uri.parse('${AppConstants.websiteUrl}${english ? '/en' : ''}/download'),
    mode: LaunchMode.externalApplication,
  );
}

/// Remembers the reminder choice until the next app version.
abstract final class UnofficialBuildReminder {
  static const _key = 'unofficialBuild.silencedVersion';

  // Development builds differ by commit, which is not an update to the user.
  static String get _version =>
      RegExp(r'^\d+\.\d+\.\d+').stringMatch(BuildInfoService.appVersion) ??
      BuildInfoService.appVersion;

  static bool get shouldShow =>
      !BuildCapabilities.current.isOfficial &&
      SharedPrefsService.instance.getString(_key) != _version;

  static Future<void> silence() =>
      SharedPrefsService.instance.setString(_key, _version);
}

class UnofficialBuildDialog extends StatefulWidget {
  const UnofficialBuildDialog({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<UnofficialBuildDialog> createState() => _UnofficialBuildDialogState();
}

class _UnofficialBuildDialogState extends State<UnofficialBuildDialog> {
  bool _silence = false;

  Future<void> _close({bool download = false}) async {
    if (_silence) await UnofficialBuildReminder.silence();
    if (!mounted) return;
    widget.onComplete();
    if (download) {
      await _openOfficialDownload(context);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final capabilities = BuildCapabilities.current;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.unofficialBuildTitle),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.unofficialBuildMessage),
            const SizedBox(height: 12),
            Text(
              l10n.unofficialBuildUnavailable,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            if (!capabilities.oronBoxServer) ...[
              Text(l10n.unofficialFeatureBandBbs),
              if (kIsWeb) Text(l10n.creatorGitHubLogin),
              Text(l10n.unofficialFeatureFirmware),
            ],
            if (!capabilities.oplusCloud) Text(l10n.unofficialFeatureOPlus),
            const SizedBox(height: 12),
            AppCheckboxRow(
              expanded: true,
              value: _silence,
              onChanged: (value) => setState(() => _silence = value ?? false),
              title: Text(l10n.updateReminderSilence),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => _close(download: true),
            child: Text(l10n.unofficialBuildGetOfficial),
          ),
          FilledButton(
            onPressed: _close,
            child: Text(l10n.unofficialBuildContinue),
          ),
        ],
      ),
    );
  }
}
