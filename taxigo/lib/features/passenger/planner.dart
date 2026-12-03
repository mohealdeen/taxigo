import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'journey.dart';
import 'mobility.dart';
import 'map_view.dart';
import 'style.dart';

Future<void> chooseStop(BuildContext c, String field, Stop s) async {
  final j = RiderScope.of(c);
  if (field == 'home' || field == 'work') {
    if (field == 'home') {
      j.home = s;
    } else {
      j.work = s;
    }
    await j.save();
    if (c.mounted) c.go('/settings/addresses');
    return;
  }
  if (field == 'pickup' && j.destination == null) {
    j.setPickup(s);
    c.go('/');
    return;
  }
  final ok = await j.plan(
    field == 'pickup' ? s : j.pickup,
    field == 'pickup' ? j.destination! : s,
  );
  if (!c.mounted) return;
  if (ok) {
    c.go('/vehicles');
  } else {
    notice(c, c.tr('Choose two different locations.', 'اختر موقعين مختلفين.'));
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c);
    return RiderFrame(
      MapSplit(
        map: const RideMap(),
        fraction: .40,
        maxHeight: 300,
        panel: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => c.go('/search/destination'),
              child: Ink(
                decoration: BoxDecoration(
                  color: night(c)
                      ? const Color(0xff33352e)
                      : const Color(0xfff3f2e9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: line(c)),
                ),
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.search, color: ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: title(c.tr('Where to?', 'إلى أين؟'), size: 22),
                    ),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
            ActionRow(
              Icons.trip_origin,
              j.pickup.name(c),
              () => c.go('/search/pickup'),
              detail: c.tr('Pickup · Edit location', 'الانطلاق · تعديل الموقع'),
              trailing: const Icon(Icons.edit_outlined, size: 17),
            ),
            Row(
              children: [
                for (final (ico, name, s) in [
                  (Icons.home_outlined, c.tr('Home', 'المنزل'), j.home),
                  (Icons.work_outline, c.tr('Work', 'العمل'), j.work),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: OutlinedButton.icon(
                        onPressed: () => chooseStop(c, 'destination', s),
                        icon: Icon(ico, size: 18),
                        label: Text(name),
                      ),
                    ),
                  ),
              ],
            ),
            Section(c.tr('Recent destinations', 'الوجهات الأخيرة')),
            for (final s in j.recent)
              ActionRow(
                Icons.history,
                s.name(c),
                () => chooseStop(c, 'destination', s),
                detail: s.address(c),
              ),
          ],
        ),
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage(this.field, {super.key});
  final String field;
  @override
  State<SearchPage> createState() => _SearchState();
}

class _SearchState extends State<SearchPage> {
  final input = TextEditingController();
  Timer? timer;
  int version = 0;
  List<Stop> items = [];
  bool busy = false, locating = false;
  String? error;
  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  void search(String value) {
    final id = ++version;
    timer?.cancel();
    setState(() {
      busy = value.trim().isNotEmpty;
      items = [];
      error = null;
    });
    if (!busy) return;
    final j = RiderScope.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    timer = Timer(const Duration(milliseconds: 330), () async {
      final result = await j.withMaps((m) => m.search(value.trim(), lang));
      if (mounted && id == version) {
        setState(() {
          items = result;
          busy = false;
        });
      }
    });
  }

  Future<void> gps() async {
    final j = RiderScope.of(context);
    setState(() {
      locating = true;
      error = null;
    });
    try {
      final p = await j.geo.locate();
      if (!mounted) return;
      j.gps = p;
      final s = Stop(
        'Current GPS location',
        'موقع الجهاز الحالي',
        coordinates(p),
        coordinates(p),
        p,
      );
      await chooseStop(context, widget.field, s);
    } catch (_) {
      if (mounted) {
        setState(
          () => error = context.tr(
            'Location unavailable. Allow location access in your browser or choose a pin.',
            'تعذّر تحديد الموقع. اسمح بالوصول إلى موقعك أو اختر دبوساً على الخريطة.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => locating = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c), q = input.text.trim();
    final which = fieldTitle(c, widget.field);
    return RiderFrame(
      ReadingPane([
        TextField(
          controller: input,
          onChanged: search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            labelText: c.tr('Search an address', 'ابحث عن عنوان'),
            suffixIcon: q.isEmpty
                ? null
                : IconButton(
                    tooltip: c.tr('Clear', 'مسح'),
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      input.clear();
                      search('');
                    },
                  ),
          ),
        ),
        ActionRow(
          Icons.add_location_alt_outlined,
          c.tr('Choose on map', 'اختر على الخريطة'),
          () => c.go('/pin/${widget.field}', extra: q),
          detail: q.isEmpty
              ? null
              : c.tr('Set a pin for “$q”', 'حدّد دبوساً لـ «$q»'),
        ),
        ActionRow(
          Icons.my_location,
          locating
              ? c.tr('Locating…', 'جارٍ تحديد الموقع…')
              : c.tr('Use current GPS location', 'استخدم موقع الجهاز الحالي'),
          locating ? null : gps,
        ),
        if (error != null)
          Text(error!, style: TextStyle(color: Theme.of(c).colorScheme.error)),
        if (q.isEmpty) ...[
          Section(c.tr('Saved places', 'الأماكن المحفوظة')),
          ActionRow(
            Icons.home_outlined,
            c.tr('Home', 'المنزل'),
            () => chooseStop(c, widget.field, j.home),
            detail: j.home.name(c),
          ),
          ActionRow(
            Icons.work_outline,
            c.tr('Work', 'العمل'),
            () => chooseStop(c, widget.field, j.work),
            detail: j.work.name(c),
          ),
          Section(c.tr('Recent destinations', 'الوجهات الأخيرة')),
        ] else
          Section(c.tr('Search results', 'نتائج البحث')),
        if (busy) const LinearProgressIndicator(),
        for (final s in q.isEmpty ? j.recent : items)
          ActionRow(
            q.isEmpty ? Icons.history : Icons.location_on_outlined,
            s.name(c),
            () => chooseStop(c, widget.field, s),
            detail: s.address(c),
          ),
        if (q.isNotEmpty && !busy && items.isEmpty)
          sub(
            c,
            c.tr(
              'No matching address. Choose its position on the map above.',
              'لم نعثر على العنوان. يمكنك تحديد مكانه على الخريطة.',
            ),
          ),
      ]),
      heading: which,
      nav: false,
      back: () => c.go(
        widget.field == 'home' || widget.field == 'work'
            ? '/settings/addresses'
            : j.path == null
            ? '/'
            : '/vehicles',
      ),
    );
  }
}

String fieldTitle(BuildContext c, String f) => switch (f) {
  'pickup' => c.tr('Pickup location', 'موقع الانطلاق'),
  'home' => c.tr('Home address', 'عنوان المنزل'),
  'work' => c.tr('Work address', 'عنوان العمل'),
  _ => c.tr('Destination', 'الوجهة'),
};

class PinPage extends StatefulWidget {
  const PinPage(this.field, this.name, {super.key});
  final String field, name;
  @override
  State<PinPage> createState() => _PinState();
}

class _PinState extends State<PinPage> {
  LatLng? initial;
  final center = ValueNotifier<LatLng?>(null);
  @override
  void dispose() {
    center.dispose();
    super.dispose();
  }

  bool busy = false;
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c);
    initial ??= switch (widget.field) {
      'home' => j.home.point,
      'work' => j.work.point,
      'destination' => j.destination?.point ?? j.pickup.point,
      _ => j.pickup.point,
    };
    return RiderFrame(
      Column(
        children: [
          Expanded(
            child: RideMap(pick: initial, onCenter: (p) => center.value = p),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title(
                  widget.name.isEmpty
                      ? fieldTitle(c, widget.field)
                      : widget.name,
                  size: 19,
                ),
                sub(
                  c,
                  c.tr(
                    'Drag the map or tap to move the pin.',
                    'اسحب الخريطة أو اضغط عليها لتحريك الدبوس.',
                  ),
                ),
                ValueListenableBuilder<LatLng?>(
                  valueListenable: center,
                  builder: (c, v, _) =>
                      sub(c, coordinates(v ?? initial!), size: 12),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () async {
                          setState(() => busy = true);
                          final p = center.value ?? initial!;
                          final lang = Localizations.localeOf(c).languageCode;
                          final s = widget.name.isNotEmpty
                              ? Stop.pin(p, widget.name)
                              : await j.withMaps((m) => m.reverse(p, lang));
                          if (c.mounted) await chooseStop(c, widget.field, s);
                          if (mounted) setState(() => busy = false);
                        },
                  child: Text(c.tr('Use this location', 'اعتمد هذا الموقع')),
                ),
              ],
            ),
          ),
        ],
      ),
      heading: c.tr('Place a pin', 'تحديد موقع بالدبوس'),
      back: () => c.go('/search/${widget.field}'),
      nav: false,
    );
  }
}

class VehiclesPage extends StatefulWidget {
  const VehiclesPage({super.key});
  @override
  State<VehiclesPage> createState() => _VehiclesState();
}

class _VehiclesState extends State<VehiclesPage> {
  bool booking = false;
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c), r = j.path;
    if (r == null) return const HomePage();
    return RiderFrame(
      MapSplit(
        fraction: .65,
        maxHeight: 490,
        map: const RideMap(route: true),
        panel: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title(c.tr('Choose a ride', 'اختر مركبتك'), size: 21),
                  Wrap(
                    spacing: 4,
                    children: [
                      for (final (f, s) in [
                        ('pickup', j.pickup),
                        ('destination', j.destination!),
                      ])
                        InkWell(
                          onTap: () => c.go('/search/$f'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Text(
                              '${s.name(c)} ↗',
                              style: TextStyle(
                                fontSize: 12,
                                color: muted(c),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  for (final car in Car.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Material(
                        color: car == j.car
                            ? (night(c)
                                  ? const Color(0xff393628)
                                  : const Color(0xfffff8dd))
                            : paper(c),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => j.selectCar(car),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: car == j.car ? textColor(c) : line(c),
                                width: car == j.car ? 1.6 : 1,
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Image.asset(car.asset, width: 70, height: 48),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        car.name(c),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                      sub(
                                        c,
                                        c.tr(car.desc, car.descAr),
                                        size: 11,
                                      ),
                                      sub(
                                        c,
                                        c.tr(
                                          '${car.seats} seats · ${car.bags} bags',
                                          '${car.seats} ركاب · ${car.bags} حقائب',
                                        ),
                                        size: 11,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      c.tr(
                                        'AED ${car.price(r)}',
                                        '${car.price(r)} د.إ',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    sub(
                                      c,
                                      c.tr(
                                        'Available · ${car.eta} min',
                                        'متاحة · ${car.eta} د',
                                      ),
                                      size: 11,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () => paymentSheet(c),
                          icon: const Icon(Icons.wallet_outlined, size: 17),
                          label: Text(methodName(c, j.payment)),
                        ),
                      ),
                      Text(
                        c.tr(
                          '${r.minutes} min trip',
                          'مدة الرحلة ${r.minutes} د',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  FilledButton(
                    onPressed: booking
                        ? null
                        : () async {
                            setState(() => booking = true);
                            await j.book();
                            if (c.mounted) c.go('/ride');
                          },
                    child: Text(
                      c.tr(
                        'Confirm ${j.car.en} · AED ${j.car.price(r)}',
                        'تأكيد ${j.car.ar} · ${j.car.price(r)} د.إ',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      heading: c.tr('Ride options', 'خيارات الرحلة'),
      nav: false,
      back: () => c.go('/'),
    );
  }
}

Future<void> paymentSheet(BuildContext c) async {
  final j = RiderScope.of(c);
  await showModalBottomSheet(
    context: c,
    showDragHandle: true,
    builder: (s) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title(c.tr('Payment method', 'طريقة الدفع')),
            for (final m in ['cash', 'card'])
              ActionRow(
                m == 'cash' ? Icons.payments_outlined : Icons.credit_card,
                methodName(c, m),
                () {
                  j.payment = m;
                  j.save();
                  Navigator.pop(s);
                },
                trailing: Icon(
                  j.payment == m ? Icons.check_circle : Icons.circle_outlined,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
