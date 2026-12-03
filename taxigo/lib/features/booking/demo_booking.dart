import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DemoPlace {
  gardens(
    'Garden District',
    'حي الحدائق',
    'Central Avenue',
    'الجادة المركزية',
    0,
  ),
  station('Union Station', 'محطة الاتحاد', 'Station Plaza', 'ساحة المحطة', 5),
  waterfront(
    'The Waterfront',
    'الواجهة المائية',
    'Marina Walk',
    'ممشى المرسى',
    8,
  ),
  museum('City Museum', 'متحف المدينة', 'Culture Quarter', 'الحي الثقافي', 12);

  const DemoPlace(
    this.en,
    this.ar,
    this.detailEn,
    this.detailAr,
    this.position,
  );
  final String en, ar, detailEn, detailAr;
  final int position;
}

enum VehicleTier {
  go('TaxiGo', 1),
  comfort('Comfort', 1.4),
  xl('XL', 1.8);

  const VehicleTier(this.label, this.multiplier);
  final String label;
  final double multiplier;
}

class DemoRide {
  const DemoRide(this.pickup, this.destination, this.tier);

  final DemoPlace pickup;
  final DemoPlace destination;
  final VehicleTier tier;

  int get distance => (pickup.position - destination.position).abs();
  int get minutes => 4 + distance * 2;
  int get fare => ((8 + distance * 3) * tier.multiplier).round();
}

class DemoRideLog extends Notifier<List<DemoRide>> {
  @override
  List<DemoRide> build() => const [];

  void add(DemoRide ride) => state = [ride, ...state];
}

final demoRidesProvider = NotifierProvider<DemoRideLog, List<DemoRide>>(
  DemoRideLog.new,
);
