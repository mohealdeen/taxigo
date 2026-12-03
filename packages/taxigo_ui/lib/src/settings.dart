import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'brand.dart';

enum TaxiRole { passenger, driver }

class TaxiSettings extends Notifier<Locale> {
  @override
  Locale build() => const Locale('en');

  void toggle() => state = Locale(state.languageCode == 'ar' ? 'en' : 'ar');
}

final taxiLocaleProvider = NotifierProvider<TaxiSettings, Locale>(
  TaxiSettings.new,
);

class TaxiAppearance extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle(Brightness current) {
    state = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}

final taxiThemeProvider = NotifierProvider<TaxiAppearance, ThemeMode>(
  TaxiAppearance.new,
);

extension TaxiCopy on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';
  String tr(String english, String arabic) => isArabic ? arabic : english;
}

class TaxiApp extends ConsumerWidget {
  const TaxiApp({super.key, required this.router, required this.role});

  final GoRouter router;
  final TaxiRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: role == TaxiRole.passenger ? 'TaxiGo' : 'TaxiGo Driver',
      debugShowCheckedModeBanner: false,
      locale: ref.watch(taxiLocaleProvider),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: taxiTheme(Brightness.light),
      darkTheme: taxiTheme(Brightness.dark),
      themeMode: ref.watch(taxiThemeProvider),
      routerConfig: router,
    );
  }
}

class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: ref.read(taxiLocaleProvider.notifier).toggle,
      icon: const Icon(Icons.language_rounded, size: 17),
      label: Text(context.tr('العربية', 'English')),
    );
  }
}

class AppearanceButton extends ConsumerWidget {
  const AppearanceButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    return IconButton.filledTonal(
      tooltip: context.tr('Toggle appearance', 'تبديل المظهر'),
      onPressed: () => ref.read(taxiThemeProvider.notifier).toggle(brightness),
      icon: Icon(
        brightness == Brightness.dark
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
        size: 20,
      ),
    );
  }
}
