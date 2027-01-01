import 'package:material_ui/material_ui.dart';

abstract final class StyleConstants {
  static const double iconSize = 24;
  static const double cardSpace = 8;
  static const double safeSpace = 12;
  static const double pageMaxWidth = 1000;
  static const double pagePadding = 16;
  static const double sectionSpacing = 24;

  // Material 3 corner scale
  static const double radiusExtraSmall = 4;
  static const double radiusSmall = 8;
  static const double radiusMedium = 12;
  static const double radiusLarge = 16;
  static const double radiusLargeIncreased = 20;
  static const double radiusExtraLarge = 28;

  static const double cardRadius = radiusLarge;
  static const double chipRadius = radiusSmall;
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
