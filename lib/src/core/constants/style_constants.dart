import 'package:material_ui/material_ui.dart';

abstract final class StyleConstants {
  static const double iconSize = 24;
  static const double cardSpace = 12;
  static const double safeSpace = 16;
  static const double pageMaxWidth = 1040;
  static const double pagePadding = 20;
  static const double sectionSpacing = 28;

  // Material 3 corner scale
  static const double radiusExtraSmall = 4;
  static const double radiusSmall = 8;
  static const double radiusMedium = 14;
  static const double radiusLarge = 18;
  static const double radiusLargeIncreased = 22;
  static const double radiusExtraLarge = 28;

  static const double cardRadius = radiusLargeIncreased;
  static const double chipRadius = radiusMedium;
  static const Radius imgRadius = Radius.circular(radiusMedium);
  static const BorderRadius imageCorners = BorderRadius.all(imgRadius);
  static const double aspectRatio = 16 / 10;
}

BoxConstraints searchBarConstraints(BuildContext context) {
  final height = MediaQuery.sizeOf(context).width < 600 ? 48.0 : 56.0;
  return BoxConstraints(minHeight: height);
}

double cardRadiusFor(BuildContext context) {
  final shape = Theme.of(context).cardTheme.shape;
  if (shape is RoundedRectangleBorder) {
    return shape.borderRadius.resolve(TextDirection.ltr).topLeft.x;
  }
  return StyleConstants.cardRadius;
}
