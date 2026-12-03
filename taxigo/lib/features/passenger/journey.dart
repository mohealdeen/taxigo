import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taxigo_ui/taxigo_ui.dart';
import 'mobility.dart';

enum Car {
  economy(
    'Economy',
    'اقتصادية',
    'Everyday city rides',
    'للتنقّل اليومي',
    4,
    2,
    3,
    1,
  ),
  comfort(
    'Comfort',
    'مريحة',
    'A little more legroom',
    'مساحة أوسع للساقين',
    4,
    3,
    4,
    1.35,
  ),
  business('Business', 'أعمال', 'Executive sedan', 'سيدان فاخرة', 3, 2, 6, 2.1),
  xl(
    'XL',
    'عائلية XL',
    'Room for the whole group',
    'تتسع للمجموعة بأكملها',
    6,
    4,
    7,
    1.7,
  ),
  electric(
    'Electric',
    'كهربائية',
    'Quiet electric drive',
    'رحلة كهربائية هادئة',
    4,
    2,
    5,
    1.2,
  );

  const Car(
    this.en,
    this.ar,
    this.desc,
    this.descAr,
    this.seats,
    this.bags,
    this.eta,
    this.rate,
  );
  final String en, ar, desc, descAr;
  final int seats, bags, eta;
  final double rate;
  String name(BuildContext c) => c.tr(en, ar);
  String get asset => 'assets/dispatch/$nameKey.webp';
  String get nameKey => toString().split('.').last;
  int price(PathEstimate r) => ((9 + r.km * 3.1) * rate).ceil();
  String get model => [
    'Toyota Yaris',
    'Toyota Camry',
    'Mercedes E-Class',
    'Kia Carnival',
    'Hyundai IONIQ 5',
  ][index];
  String color(BuildContext c) => [
    c.tr('Yellow', 'أصفر'),
    c.tr('Silver blue', 'أزرق فضي'),
    c.tr('Black', 'أسود'),
    c.tr('Navy', 'كحلي'),
    c.tr('Mint', 'نعناعي'),
  ][index];
}

enum RideStage {
  planning,
  searching,
  assigned,
  approaching,
  arrived,
  riding,
  completed,
}

class Receipt {
  Receipt(
    this.from,
    this.to,
    this.car,
    this.time,
    this.amount,
    this.payment,
    this.cancelled,
    this.assigned,
    this.minutes,
    this.km, {
    this.rating = 0,
  });
  final Stop from, to;
  final Car car;
  final DateTime time;
  final int amount, minutes;
  final double km;
  final bool cancelled, assigned;
  final String payment;
  int rating;
  Map toJson() => {
    'from': from.toJson(),
    'to': to.toJson(),
    'car': car.index,
    'time': time.toIso8601String(),
    'fare': amount,
    'pay': payment,
    'cancel': cancelled,
    'driver': assigned,
    'minutes': minutes,
    'km': km,
    'rating': rating,
  };
  factory Receipt.fromJson(Map j) => Receipt(
    Stop.fromJson(j['from']),
    Stop.fromJson(j['to']),
    Car.values[j['car']],
    DateTime.parse(j['time']),
    j['fare'],
    j['pay'],
    j['cancel'],
    j['driver'],
    j['minutes'],
    j['km'],
    rating: j['rating'],
  );
}

String methodName(BuildContext c, String method) => method == 'cash'
    ? c.tr('Cash', 'نقداً')
    : c.tr('Demo card • 4242', 'بطاقة تجريبية • 4242');
String driverName(BuildContext c) => c.tr('Omar Haddad', 'عمر حداد');

class Journey extends ChangeNotifier {
  Journey({
    MapServices? provider,
    PositionService? location,
    VehicleFeed? vehicles,
  }) : fleet = vehicles ?? DemoFleet(),
       geo = location ?? DevicePosition() {
    const key = String.fromEnvironment('GEOAPIFY_KEY');
    maps = provider ?? (key.isEmpty ? offline : Geoapify(key));
  }
  final offline = StreetAtlas();
  late MapServices maps;
  final PositionService geo;
  final VehicleFeed fleet;
  Stop pickup = catalog.first;
  Stop? destination;
  LatLng? gps;
  Stop home = catalog[6], work = catalog[7];
  List<Stop> recent = [catalog[1], catalog[2]];
  List<Receipt> history = [];
  PathEstimate? path, approach;
  Car car = Car.economy;
  String payment = 'cash';
  bool alerts = true;
  RideStage stage = RideStage.planning;
  final messages = <String>[];
  final accounts = <String, (String, String)>{};
  double progress = 0;
  Timer? _clock;
  int _generation = 0;
  bool get active => stage != RideStage.planning;
  void fallback() {
    if (maps != offline) {
      maps = offline;
      notifyListeners();
    }
  }

  Future<T> withMaps<T>(Future<T> Function(MapServices) action) async {
    final provider = maps;
    try {
      return await action(provider);
    } catch (_) {
      if (provider == offline) rethrow;
      fallback();
      return action(offline);
    }
  }

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('taxigo.passenger.v1');
    if (raw == null) return;
    final j = jsonDecode(raw);
    home = Stop.fromJson(j['home']);
    work = Stop.fromJson(j['work']);
    payment = j['pay'];
    alerts = j['alerts'];
    history = [for (final h in j['history']) Receipt.fromJson(h)];
    recent = [for (final s in j['recent']) Stop.fromJson(s)];
    notifyListeners();
  }

  Future<void> save() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString(
      'taxigo.passenger.v1',
      jsonEncode({
        'home': home.toJson(),
        'work': work.toJson(),
        'pay': payment,
        'alerts': alerts,
        'recent': recent.map((s) => s.toJson()).toList(),
        'history': history.map((h) => h.toJson()).toList(),
      }),
    );
  }

  Future<bool> plan(Stop from, Stop to) async {
    final id = ++_generation;
    if (active || meters(from.point, to.point) < 18) return false;
    final result = await withMaps((p) => p.route(from.point, to.point));
    if (id != _generation || active) return false;
    pickup = from;
    destination = to;
    path = result;
    notifyListeners();
    return true;
  }

  void setPickup(Stop s) {
    _generation++;
    pickup = s;
    destination = null;
    path = null;
    notifyListeners();
  }

  void selectCar(Car c) {
    car = c;
    notifyListeners();
  }

  Future<void> book() async {
    if (path == null || active) return;
    final id = ++_generation;
    final start = LatLng(
      pickup.point.latitude + .003,
      pickup.point.longitude - .002,
    );
    final arrival = await withMaps((p) => p.route(start, pickup.point));
    if (id != _generation || active) return;
    approach = arrival;
    stage = RideStage.searching;
    progress = 0;
    messages.clear();
    recent = [
      destination!,
      ...recent.where((s) => s.point != destination!.point),
    ].take(6).toList();
    unawaited(save());
    _clock = Timer(const Duration(seconds: 5), () {
      if (stage == RideStage.searching) advance();
    });
  }

  void advance() {
    if (!active || stage == RideStage.completed) return;
    _clock?.cancel();
    stage = RideStage.values[stage.index + 1];
    progress = 0;
    if (stage == RideStage.approaching || stage == RideStage.riding) {
      _clock = Timer.periodic(const Duration(milliseconds: 300), (t) {
        progress = math.min(1, progress + .025);
        if (progress >= 1) {
          advance();
        } else {
          notifyListeners();
        }
      });
    }
    if (stage == RideStage.completed) _record(false);
    notifyListeners();
  }

  void _record(bool cancelled) {
    history.insert(
      0,
      Receipt(
        pickup,
        destination!,
        car,
        DateTime.now(),
        cancelled ? 0 : car.price(path!),
        payment,
        cancelled,
        stage.index >= RideStage.assigned.index,
        path!.minutes,
        path!.km,
      ),
    );
    unawaited(save());
  }

  void cancel() {
    if (!active || stage == RideStage.completed) return;
    _record(true);
    reset();
  }

  void reset() {
    _generation++;
    _clock?.cancel();
    stage = RideStage.planning;
    destination = null;
    path = null;
    approach = null;
    progress = 0;
    notifyListeners();
  }

  void rate(int stars) {
    if (stage != RideStage.completed) return;
    history.first.rating = stars;
    unawaited(save());
    reset();
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }
}

class RiderScope extends InheritedNotifier<Journey> {
  const RiderScope({super.key, required Journey journey, required super.child})
    : super(notifier: journey);
  static Journey of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<RiderScope>()!.notifier!;
}
