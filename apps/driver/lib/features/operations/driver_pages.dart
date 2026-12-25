import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

import 'driver_shift.dart';

class DriverShell extends StatelessWidget {
  const DriverShell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 790;
    final labels = [
      context.tr('Workspace', 'مساحة العمل'),
      context.tr('Activity', 'النشاط'),
      context.tr('Account', 'الحساب'),
    ];
    const paths = ['/', '/activity', '/account'];
    const icons = [
      Icons.dashboard_outlined,
      Icons.timeline_rounded,
      Icons.person_outline_rounded,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: taxiInk,
              padding: EdgeInsets.symmetric(
                horizontal: wide ? 28 : 10,
                vertical: 12,
              ),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: TaxiLogo(driver: wide, onDark: true),
                  ),
                  const Spacer(),
                  if (wide)
                    for (var index = 0; index < labels.length; index++)
                      TextButton.icon(
                        onPressed: () => context.go(paths[index]),
                        style: TextButton.styleFrom(
                          foregroundColor: path == paths[index]
                              ? taxiGold
                              : Colors.white,
                        ),
                        icon: Icon(icons[index], size: 18),
                        label: Text(labels[index]),
                      ),
                  if (wide) const Spacer(),
                  Theme(
                    data: taxiTheme(Brightness.dark),
                    child: const LanguageButton(),
                  ),
                  const SizedBox(width: 8),
                  const AppearanceButton(),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: paths.indexOf(path),
              onDestinationSelected: (index) => context.go(paths[index]),
              destinations: [
                for (var index = 0; index < labels.length; index++)
                  NavigationDestination(
                    icon: Icon(icons[index]),
                    label: labels[index],
                  ),
              ],
            ),
    );
  }
}

class DriverDashboard extends ConsumerWidget {
  const DriverDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shift = ref.watch(shiftProvider);
    final controller = ref.read(shiftProvider.notifier);
    final offline = shift.status == ShiftStatus.offline;
    final available = shift.status == ShiftStatus.available;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final operations = _Operations(shift: shift, controller: controller);
        final map = CityMap(
          dark: true,
          pickup: shift.request == DemoRequest.waterfront
              ? CityStop.garden
              : CityStop.station,
          destination: offline || available
              ? null
              : shift.request == DemoRequest.waterfront
              ? CityStop.waterfront
              : CityStop.museum,
        );
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 26 : 13),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1340),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr('Driver workspace', 'مساحة عمل السائق'),
                    style: TextStyle(
                      fontSize: wide ? 39 : 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr(
                      'Manage availability and follow every step of your demo shift.',
                      'أدر توفّرك وتابع كل خطوة في ورديتك التجريبية.',
                    ),
                  ),
                  const SizedBox(height: 17),
                  _ShiftSummary(
                    shift: shift,
                    onToggle: offline || available ? controller.toggle : null,
                  ),
                  const SizedBox(height: 15),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: SizedBox(height: 480, child: map)),
                        const SizedBox(width: 16),
                        SizedBox(width: 360, child: operations),
                      ],
                    )
                  else ...[
                    operations,
                    const SizedBox(height: 14),
                    SizedBox(height: 265, child: map),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ShiftSummary extends StatelessWidget {
  const _ShiftSummary({required this.shift, required this.onToggle});
  final DriverShift shift;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final offline = shift.status == ShiftStatus.offline;
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: taxiForest,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Wrap(
        runSpacing: 12,
        spacing: 24,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B5146),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  offline ? Icons.pause_rounded : Icons.bolt_rounded,
                  color: taxiGold,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offline
                        ? context.tr('You’re offline', 'أنت غير متاح')
                        : context.tr('You’re online', 'أنت متاح'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    offline
                        ? context.tr('Requests are paused', 'الطلبات متوقفة')
                        : context.tr(
                            'Demo shift active',
                            'الوردية التجريبية نشطة',
                          ),
                    style: const TextStyle(
                      color: Color(0xFFC9DACD),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SimulationBadge(onDark: true),
          if (onToggle != null)
            FilledButton(
              onPressed: onToggle,
              child: Text(
                offline
                    ? context.tr('Go online', 'تفعيل التوفر')
                    : context.tr('Go offline', 'إيقاف التوفر'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Operations extends StatelessWidget {
  const _Operations({required this.shift, required this.controller});
  final DriverShift shift;
  final ShiftController controller;

  @override
  Widget build(BuildContext context) {
    final request = shift.request;
    final offline = shift.status == ShiftStatus.offline;
    final available = shift.status == ShiftStatus.available;
    final pickedUp = shift.status == ShiftStatus.pickedUp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TaxiPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                offline
                    ? context.tr('Ride requests', 'طلبات الرحلات')
                    : available
                    ? context.tr('Sample request', 'طلب تجريبي')
                    : context.tr('Demo trip in progress', 'رحلة تجريبية جارية'),
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 9),
              if (offline)
                Text(
                  context.tr(
                    'Go online to try handling a sample ride request.',
                    'فعّل التوفر لتجربة التعامل مع طلب رحلة.',
                  ),
                )
              else ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.my_location_rounded),
                  title: Text(context.tr(request.pickup, request.pickupAr)),
                  subtitle: Text(context.tr('Pickup', 'الالتقاء')),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.place_outlined),
                  title: Text(
                    context.tr(request.destination, request.destinationAr),
                  ),
                  subtitle: Text(context.tr('Destination', 'الوجهة')),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(
                    'Sample fare · AED ${request.fare}',
                    'سعر تجريبي · ${request.fare} د.إ',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: available
                      ? controller.accept
                      : pickedUp
                      ? controller.completeTrip
                      : controller.startTrip,
                  child: Text(
                    available
                        ? context.tr('Accept request', 'قبول الطلب')
                        : pickedUp
                        ? context.tr('Complete trip', 'إكمال الرحلة')
                        : context.tr('Start trip', 'بدء الرحلة'),
                  ),
                ),
                if (available)
                  TextButton(
                    onPressed: controller.decline,
                    child: Text(context.tr('Decline', 'رفض')),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        TaxiPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('Shift activity', 'نشاط الوردية'),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  '${shift.trips.length} completed · AED ${shift.earnings} simulated',
                  '${shift.trips.length} مكتملة · ${shift.earnings} د.إ تجريبية',
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/activity'),
                child: Text(context.tr('View activity', 'عرض النشاط')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DriverActivity extends ConsumerWidget {
  const DriverActivity({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shift = ref.watch(shiftProvider);
    return _DriverColumn(
      title: context.tr('Shift activity', 'نشاط الوردية'),
      subtitle: context.tr(
        'Completed demo trips and simulated earnings.',
        'الرحلات التجريبية المكتملة والأرباح المحاكاة.',
      ),
      children: [
        TaxiPanel(
          child: Text(
            context.tr(
              'Simulated earnings · AED ${shift.earnings}',
              'الأرباح التجريبية · ${shift.earnings} د.إ',
            ),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
        ),
        if (shift.trips.isEmpty)
          TaxiPanel(
            child: Text(
              context.tr(
                'No completed trips this session.',
                'لا توجد رحلات مكتملة في هذه الجلسة.',
              ),
            ),
          ),
        for (final ride in shift.trips)
          TaxiPanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.check_circle_outline),
              title: Text(context.tr(ride.destination, ride.destinationAr)),
              subtitle: Text(context.tr(ride.pickup, ride.pickupAr)),
              trailing: Text(
                context.tr('AED ${ride.fare}', '${ride.fare} د.إ'),
              ),
            ),
          ),
      ],
    );
  }
}

class DriverAccount extends ConsumerWidget {
  const DriverAccount({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(demoSessionProvider);
    return _DriverColumn(
      title: context.tr('Driver account', 'حساب السائق'),
      subtitle: context.tr(
        'Manage the current development session.',
        'أدر جلسة التطوير الحالية.',
      ),
      children: [
        TaxiPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name ?? context.tr('Guest driver', 'سائق ضيف'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (name == null) ...[
                    FilledButton(
                      onPressed: () => context.go('/login'),
                      child: Text(context.tr('Sign in', 'تسجيل الدخول')),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/signup'),
                      child: Text(
                        context.tr('Create an account', 'إنشاء حساب'),
                      ),
                    ),
                  ] else
                    FilledButton(
                      onPressed: ref.read(demoSessionProvider.notifier).close,
                      child: Text(
                        context.tr(
                          'End demo session',
                          'إنهاء الجلسة التجريبية',
                        ),
                      ),
                    ),
                  OutlinedButton(
                    onPressed: () => context.go('/welcome'),
                    child: Text(context.tr('Onboarding', 'التعريف بالتطبيق')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DriverColumn extends StatelessWidget {
  const _DriverColumn({
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String title, subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 7),
              Text(subtitle),
              const SizedBox(height: 10),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SimulationBadge(),
              ),
              const SizedBox(height: 12),
              for (final child in children)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: child,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
