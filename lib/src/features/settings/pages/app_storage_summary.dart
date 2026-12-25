import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';

import '../application/app_data_inventory.dart';

class AppStorageSummarySection extends StatelessWidget {
  const AppStorageSummarySection({
    required this.summary,
    required this.formatSize,
    super.key,
  });

  final AppStorageSummary summary;
  final String Function(int) formatSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = HSLColor.fromColor(Theme.of(context).colorScheme.primary);
    Color shade(double luminance) {
      var low = 0.0, high = 1.0;
      // HSL lightness alone does not ensure separation for bright Monet hues.
      for (var i = 0; i < 12; i++) {
        final middle = (low + high) / 2;
        if (tone.withLightness(middle).toColor().computeLuminance() <
            luminance) {
          low = middle;
        } else {
          high = middle;
        }
      }
      return tone.withLightness((low + high) / 2).toColor();
    }

    final gap = ProgressIndicatorTheme.of(context).trackGap ?? 0;
    final segments = [
      (l10n.appDataInstalledSize, summary.app, shade(0.06)),
      (l10n.appDataUserData, summary.userData, shade(0.25)),
      (l10n.appDataSystemCache, summary.cache, shade(0.65)),
    ];
    return SegmentedSection(
      tiles: [
        SegmentedTile(
          title: DefaultTextStyle.merge(
            style: Theme.of(context).textTheme.bodyMedium,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Row(
                    spacing: gap,
                    children: [
                      for (final (label, bytes, color) in segments)
                        if (bytes > 0)
                          Expanded(
                            flex: bytes,
                            child: LinearProgressIndicator(
                              key: ValueKey('storage-$label'),
                              value: 1,
                              color: color,
                            ),
                          ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (label, bytes, color) in segments)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      top: 5,
                                      end: 6,
                                    ),
                                    child: SizedBox.square(
                                      dimension: 8,
                                      child: ColoredBox(
                                        key: ValueKey('storage-legend-$label'),
                                        color: color,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Text(label)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(formatSize(bytes)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
