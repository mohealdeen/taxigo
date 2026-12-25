import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

import 'features/operations/driver_pages.dart';

void main() => runApp(const ProviderScope(child: DriverApp()));

class DriverApp extends StatefulWidget {
  const DriverApp({super.key});

  @override
  State<DriverApp> createState() => _DriverAppState();
}

class _DriverAppState extends State<DriverApp> {
  late final _router = GoRouter(
    routes: [
      ...accessRoutes(TaxiRole.driver),
      _driverRoute('/', const DriverDashboard()),
      _driverRoute('/activity', const DriverActivity()),
      _driverRoute('/account', const DriverAccount()),
    ],
  );

  GoRoute _driverRoute(String path, Widget child) => GoRoute(
    path: path,
    builder: (_, _) => DriverShell(path: path, child: child),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TaxiApp(router: _router, role: TaxiRole.driver);
}
