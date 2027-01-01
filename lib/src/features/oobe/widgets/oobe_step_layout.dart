import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/app_icon.dart';
import 'package:segmented_list/segmented_list.dart';

const oobeStepDuration = Durations.long2;
const _curve = Curves.easeInOutCubicEmphasized;

/// Keeps one header on screen while the step content slides past it, and moves
/// that header to the centre for the final step.
class OobeStepLayout extends StatelessWidget {
  const OobeStepLayout({
    super.key,
    required this.step,
    required this.wide,
    required this.content,
  });

  static const _doneStep = 4;

  final int step;
  final bool wide;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final done = step == _doneStep;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : oobeStepDuration;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done ? 1 : 0),
      duration: duration,
      curve: _curve,
      builder: (context, progress, _) => CustomMultiChildLayout(
        delegate: _StepLayoutDelegate(progress: progress, wide: wide),
        children: [
          LayoutId(id: _Slot.content, child: content),
          LayoutId(
            id: _Slot.header,
            child: _StepHeader(
              step: step,
              wide: wide,
              centered: done,
              duration: duration,
            ),
          ),
        ],
      ),
    );
  }
}

enum _Slot { header, content }

class _StepLayoutDelegate extends MultiChildLayoutDelegate {
  _StepLayoutDelegate({required this.progress, required this.wide});

  final double progress;
  final bool wide;

  @override
  void performLayout(Size size) {
    final pane = wide ? size.width * .4 : size.width;
    final header = layoutChild(
      _Slot.header,
      BoxConstraints(
        maxWidth: pane,
        // Large text on a short screen must not push the content away.
        maxHeight: wide
            ? size.height
            : size.height * lerpDouble(.6, 1, progress)!,
      ),
    );
    positionChild(
      _Slot.header,
      Offset(
        lerpDouble(0, (size.width - header.width) / 2, progress)!,
        lerpDouble(
          wide ? (size.height - header.height) / 2 : 0,
          (size.height - header.height) / 2,
          progress,
        )!,
      ),
    );
    final origin = wide ? Offset(pane, 0) : Offset(0, header.height);
    layoutChild(
      _Slot.content,
      BoxConstraints.tight(
        Size(size.width - origin.dx, size.height - origin.dy),
      ),
    );
    positionChild(_Slot.content, origin);
  }

  @override
  bool shouldRelayout(_StepLayoutDelegate oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.wide != wide;
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.step,
    required this.wide,
    required this.centered,
    required this.duration,
  });

  final int step;
  final bool wide;
  final bool centered;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (shape, icon, title, subtitle) = switch (step) {
      0 => (
        MaterialShapes.cookie9Sided,
        null,
        'OronBox',
        l10n.oobeWelcomeSlogan,
      ),
      1 => (
        MaterialShapes.cookie4Sided,
        Icons.description_outlined,
        l10n.termsTitle,
        null,
      ),
      2 => (
        MaterialShapes.clover4Leaf,
        Icons.shield_outlined,
        l10n.privacyTitle,
        null,
      ),
      3 => (
        MaterialShapes.cookie6Sided,
        Icons.person_outline,
        l10n.oobeLoginTitle,
        l10n.oobeLoginLocalNote,
      ),
      _ => (
        MaterialShapes.softBurst,
        Icons.check_rounded,
        l10n.oobeDoneTitle,
        l10n.oobeDoneBody,
      ),
    };
    final screen = MediaQuery.sizeOf(context);
    final small = screen.width < 380 || screen.height < 640;
    final size = switch ((centered, small)) {
      (true, false) => 168.0,
      (true, true) => 120.0,
      (false, false) => wide ? 144.0 : 88.0,
      (false, true) => 56.0,
    };
    final align = centered ? TextAlign.center : TextAlign.start;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: duration,
            curve: _curve,
            width: size,
            height: size,
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: colors.primaryContainer,
              shape: MaterialShapeBorder(shape: shape),
            ),
            child: AnimatedSwitcher(
              duration: duration,
              switchInCurve: const Interval(.5, 1, curve: Curves.easeOut),
              switchOutCurve: const Interval(.5, 1, curve: Curves.easeIn),
              child: icon == null
                  ? AppIcon(
                      key: const ValueKey('brand'),
                      size: size,
                      plateColor: colors.primaryContainer,
                    )
                  : Icon(
                      icon,
                      key: ValueKey(icon),
                      size: size / 2,
                      color: colors.onPrimaryContainer,
                    ),
            ),
          ),
          SizedBox(height: small ? 12 : (wide ? 28 : 20)),
          AnimatedSize(
            duration: duration,
            curve: _curve,
            alignment: centered ? Alignment.topCenter : Alignment.topLeft,
            clipBehavior: Clip.none,
            child: AnimatedSwitcher(
              duration: duration,
              // Only the incoming text sizes the header.
              layoutBuilder: (current, previous) => Stack(
                children: [
                  for (final child in previous)
                    Positioned(top: 0, left: 0, right: 0, child: child),
                  ?current,
                ],
              ),
              child: Column(
                key: ValueKey(step),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: centered
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    textAlign: align,
                    style: small
                        ? theme.textTheme.headlineMediumEmphasized
                        : theme.textTheme.headlineLargeEmphasized,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      textAlign: align,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A step's list: starts under the header on phones, and sits level with the
/// centred header when the two are side by side.
class OobeStepList extends StatelessWidget {
  const OobeStepList({super.key, required this.wide, required this.sections});

  final bool wide;
  final List<AbstractSegmentedSection> sections;

  @override
  Widget build(BuildContext context) {
    final list = SegmentedList(
      shrinkWrap: wide,
      contentPadding: EdgeInsets.only(top: wide ? 0 : 8),
      sections: sections,
    );
    return wide ? Center(child: list) : list;
  }
}

class OobeBottomBar extends StatelessWidget {
  const OobeBottomBar({
    super.key,
    required this.step,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
  });

  final int step;
  final int totalSteps;
  final VoidCallback onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final back = FilledButton.tonal(
      onPressed: onBack,
      child: Text(step == 0 ? l10n.oobeDeclineExit : l10n.oobeBack),
    );
    final next = FilledButton(
      onPressed: onNext,
      child: Text(step == totalSteps - 1 ? l10n.oobeFinish : l10n.oobeNext),
    );
    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (var i = 0; i < totalSteps; i++)
          AnimatedContainer(
            duration: Durations.medium2,
            curve: Easing.standard,
            width: i == step ? 24 : 8,
            height: 8,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: i <= step ? colors.primary : colors.outlineVariant,
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        spacing: 4,
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: back,
            ),
          ),
          dots,
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: next,
            ),
          ),
        ],
      ),
    );
  }
}
