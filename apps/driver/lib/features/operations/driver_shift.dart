import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ShiftStatus { offline, available, accepted, pickedUp }

enum DemoRequest {
  waterfront(
    'Garden District',
    'حي الحدائق',
    'The Waterfront',
    'الواجهة المائية',
    32,
  ),
  museum('Union Station', 'محطة الاتحاد', 'City Museum', 'متحف المدينة', 38);

  const DemoRequest(
    this.pickup,
    this.pickupAr,
    this.destination,
    this.destinationAr,
    this.fare,
  );
  final String pickup, pickupAr, destination, destinationAr;
  final int fare;

  DemoRequest get next => this == waterfront ? museum : waterfront;
}

class DriverShift {
  const DriverShift({
    this.status = ShiftStatus.offline,
    this.request = DemoRequest.waterfront,
    this.trips = const [],
  });

  final ShiftStatus status;
  final DemoRequest request;
  final List<DemoRequest> trips;

  int get earnings => trips.fold(0, (total, ride) => total + ride.fare);
}

class ShiftController extends Notifier<DriverShift> {
  @override
  DriverShift build() => const DriverShift();

  void toggle() {
    if (state.status == ShiftStatus.offline) {
      _update(ShiftStatus.available);
    } else if (state.status == ShiftStatus.available) {
      _update(ShiftStatus.offline);
    }
  }

  void decline() {
    if (state.status == ShiftStatus.available) {
      state = DriverShift(
        status: state.status,
        request: state.request.next,
        trips: state.trips,
      );
    }
  }

  void accept() {
    if (state.status == ShiftStatus.available) _update(ShiftStatus.accepted);
  }

  void startTrip() {
    if (state.status == ShiftStatus.accepted) _update(ShiftStatus.pickedUp);
  }

  void completeTrip() {
    if (state.status != ShiftStatus.pickedUp) return;
    state = DriverShift(
      status: ShiftStatus.available,
      request: state.request.next,
      trips: [state.request, ...state.trips],
    );
  }

  void _update(ShiftStatus status) {
    state = DriverShift(
      status: status,
      request: state.request,
      trips: state.trips,
    );
  }
}

final shiftProvider = NotifierProvider<ShiftController, DriverShift>(
  ShiftController.new,
);
