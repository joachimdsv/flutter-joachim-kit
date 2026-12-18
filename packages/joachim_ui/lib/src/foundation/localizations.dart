import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Default labels of the Joachim components (screen readers, tooltips), in
/// French and English. French is the default language.
///
/// Nothing to set up: without a registered delegate, the language follows
/// the app locale (`Localizations.maybeLocaleOf`). An English app (the
/// default locale of `MaterialApp`) gets English labels; any other language
/// falls back to French.
///
/// To register it explicitly (so the locale is resolved with the other
/// delegates):
///
/// ```dart
/// MaterialApp(
///   locale: const Locale('fr'),
///   supportedLocales: JoachimLocalizations.supportedLocales,
///   localizationsDelegates: const [
///     ...GlobalMaterialLocalizations.delegates,
///     JoachimLocalizations.delegate,
///   ],
/// );
/// ```
///
/// Each label can still be overridden per component (`backLabel`,
/// `closeLabel`, `semanticLabel`…).
@immutable
class JoachimLocalizations {
  const JoachimLocalizations({
    required this.languageCode,
    required this.back,
    required this.close,
    required this.progress,
    required this.show,
    required this.hide,
    required this.search,
    required this.clear,
    required this.optional,
    required this.moreActions,
  });

  /// Language of these labels (`fr`, `en`).
  final String languageCode;

  /// Back button of `JoTopBar`.
  final String back;

  /// Close button of `JoToast`.
  final String close;

  /// `JoTailProgress` and `JoLinearProgress`.
  final String progress;

  /// Show / hide button of an obscured `JoTextField`.
  final String show;
  final String hide;

  /// `JoPromptInput`: field label and clear button.
  final String search;
  final String clear;

  /// Appended to the label of an optional `JoTextField`.
  final String optional;

  /// `JoMenuButton`.
  final String moreActions;

  /// French labels (default).
  static const JoachimLocalizations fr = JoachimLocalizations(
    languageCode: 'fr',
    back: 'Retour',
    close: 'Fermer',
    progress: 'Progression',
    show: 'Afficher',
    hide: 'Masquer',
    search: 'Rechercher',
    clear: 'Effacer',
    optional: '(facultatif)',
    moreActions: 'Plus d’actions',
  );

  /// English labels.
  static const JoachimLocalizations en = JoachimLocalizations(
    languageCode: 'en',
    back: 'Back',
    close: 'Close',
    progress: 'Progress',
    show: 'Show',
    hide: 'Hide',
    search: 'Search',
    clear: 'Clear',
    optional: '(optional)',
    moreActions: 'More actions',
  );

  /// Translated languages.
  static const List<Locale> supportedLocales = [Locale('fr'), Locale('en')];

  /// Delegate for the app's `localizationsDelegates` (optional).
  static const LocalizationsDelegate<JoachimLocalizations> delegate = _JoachimLocalizationsDelegate();

  /// Labels for [locale]: English for `en`, French otherwise (and for `null`).
  static JoachimLocalizations forLocale(Locale? locale) => switch (locale?.languageCode) {
        'en' => en,
        _ => fr,
      };

  /// Labels for [context]: from the [delegate] if registered, else from the
  /// app locale, else French. Never `null`.
  static JoachimLocalizations of(BuildContext context) =>
      Localizations.of<JoachimLocalizations>(context, JoachimLocalizations) ??
      forLocale(Localizations.maybeLocaleOf(context));
}

class _JoachimLocalizationsDelegate extends LocalizationsDelegate<JoachimLocalizations> {
  const _JoachimLocalizationsDelegate();

  // Every locale: the untranslated ones get French (the default), and the
  // app does not warn that this delegate does not support its locale.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<JoachimLocalizations> load(Locale locale) =>
      SynchronousFuture<JoachimLocalizations>(JoachimLocalizations.forLocale(locale));

  @override
  bool shouldReload(_JoachimLocalizationsDelegate old) => false;
}
