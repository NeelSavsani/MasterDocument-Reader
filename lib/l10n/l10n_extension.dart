import 'package:flutter/widgets.dart';

import 'package:masterdocumentreader/l10n/app_localizations.dart';
import 'package:masterdocumentreader/l10n/app_localizations_en.dart';

/// Convenient localized string accessor with a safe English fallback when
/// rendered inside minimal test harnesses without [Localizations] delegates.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      AppLocalizationsEn();
}
