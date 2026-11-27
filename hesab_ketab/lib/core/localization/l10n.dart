import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Extension on [BuildContext] for clean, type-safe access to [AppLocalizations].
///
/// Usage in any widget build method:
/// ```dart
/// final l10n = context.l10n;
/// Text(l10n.dashboard);
/// ```
extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

