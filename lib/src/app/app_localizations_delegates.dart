import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';

/// Delegates for the application root.
///
/// Combines the generated Flutter application delegates with both Material UI's
/// custom delegates and Flutter's native Material/Cupertino/Widgets delegates
/// required by external packages like flutter_markdown_plus.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  ...AppLocalizations.localizationsDelegates,
  ...GlobalMaterialLocalizations.delegates,
  // Required by flutter_markdown_plus 1.1.0 AdaptiveTextSelectionToolbar.
  // ignore: deprecated_member_use
  ...flutter_localizations.GlobalMaterialLocalizations.delegates,
];
