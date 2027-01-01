import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({super.key, required this.size, this.plateColor});

  final double size;

  /// Replaces the plate behind the artwork, for icons cropped to a shape.
  final Color? plateColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final plateColor = this.plateColor;
    return SvgPicture.asset(
      dark ? 'assets/images/app_icon_dark.svg' : 'assets/images/app_icon.svg',
      width: size,
      height: size,
      colorMapper: plateColor == null
          ? null
          : _PlateColorMapper(
              from: dark ? const Color(0xFF22272A) : const Color(0xFFFFFFFF),
              to: plateColor,
            ),
    );
  }
}

@immutable
class _PlateColorMapper extends ColorMapper {
  const _PlateColorMapper({required this.from, required this.to});

  final Color from;
  final Color to;

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => color == from ? to : color;

  @override
  bool operator ==(Object other) =>
      other is _PlateColorMapper && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}
