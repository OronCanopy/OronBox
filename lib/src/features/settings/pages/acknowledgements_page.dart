import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

class AcknowledgementItem {
  const AcknowledgementItem({
    required this.name,
    required this.description,
    this.url,
  });

  final String name;
  final String description;
  final String? url;
}

class AcknowledgementsPage extends StatelessWidget {
  const AcknowledgementsPage({super.key});

  List<AcknowledgementItem> _items(AppLocalizations l10n) {
    return [
      AcknowledgementItem(
        name: 'Kazumi',
        description: l10n.acknowledgementsKazumi,
        url: 'https://github.com/Predidit/Kazumi',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-Public',
        description: l10n.acknowledgementsAstroBoxPublic,
        url: 'https://github.com/AstralSightStudios/AstroBox-Public',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-Core',
        description: l10n.acknowledgementsAstroBoxNgCore,
        url: 'https://github.com/AstralSightStudios/AstroBox-NG-Module-Core',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-Pb',
        description: l10n.acknowledgementsAstroBoxNgPb,
        url: 'https://github.com/AstralSightStudios/AstroBox-NG-Module-Pb',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-Bluetooth',
        description: l10n.acknowledgementsAstroBoxNgBluetooth,
        url: 'https://github.com/AstralSightStudios/AstroBox-NG-Module-Bluetooth',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-Account',
        description: l10n.acknowledgementsAstroBoxNgAccount,
        url: 'https://github.com/AstralSightStudios/AstroBox-NG-Module-Account',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-Provider',
        description: l10n.acknowledgementsAstroBoxNgProvider,
        url:
            'https://github.com/AstralSightStudios/AstroBox-NG-Module-Provider',
      ),
      AcknowledgementItem(
        name: 'AstralSightStudios/AstroBox-NG-Module-AppWasm',
        description: l10n.acknowledgementsAstroBoxNgAppWasm,
        url: 'https://github.com/AstralSightStudios/AstroBox-NG-Module-AppWasm',
      ),
      AcknowledgementItem(
        name: 'Gadgetbridge',
        description: l10n.acknowledgementsGadgetbridge,
        url: 'https://codeberg.org/Freeyourgadget/Gadgetbridge',
      ),
      AcknowledgementItem(
        name: 'Breezy Weather',
        description: l10n.acknowledgementsBreezyWeather,
        url: 'https://github.com/breezy-weather/breezy-weather',
      ),
      AcknowledgementItem(
        name: 'Open-Meteo',
        description: l10n.acknowledgementsOpenMeteo,
        url: 'https://open-meteo.com/',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = _items(l10n);

    return Scaffold(
      appBar: SysAppBar(secondary: true, title: Text(l10n.acknowledgements)),
      body: SegmentedList(
        maxWidth: StyleConstants.pageMaxWidth,
        contentPadding: EdgeInsets.only(
          top: 8,
          bottom: bottomContentPadding(context),
        ),
        sections: [
          SegmentedSection(
            tiles: [
              for (final item in items)
                SegmentedTile(
                  title: Text(item.name),
                  description: Text(item.description),
                  trailing: item.url == null
                      ? null
                      : const Icon(Icons.open_in_new, size: 18),
                  onPressed: item.url == null
                      ? null
                      : (context) => _launchUrl(context, item.url!),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
