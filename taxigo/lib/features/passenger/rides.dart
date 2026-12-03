import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'journey.dart';
import 'map_view.dart';
import 'planner.dart';
import 'style.dart';

String rideStatus(BuildContext c, RideStage s) => switch (s) {
  RideStage.searching => c.tr('Finding your driver', 'جارٍ البحث عن سائق'),
  RideStage.assigned => c.tr('Driver assigned', 'تم تعيين السائق'),
  RideStage.approaching => c.tr('Driver on the way', 'السائق في الطريق'),
  RideStage.arrived => c.tr('Driver has arrived', 'وصل السائق'),
  RideStage.riding => c.tr('Trip in progress', 'الرحلة جارية'),
  RideStage.completed => c.tr('Trip completed', 'اكتملت الرحلة'),
  _ => '',
};
String amount(BuildContext c, int n) => c.tr('AED $n', '$n د.إ');
String stamp(BuildContext c, DateTime t) {
  final l = MaterialLocalizations.of(c);
  return '${l.formatMediumDate(t)} · ${l.formatTimeOfDay(TimeOfDay.fromDateTime(t))}';
}

class DriverLine extends StatelessWidget {
  const DriverLine(this.car, {super.key});
  final Car car;
  @override
  Widget build(BuildContext c) => Row(
    children: [
      CircleAvatar(
        radius: 25,
        backgroundColor: soft(c),
        backgroundImage: const AssetImage('assets/dispatch/omar.webp'),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              driverName(c),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            sub(c, '★ 4.92 · ${car.color(c)} ${car.model}', size: 12),
          ],
        ),
      ),
      Container(
        decoration: BoxDecoration(
          border: Border.all(color: line(c)),
          borderRadius: BorderRadius.circular(5),
        ),
        padding: const EdgeInsets.all(5),
        child: const Text(
          'DXB 4817',
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ),
    ],
  );
}

class ActivePage extends StatefulWidget {
  const ActivePage({super.key});
  @override
  State<ActivePage> createState() => _ActiveState();
}

class _ActiveState extends State<ActivePage> {
  int stars = 0;
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c), s = j.stage;
    if (!j.active) return const HomePage();
    final labels = {
      RideStage.searching: c.tr('Match demo driver', 'تعيين سائق تجريبي'),
      RideStage.assigned: c.tr('Track approach', 'تتبّع اقتراب السائق'),
      RideStage.approaching: c.tr('Simulate arrival', 'محاكاة الوصول'),
      RideStage.arrived: c.tr('Start trip', 'ابدأ الرحلة'),
      RideStage.riding: c.tr('Complete trip', 'إنهاء الرحلة'),
    };
    return RiderFrame(
      MapSplit(
        map: const RideMap(route: true),
        fraction: .44,
        maxHeight: 345,
        panel: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(17, 14, 17, 6),
                children: [
                  Row(
                    children: [
                      Expanded(child: title(rideStatus(c, s), size: 22)),
                      if (s != RideStage.completed)
                        IconButton(
                          tooltip: c.tr('Cancel ride', 'إلغاء الرحلة'),
                          onPressed: () => cancelDialog(c),
                          icon: const Icon(Icons.close),
                        ),
                    ],
                  ),
                  if (s == RideStage.assigned && j.alerts)
                    Semantics(
                      liveRegion: true,
                      child: sub(
                        c,
                        c.tr('Omar accepted your request.', 'قَبِل عمر طلبك.'),
                      ),
                    ),
                  if (s == RideStage.searching) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 14),
                    sub(
                      c,
                      c.tr(
                        'Matching a simulated driver near your pickup.',
                        'نبحث عن سائق تجريبي قريب من نقطة الانطلاق.',
                      ),
                    ),
                  ] else if (s == RideStage.completed) ...[
                    sub(
                      c,
                      '${j.destination!.name(c)} · ${amount(c, j.history.first.amount)}',
                    ),
                    const SizedBox(height: 12),
                    DriverLine(j.car),
                    Section(c.tr('Rate your driver', 'قيّم السائق')),
                    Wrap(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                            tooltip: c.tr('$i stars', '$i نجوم'),
                            onPressed: () => setState(() => stars = i),
                            icon: Icon(
                              i <= stars ? Icons.star : Icons.star_border,
                              color: const Color(0xffcb9500),
                            ),
                          ),
                      ],
                    ),
                  ] else ...[
                    sub(
                      c,
                      s == RideStage.riding
                          ? c.tr(
                              'To ${j.destination!.name(c)} · ${((1 - j.progress) * j.path!.minutes).ceil()} min',
                              'إلى ${j.destination!.name(c)} · ${((1 - j.progress) * j.path!.minutes).ceil()} د',
                            )
                          : s == RideStage.arrived
                          ? j.pickup.name(c)
                          : c.tr(
                              'Pickup in ${((1 - j.progress) * j.car.eta).ceil()} min · ${j.pickup.name(c)}',
                              'الالتقاء خلال ${((1 - j.progress) * j.car.eta).ceil()} د · ${j.pickup.name(c)}',
                            ),
                    ),
                    const SizedBox(height: 10),
                    DriverLine(j.car),
                    const Divider(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        for (final (ico, key, label) in [
                          (Icons.call_outlined, 'call', c.tr('Call', 'اتصال')),
                          (
                            Icons.chat_bubble_outline,
                            'chat',
                            c.tr('Message', 'رسالة'),
                          ),
                          (Icons.ios_share, 'share', c.tr('Share', 'مشاركة')),
                          (
                            Icons.shield_outlined,
                            'safety',
                            c.tr('Safety', 'السلامة'),
                          ),
                        ])
                          TextButton(
                            onPressed: () => rideTools(c, key, label),
                            child: Column(
                              children: [
                                Icon(ico, size: 19),
                                Text(
                                  label,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 3, 16, 12),
              child: FilledButton(
                onPressed: s == RideStage.completed
                    ? (stars == 0
                          ? null
                          : () {
                              j.rate(stars);
                              c.go('/trips');
                            })
                    : j.advance,
                child: Text(
                  s == RideStage.completed
                      ? c.tr('Save rating', 'حفظ التقييم')
                      : labels[s]!,
                ),
              ),
            ),
          ],
        ),
      ),
      heading: c.tr('Your ride', 'رحلتك'),
      nav: false,
    );
  }
}

Future<void> cancelDialog(BuildContext c) async {
  final j = RiderScope.of(c);
  final yes = await showDialog<bool>(
    context: c,
    builder: (d) => AlertDialog(
      title: title(c.tr('Cancel this ride?', 'إلغاء هذه الرحلة؟')),
      content: Text(
        c.tr(
          'Your demo trip will appear as cancelled. No fee applies.',
          'ستظهر الرحلة التجريبية كملغاة في السجل. لا توجد رسوم.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(d, false),
          child: Text(c.tr('Keep ride', 'متابعة الرحلة')),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(d, true),
          child: Text(c.tr('Cancel ride', 'إلغاء الرحلة')),
        ),
      ],
    ),
  );
  if (yes == true && c.mounted && j.stage != RideStage.completed) {
    j.cancel();
    c.go('/trips');
  }
}

Future<void> rideTools(BuildContext c, String key, String label) async {
  final j = RiderScope.of(c);
  final summary = c.tr(
    'TaxiGo demo ride · ${j.pickup.en} → ${j.destination!.en} · Omar Haddad · DXB 4817',
    'رحلة تاكسي غو تجريبية · ${j.pickup.ar} ← ${j.destination!.ar} · عمر حداد · DXB 4817',
  );
  await showModalBottomSheet(
    context: c,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (s) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(s).bottom,
        ),
        child: StatefulBuilder(
          builder: (s, refresh) => ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(s).height * .65,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                title(label),
                const SizedBox(height: 12),
                if (key == 'call') ...[
                  const Icon(Icons.phone_disabled_outlined, size: 40),
                  Text(
                    c.tr(
                      'Calls are simulated. No phone call is placed.',
                      'الاتصالات تجريبية. لن يتم إجراء مكالمة هاتفية.',
                    ),
                  ),
                ],
                if (key == 'safety') ...[
                  const Icon(Icons.health_and_safety_outlined, size: 40),
                  Text(
                    c.tr(
                      'Check the plate DXB 4817 before boarding. This demo cannot contact emergency services. In an emergency, call your local emergency number directly.',
                      'تأكد من اللوحة DXB 4817 قبل الركوب. المحاكاة لا تتصل بالطوارئ. في حالة الخطر اتصل برقم الطوارئ المحلي مباشرة.',
                    ),
                  ),
                ],
                if (key == 'share') ...[
                  SelectableText(summary),
                  FilledButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: summary));
                      if (s.mounted) Navigator.pop(s);
                      if (c.mounted) {
                        notice(
                          c,
                          c.tr('Trip summary copied', 'تم نسخ ملخص الرحلة'),
                        );
                      }
                    },
                    child: Text(c.tr('Copy trip summary', 'نسخ ملخص الرحلة')),
                  ),
                ],
                if (key == 'chat') ...[
                  sub(
                    c,
                    c.tr(
                      'Local chat simulation. Messages stay on this device.',
                      'محادثة محلية تجريبية. تبقى الرسائل على هذا الجهاز.',
                    ),
                  ),
                  for (final msg in j.messages)
                    ListTile(
                      leading: const Icon(Icons.chat_outlined),
                      title: Text(msg),
                    ),
                  TextField(
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      labelText: c.tr(
                        'Message the driver',
                        'اكتب رسالة للسائق',
                      ),
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isEmpty) return;
                      refresh(() => j.messages.add(value.trim()));
                    },
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final msg in [
                        c.tr('I am at the pickup', 'أنا عند نقطة الالتقاء'),
                        c.tr('On my way', 'أنا في الطريق'),
                      ])
                        ActionChip(
                          label: Text(msg),
                          onPressed: () => refresh(() => j.messages.add(msg)),
                        ),
                    ],
                  ),
                ],
                TextButton(
                  onPressed: () => Navigator.pop(s),
                  child: Text(c.tr('Close', 'إغلاق')),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c);
    return RiderFrame(
      ReadingPane([
        title(c.tr('Your trips', 'رحلاتي')),
        const SizedBox(height: 12),
        if (j.history.isEmpty) ...[
          Image.asset(Car.economy.asset, height: 115),
          const SizedBox(height: 16),
          title(
            c.tr('Your first ride awaits', 'رحلتك الأولى بانتظارك'),
            size: 19,
          ),
          sub(
            c,
            c.tr(
              'Completed and cancelled demo rides will appear here.',
              'ستظهر رحلاتك التجريبية المكتملة والملغاة هنا.',
            ),
          ),
          const SizedBox(height: 15),
          FilledButton(
            onPressed: () => c.go('/'),
            child: Text(c.tr('Plan a ride', 'احجز رحلة')),
          ),
        ],
        for (final h in j.history) ...[
          InkWell(
            onTap: () => c.go('/trips/${h.time.millisecondsSinceEpoch}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: sub(c, stamp(c, h.time))),
                      Text(
                        h.cancelled
                            ? c.tr('Cancelled', 'ملغاة')
                            : c.tr('Completed', 'مكتملة'),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Image.asset(h.car.asset, width: 70),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            title(h.to.name(c), size: 17),
                            sub(c, h.from.name(c)),
                            sub(
                              c,
                              '${h.car.name(c)} · ${h.assigned ? driverName(c) : c.tr('Unassigned', 'بلا سائق')}',
                              size: 12,
                            ),
                          ],
                        ),
                      ),
                      Text(amount(c, h.amount)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 4),
        ],
      ]),
      index: 1,
    );
  }
}

class DetailsPage extends StatelessWidget {
  const DetailsPage(this.tripId, {super.key, this.receipt = false});
  final String tripId;
  final bool receipt;
  @override
  Widget build(BuildContext c) {
    final j = RiderScope.of(c);
    final h = j.history
        .where((r) => '${r.time.millisecondsSinceEpoch}' == tripId)
        .firstOrNull;
    if (h == null) return const HistoryPage();
    return RiderFrame(
      ReadingPane([
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: DemoTag(),
        ),
        const SizedBox(height: 15),
        title(receipt ? amount(c, h.amount) : h.to.name(c)),
        sub(c, stamp(c, h.time)),
        const Divider(height: 26),
        ActionRow(
          Icons.trip_origin,
          h.from.name(c),
          null,
          detail: h.from.address(c),
        ),
        ActionRow(
          Icons.location_on_outlined,
          h.to.name(c),
          null,
          detail: h.to.address(c),
        ),
        const Divider(),
        if (h.assigned) DriverLine(h.car),
        const SizedBox(height: 12),
        for (final (k, v) in [
          (
            c.tr('Status', 'الحالة'),
            h.cancelled
                ? c.tr('Cancelled', 'ملغاة')
                : c.tr('Completed', 'مكتملة'),
          ),
          (c.tr('Vehicle', 'المركبة'), h.car.name(c)),
          (
            c.tr('Estimated route', 'المسار التقديري'),
            c.tr(
              '${h.km.toStringAsFixed(1)} km · ${h.minutes} min',
              '${h.km.toStringAsFixed(1)} كم · ${h.minutes} د',
            ),
          ),
          (c.tr('Payment', 'الدفع'), methodName(c, h.payment)),
          (c.tr('Total', 'المجموع'), amount(c, h.amount)),
          if (h.rating > 0) (c.tr('Your rating', 'تقييمك'), '${h.rating} / 5'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: sub(c, k)),
                Text(v),
              ],
            ),
          ),
        if (!receipt) ...[
          TextButton.icon(
            onPressed: () => c.go('/trips/$tripId/receipt'),
            icon: const Icon(Icons.receipt_long_outlined),
            label: Text(c.tr('View receipt', 'عرض الإيصال')),
          ),
          FilledButton(
            onPressed: () async {
              if (await j.plan(h.from, h.to) && c.mounted) {
                j.selectCar(h.car);
                c.go('/vehicles');
              }
            },
            child: Text(c.tr('Book again', 'احجز مجدداً')),
          ),
        ],
      ]),
      nav: false,
      heading: receipt
          ? c.tr('Receipt preview', 'معاينة الإيصال')
          : c.tr('Trip details', 'تفاصيل الرحلة'),
      back: () => c.go(receipt ? '/trips/$tripId' : '/trips'),
    );
  }
}
