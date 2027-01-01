import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

class PageSectionSwitch extends StatelessWidget {
  const PageSectionSwitch({
    super.key,
    required this.labels,
    required this.icons,
    required this.index,
    required this.onChanged,
  });

  final (String, String) labels;
  final (IconData, IconData) icons;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = const Radius.circular(StyleConstants.radiusExtraLarge);
    Widget segment(int value, String label, IconData icon) {
      final selected = value == index;
      return Expanded(
        child: Semantics(
          selected: selected,
          inMutuallyExclusiveGroup: true,
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(
                horizontal: StyleConstants.safeSpace,
              ),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: value == 0 ? radius : Radius.zero,
                  end: value == 1 ? radius : Radius.zero,
                ),
              ),
              backgroundColor: selected
                  ? colors.primary
                  : colors.surfaceContainerHigh,
              foregroundColor: selected
                  ? colors.onPrimary
                  : colors.onSurfaceVariant,
            ),
            onPressed: () {
              if (!selected) onChanged(value);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                Icon(icon, size: 18),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: StyleConstants.cardSpace),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Row(
            children: [
              segment(0, labels.$1, icons.$1),
              segment(1, labels.$2, icons.$2),
            ],
          ),
        ),
      ),
    );
  }
}

class PageSourceButton extends StatelessWidget {
  const PageSourceButton({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.collapseLabel = true,
  });
  final MenuController controller;
  final String label;
  final Widget icon;
  final bool collapseLabel;
  @override
  Widget build(BuildContext context) {
    void toggle() => controller.isOpen ? controller.close() : controller.open();
    if (collapseLabel &&
        (MediaQuery.sizeOf(context).width < 360 ||
            MediaQuery.textScalerOf(context).scale(14) > 18)) {
      return IconButton(tooltip: label, icon: icon, onPressed: toggle);
    }
    final colors = Theme.of(context).colorScheme;
    return FilledButton.tonal(
      style: FilledButton.styleFrom(
        backgroundColor: colors.surfaceBright,
        foregroundColor: colors.onSurface,
        padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
      ),
      onPressed: toggle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          IconTheme.merge(data: const IconThemeData(size: 18), child: icon),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          AnimatedRotation(
            turns: controller.isOpen ? 0.5 : 0,
            duration: Durations.short4,
            curve: Easing.standard,
            child: const Icon(Icons.expand_more, size: 18),
          ),
        ],
      ),
    );
  }
}
