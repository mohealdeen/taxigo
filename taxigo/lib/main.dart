import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

import 'features/booking/passenger_pages.dart';

void main() => runApp(const ProviderScope(child: PassengerApp()));

class PassengerApp extends StatefulWidget {
  const PassengerApp({super.key});

  @override
  State<PassengerApp> createState() => _PassengerAppState();
}

class _PassengerAppState extends State<PassengerApp> {
  late final _router = GoRouter(
    routes: [
      ...accessRoutes(TaxiRole.passenger),
      _passengerRoute('/', const BookingPage()),
      _passengerRoute('/trips', const TripsPage()),
      _passengerRoute('/account', const PassengerAccount()),
    ],
  );

  GoRoute _passengerRoute(String path, Widget child) => GoRoute(
    path: path,
    builder: (_, _) => PassengerShell(path: path, child: child),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TaxiApp(router: _router, role: TaxiRole.passenger);
}
