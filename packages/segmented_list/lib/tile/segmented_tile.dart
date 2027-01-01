import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/tile/abstract_segmented_tile.dart';
import 'package:segmented_list/tile/segmented_tile_info.dart';

enum SettingsTileType {
  simpleTile,
  switchTile,
  navigationTile,
  checkboxTile,
  radioTile,
}

class SegmentedTile<T> extends AbstractSegmentedTile {
  SegmentedTile({
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) {
    onToggle = null;
    onChanged = null;
    initialValue = null;
    value = null;
    tileType = SettingsTileType.simpleTile;
  }

  SegmentedTile.navigation({
    this.leading,
    this.trailing,
    this.value,
    required this.title,
    this.description,
    this.onPressed,
    this.enabled = true,
    super.key,
  }) {
    onToggle = null;
    onChanged = null;
    initialValue = null;
    tileType = SettingsTileType.navigationTile;
  }

  SegmentedTile.switchTile({
    required this.initialValue,
    required this.onToggle,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onChanged = null;
    value = null;
    tileType = SettingsTileType.switchTile;
  }

  SegmentedTile.checkboxTile({
    required this.initialValue,
    required this.onToggle,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onChanged = null;
    value = null;
    tileType = SettingsTileType.checkboxTile;
  }

  SegmentedTile.radioTile({
    required this.radioValue,
    required this.groupValue,
    required this.onChanged,
    this.leading,
    this.trailing,
    required this.title,
    this.description,
    this.enabled = true,
    super.key,
  }) {
    onPressed = null;
    onToggle = null;
    value = null;
    tileType = SettingsTileType.radioTile;
  }

  /// The widget at the beginning of the tile
  final Widget? leading;

  /// The Widget at the end of the tile
  final Widget? trailing;

  /// The widget at the center of the tile
  final Widget title;

  /// The widget at the bottom of the [title]
  final Widget? description;

  /// A function that is called by tap on a tile
  late final Function(BuildContext)? onPressed;

  /// A function that is called by tap on a switch or checkbox
  /// !! Caution: bool value could be null, you may have to add null check
  late final Function(bool?)? onToggle;

  /// A function that is called by tap on a radio button
  late final Function(T?)? onChanged;

  /// The text displayed at the end of the tile
  late final Widget? value;

  /// The bool value used by switch
  late final bool? initialValue;

  /// The bool value used by switch
  late final T radioValue;

  /// The bool value used by switch
  late final T? groupValue;

  /// Whether this tile is clickable
  late final bool enabled;

  late final SettingsTileType tileType;

  static const WidgetStateProperty<Icon> thumbIcon =
      WidgetStateProperty<Icon>.fromMap(
    <WidgetStatesConstraint, Icon>{
      WidgetState.selected: Icon(Icons.check_rounded),
      WidgetState.any: Icon(Icons.close_rounded),
    },
  );

  bool get _interactive =>
      enabled && (onPressed != null || onToggle != null || onChanged != null);

  @override
  Widget build(BuildContext context) {
    final settingsTileInfo = SegmentedTileInfo.of(context);
    final radius = _cardRadius(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _TileSurface(
          outerRadius: radius,
          isTopTile: settingsTileInfo.isTopTile,
          isBottomTile: settingsTileInfo.isBottomTile,
          selected: tileType == SettingsTileType.radioTile &&
              groupValue == radioValue,
          interactive: _interactive,
          builder: buildTileContent,
        ),
        if (settingsTileInfo.needDivider) SizedBox(height: 2),
      ],
    );
  }

  Widget buildLeading(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16.0),
      child: IconTheme.merge(
        data: IconThemeData(
          color: enabled
              ? Theme.of(context).colorScheme.onSurface
              : Theme.of(context).disabledColor,
        ),
        child: leading!,
      ),
    );
  }

  Widget buildTitle(BuildContext context) {
    final theme = Theme.of(context);
    final inheritedTextStyle = DefaultTextStyle.of(context).style;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: 10,
        horizontal: 16,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DefaultTextStyle(
            style: inheritedTextStyle.merge(TextStyle(
              color:
                  enabled ? theme.colorScheme.onSurface : theme.disabledColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            )),
            child: title,
          ),
          if (description != null) ...[
            const SizedBox(height: 2),
            DefaultTextStyle(
              style: inheritedTextStyle.merge(TextStyle(
                color: enabled
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.disabledColor,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              )),
              child: description!,
            ),
          ],
        ],
      ),
    );
  }

  Widget buildTrailing(BuildContext context) {
    final theme = Theme.of(context);
    final inheritedTextStyle = DefaultTextStyle.of(context).style;

    return Row(
      children: [
        if (trailing != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: trailing!,
          ),
        if (tileType == SettingsTileType.switchTile)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Switch(
              thumbIcon: thumbIcon,
              value: initialValue ?? true,
              onChanged: (enabled) ? onToggle : null,
            ),
          ),
        if (tileType == SettingsTileType.checkboxTile)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Checkbox(
              tristate: true,
              value: initialValue,
              onChanged: (enabled) ? onToggle : null,
            ),
          ),
        if (tileType == SettingsTileType.radioTile)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Icon(
              groupValue == radioValue
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: enabled ? theme.colorScheme.primary : theme.disabledColor,
            ),
          ),
        if (value != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: DefaultTextStyle(
              style: inheritedTextStyle.merge(TextStyle(
                color: enabled
                    ? theme.colorScheme.onSurfaceVariant
                    : theme.disabledColor,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              )),
              child: value!,
            ),
          ),
      ],
    );
  }

  Widget buildTileContent(
    BuildContext context,
    BorderRadius borderRadius,
    WidgetStatesController statesController,
  ) {
    final theme = Theme.of(context);
    // You need to wrap Ink widgets with Material to clip it properly.
    return Material(
      color: theme.cardTheme.color ?? theme.colorScheme.surfaceContainerHighest,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        statesController: statesController,
        splashFactory: tileType == SettingsTileType.checkboxTile
            ? NoSplash.splashFactory
            : null,
        overlayColor: tileType == SettingsTileType.checkboxTile
            ? const WidgetStatePropertyAll(Colors.transparent)
            : null,
        onTap: _interactive
            ? () {
                if (onPressed != null) {
                  onPressed!.call(context);
                }
                if (onToggle != null) {
                  onToggle!.call(
                    tileType == SettingsTileType.checkboxTile
                        ? switch (initialValue) {
                            false => true,
                            true => null,
                            null => false,
                          }
                        : null,
                  );
                }
                if (onChanged != null) {
                  onChanged!.call(radioValue);
                }
              }
            : null,
        mouseCursor:
            _interactive ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: description == null ? 56 : 72),
          child: Row(children: [
            if (leading != null) buildLeading(context),
            Expanded(child: buildTitle(context)),
            buildTrailing(context),
          ]),
        ),
      ),
    );
  }

  double _cardRadius(BuildContext context) {
    final shape = Theme.of(context).cardTheme.shape;
    if (shape is RoundedRectangleBorder) {
      return shape.borderRadius.resolve(TextDirection.ltr).topLeft.x;
    }
    return Theme.of(context).useMaterial3 ? 16 : 10;
  }
}

/// Rounds the inner corners of a tile while it is hovered, pressed or selected.
class _TileSurface extends StatefulWidget {
  const _TileSurface({
    required this.outerRadius,
    required this.isTopTile,
    required this.isBottomTile,
    required this.selected,
    required this.interactive,
    required this.builder,
  });

  final double outerRadius;
  final bool isTopTile;
  final bool isBottomTile;
  final bool selected;
  final bool interactive;
  final Widget Function(BuildContext, BorderRadius, WidgetStatesController)
      builder;

  @override
  State<_TileSurface> createState() => _TileSurfaceState();
}

class _TileSurfaceState extends State<_TileSurface> {
  final _states = WidgetStatesController();
  double? _builtRadius;

  @override
  void initState() {
    super.initState();
    _states.addListener(_handleStatesChanged);
  }

  // The ink well also reports states while it is being rebuilt.
  void _handleStatesChanged() {
    if (_innerRadius == _builtRadius) return;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  double get _innerRadius {
    if (widget.selected) return widget.outerRadius;
    if (!widget.interactive) return 4;
    if (_states.value.contains(WidgetState.pressed)) return widget.outerRadius;
    return _states.value.contains(WidgetState.hovered) ? 12 : 4;
  }

  @override
  Widget build(BuildContext context) {
    final inner = _builtRadius = _innerRadius;
    return widget.builder(
      context,
      BorderRadius.vertical(
        top: Radius.circular(widget.isTopTile ? widget.outerRadius : inner),
        bottom:
            Radius.circular(widget.isBottomTile ? widget.outerRadius : inner),
      ),
      _states,
    );
  }
}
