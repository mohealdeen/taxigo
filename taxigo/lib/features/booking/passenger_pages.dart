import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

import 'demo_booking.dart';

extension on DemoPlace {
  CityStop get mapStop => switch (this) {
    DemoPlace.gardens => CityStop.garden,
    DemoPlace.station => CityStop.station,
    DemoPlace.waterfront => CityStop.waterfront,
    DemoPlace.museum => CityStop.museum,
  };
}

class PassengerShell extends StatelessWidget {
  const PassengerShell({super.key, required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 790;
    final labels = [
      context.tr('Book', 'احجز'),
      context.tr('Trips', 'الرحلات'),
      context.tr('Account', 'الحساب'),
    ];
    const paths = ['/', '/trips', '/account'];
    const icons = [
      Icons.route_rounded,
      Icons.receipt_long_outlined,
      Icons.person_outline_rounded,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  bottom: BorderSide(color: Theme.of(context).dividerColor),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 33 : 13,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const TaxiLogo(),
                    ),
                    const Spacer(),
                    if (wide)
                      for (var index = 0; index < paths.length; index++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: path == paths[index]
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: taxiGold,
                                    foregroundColor: taxiInk,
                                  ),
                                  onPressed: () => context.go(paths[index]),
                                  icon: Icon(icons[index], size: 18),
                                  label: Text(
                                    labels[index],
                                    style: const TextStyle(color: taxiInk),
                                  ),
                                )
                              : TextButton.icon(
                                  onPressed: () => context.go(paths[index]),
                                  icon: Icon(icons[index], size: 18),
                                  label: Text(labels[index]),
                                ),
                        ),
                    if (wide) const Spacer(),
                    const LanguageButton(),
                    const SizedBox(width: 8),
                    const AppearanceButton(),
                  ],
                ),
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
                for (var index = 0; index < paths.length; index++)
                  NavigationDestination(
                    icon: Icon(icons[index]),
                    label: labels[index],
                  ),
              ],
            ),
    );
  }
}

class BookingPage extends ConsumerStatefulWidget {
  const BookingPage({super.key});

  @override
  ConsumerState<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends ConsumerState<BookingPage> {
  DemoPlace _pickup = DemoPlace.gardens;
  DemoPlace? _destination;
  VehicleTier _tier = VehicleTier.go;

  Future<void> _choose({required bool pickup}) async {
    final value = await showModalBottomSheet<DemoPlace>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _PlacePicker(
        pickup: pickup,
        excluded: pickup ? _destination : _pickup,
      ),
    );
    if (!mounted || value == null) return;
    setState(() {
      if (pickup) {
        _pickup = value;
      } else {
        _destination = value;
      }
    });
  }

  Future<void> _confirm(DemoRide ride) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          context.tr('Confirm demo ride?', 'تأكيد الرحلة التجريبية؟'),
        ),
        content: Text(
          context.tr(
            'This adds a sample trip to your session. No driver will be contacted.',
            'تُضاف رحلة تجريبية إلى جلستك دون الاتصال بأي سائق.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Back', 'رجوع')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              context.tr('Confirm demo ride', 'تأكيد الرحلة التجريبية'),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    ref.read(demoRidesProvider.notifier).add(ride);
    context.go('/trips');
  }

  @override
  Widget build(BuildContext context) {
    final destination = _destination;
    final ride = destination == null
        ? null
        : DemoRide(_pickup, destination, _tier);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final form = _BookingForm(
          pickup: _pickup,
          destination: destination,
          tier: _tier,
          ride: ride,
          choosePickup: () => _choose(pickup: true),
          chooseDestination: () => _choose(pickup: false),
          chooseQuick: (place) => setState(() => _destination = place),
          chooseTier: (tier) => setState(() => _tier = tier),
          confirm: ride == null ? null : () => _confirm(ride),
        );
        final map = CityMap(
          pickup: _pickup.mapStop,
          destination: destination?.mapStop,
          dark: dark,
        );
        return SingleChildScrollView(
          padding: EdgeInsets.all(wide ? 30 : 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PassengerIntro(wide: wide),
                  SizedBox(height: wide ? 22 : 14),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 395, child: form),
                        const SizedBox(width: 20),
                        Expanded(child: SizedBox(height: 607, child: map)),
                      ],
                    )
                  else ...[
                    SizedBox(height: 265, child: map),
                    const SizedBox(height: 12),
                    form,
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

class _PassengerIntro extends StatelessWidget {
  const _PassengerIntro({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(wide ? 27 : 17),
      decoration: BoxDecoration(
        color: taxiForest,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Your city, within reach.', 'مدينتك في متناولك.'),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: wide ? 35 : 23,
                    letterSpacing: -1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  context.tr(
                    'Choose where to go and preview an illustrative ride.',
                    'اختر وجهتك واستعرض رحلة توضيحية.',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFD2E1D8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (wide)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: taxiGold,
                side: const BorderSide(color: Color(0xFF597065)),
              ),
              onPressed: () => context.go('/welcome'),
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: Text(context.tr('How it works', 'طريقة الاستخدام')),
            ),
        ],
      ),
    );
  }
}

class _BookingForm extends StatelessWidget {
  const _BookingForm({
    required this.pickup,
    required this.destination,
    required this.tier,
    required this.ride,
    required this.choosePickup,
    required this.chooseDestination,
    required this.chooseQuick,
    required this.chooseTier,
    required this.confirm,
  });

  final DemoPlace pickup;
  final DemoPlace? destination;
  final VehicleTier tier;
  final DemoRide? ride;
  final VoidCallback choosePickup;
  final VoidCallback chooseDestination;
  final ValueChanged<DemoPlace> chooseQuick;
  final ValueChanged<VehicleTier> chooseTier;
  final VoidCallback? confirm;

  @override
  Widget build(BuildContext context) {
    final quote = ride;
    final scheme = Theme.of(context).colorScheme;
    return TaxiPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Where to?', 'إلى أين؟'),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            context.tr(
              'Set your pickup and destination.',
              'حدّد نقطة الالتقاء والوجهة.',
            ),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 21),
          _PlaceButton(
            label: context.tr('Pickup', 'الالتقاء'),
            value: context.tr(pickup.en, pickup.ar),
            icon: Icons.my_location_rounded,
            onPressed: choosePickup,
          ),
          const SizedBox(height: 9),
          _PlaceButton(
            label: context.tr('Destination', 'الوجهة'),
            value: destination == null
                ? context.tr('Search a demo location', 'ابحث عن موقع تجريبي')
                : context.tr(destination!.en, destination!.ar),
            icon: Icons.place_outlined,
            onPressed: chooseDestination,
          ),
          const SizedBox(height: 21),
          if (quote == null) ...[
            Text(
              context.tr('Suggested places', 'أماكن مقترحة'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final place
                in DemoPlace.values.where((place) => place != pickup).take(2))
              ListTile(
                contentPadding: EdgeInsets.zero,
                minLeadingWidth: 20,
                leading: const Icon(Icons.near_me_outlined, size: 20),
                title: Text(
                  context.tr(place.en, place.ar),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(context.tr(place.detailEn, place.detailAr)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => chooseQuick(place),
              ),
          ] else ...[
            Text(
              context.tr('Choose your vehicle', 'اختر مركبتك'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final option in VehicleTier.values)
                  ChoiceChip(
                    label: Text(
                      option == VehicleTier.comfort
                          ? context.tr('Comfort', 'راحة')
                          : option.label,
                    ),
                    selected: tier == option,
                    onSelected: (_) => chooseTier(option),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(
                        '${quote.distance} km · ${quote.minutes} min',
                        '${quote.distance} كم · ${quote.minutes} دقيقة',
                      ),
                    ),
                  ),
                  Text(
                    context.tr('AED ${quote.fare}', '${quote.fare} د.إ'),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('Illustrative route and fare', 'مسار وسعر توضيحيان'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: confirm,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(context.tr('Request demo ride', 'اطلب رحلة تجريبية')),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlaceButton extends StatelessWidget {
  const _PlaceButton({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
  });
  final String label, value;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      borderRadius: BorderRadius.circular(14),
      color: scheme.surfaceContainerLow,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, size: 20),
        title: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        ),
        subtitle: Text(label, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.search_rounded, size: 18),
        onTap: onPressed,
      ),
    );
  }
}

class _PlacePicker extends StatefulWidget {
  const _PlacePicker({required this.pickup, required this.excluded});
  final bool pickup;
  final DemoPlace? excluded;

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final places = DemoPlace.values.where((place) {
      final label =
          '${place.en} ${place.ar} ${place.detailEn} ${place.detailAr}'
              .toLowerCase();
      return place != widget.excluded && label.contains(_query);
    }).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        19,
        0,
        19,
        19 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: 325,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.pickup
                  ? context.tr('Choose pickup', 'اختر نقطة الالتقاء')
                  : context.tr('Choose destination', 'اختر الوجهة'),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: context.tr(
                  'Search demo places',
                  'ابحث في الأماكن التجريبية',
                ),
              ),
              onChanged: (value) =>
                  setState(() => _query = value.trim().toLowerCase()),
            ),
            const SizedBox(height: 7),
            Expanded(
              child: places.isEmpty
                  ? Center(
                      child: Text(
                        context.tr(
                          'No matching places',
                          'لا توجد أماكن مطابقة',
                        ),
                      ),
                    )
                  : ListView(
                      children: [
                        for (final place in places)
                          ListTile(
                            leading: const Icon(Icons.location_on_outlined),
                            title: Text(context.tr(place.en, place.ar)),
                            subtitle: Text(
                              context.tr(place.detailEn, place.detailAr),
                            ),
                            onTap: () => Navigator.pop(context, place),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class TripsPage extends ConsumerWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rides = ref.watch(demoRidesProvider);
    return PassengerColumn(
      title: context.tr('Your trips', 'رحلاتك'),
      subtitle: context.tr(
        'Demo activity for this session.',
        'نشاط المحاكاة لهذه الجلسة.',
      ),
      children: [
        if (rides.isEmpty)
          TaxiPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('No trips yet', 'لا توجد رحلات بعد'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.go('/'),
                  child: Text(context.tr('Plan a ride', 'خطّط لرحلة')),
                ),
              ],
            ),
          ),
        for (final ride in rides)
          TaxiPanel(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.route_outlined),
              title: Text(
                context.tr(ride.destination.en, ride.destination.ar),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(context.tr(ride.pickup.en, ride.pickup.ar)),
              trailing: Text(
                context.tr('AED ${ride.fare}', '${ride.fare} د.إ'),
              ),
            ),
          ),
        if (rides.isNotEmpty)
          FilledButton(
            onPressed: () => context.go('/'),
            child: Text(context.tr('Plan another ride', 'خطّط لرحلة أخرى')),
          ),
      ],
    );
  }
}

class PassengerAccount extends ConsumerWidget {
  const PassengerAccount({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(demoSessionProvider);
    return PassengerColumn(
      title: context.tr('Account', 'الحساب'),
      subtitle: context.tr(
        'Access your demo session and preferences.',
        'أدر جلسة المحاكاة وتفضيلاتك.',
      ),
      children: [
        TaxiPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name ??
                    context.tr(
                      'You’re exploring as a guest',
                      'أنت تستكشف التطبيق كضيف',
                    ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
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

class PassengerColumn extends StatelessWidget {
  const PassengerColumn({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String title, subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 35,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(subtitle),
              const SizedBox(height: 10),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SimulationBadge(),
              ),
              const SizedBox(height: 10),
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
