import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'features/passenger/account.dart';
import 'features/passenger/journey.dart';
import 'features/passenger/planner.dart';
import 'features/passenger/rides.dart';
import 'features/passenger/style.dart';

void main() => runApp(const ProviderScope(child: PassengerApp()));

class PassengerApp extends ConsumerStatefulWidget {
  const PassengerApp({super.key, this.journey});
  final Journey? journey;
  @override
  ConsumerState<PassengerApp> createState() => _PassengerAppState();
}

class _PassengerAppState extends ConsumerState<PassengerApp> {
  late final journey = widget.journey ?? Journey();
  late final router = GoRouter(
    redirect: (_, s) {
      if (journey.active && s.uri.path != '/ride') return '/ride';
      if (!journey.active && s.uri.path == '/ride') return '/';
      if (s.uri.path == '/vehicles' && journey.path == null) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomePage()),
      GoRoute(
        path: '/search/:field',
        builder: (_, s) =>
            SearchPage(s.pathParameters['field']!, key: ValueKey(s.uri.path)),
      ),
      GoRoute(
        path: '/pin/:field',
        builder: (_, s) =>
            PinPage(s.pathParameters['field']!, s.extra as String? ?? ''),
      ),
      GoRoute(path: '/vehicles', builder: (_, _) => const VehiclesPage()),
      GoRoute(path: '/ride', builder: (_, _) => const ActivePage()),
      GoRoute(path: '/trips', builder: (_, _) => const HistoryPage()),
      GoRoute(
        path: '/trips/:id',
        builder: (_, s) => DetailsPage(s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/trips/:id/receipt',
        builder: (_, s) => DetailsPage(s.pathParameters['id']!, receipt: true),
      ),
      GoRoute(path: '/account', builder: (_, _) => const AccountPage()),
      GoRoute(
        path: '/settings/:page',
        builder: (_, s) => SettingsPage(s.pathParameters['page']!),
      ),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomePage()),
      for (final mode in ['login', 'signup', 'forgot'])
        GoRoute(
          path: '/$mode',
          builder: (_, _) => AuthPage(mode, key: ValueKey(mode)),
        ),
    ],
  );
  @override
  void initState() {
    super.initState();
    journey.restore();
  }

  @override
  void dispose() {
    router.dispose();
    if (widget.journey == null) journey.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final mode = ref.watch(taxiThemeProvider);
    return RiderScope(
      journey: journey,
      child: MaterialApp.router(
        title: 'TaxiGo',
        debugShowCheckedModeBanner: false,
        locale: ref.watch(taxiLocaleProvider),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: riderTheme(Brightness.light),
        darkTheme: riderTheme(Brightness.dark),
        themeMode: mode == ThemeMode.system ? ThemeMode.light : mode,
        routerConfig: router,
      ),
    );
  }
}
