import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taxigo/features/passenger/journey.dart';
import 'package:taxigo/features/passenger/mobility.dart';
import 'package:taxigo/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'simultaneous provider failures retry on the offline provider',
    () async {
      final operator = Geoapify('unit-test');
      final journey = Journey(provider: operator);
      addTearDown(journey.dispose);
      final results = await Future.wait(
        List.generate(
          2,
          (_) => journey.withMaps((maps) async {
            if (identical(maps, operator)) throw StateError('unavailable');
            return maps.search('marina', 'en');
          }),
        ),
      );
      expect(results.every((r) => r.contains(catalog[1])), isTrue);
      expect(journey.maps, same(journey.offline));
    },
  );
  test(
    'offline graph routes between pins and searches both languages',
    () async {
      final atlas = StreetAtlas(), a = catalog.first, b = catalog[1];
      final route = await atlas.route(a.point, b.point);
      expect(route.points.first, a.point);
      expect(route.points.last, b.point);
      expect(route.points.length, greaterThan(3));
      expect(route.km, greaterThan(0));
      expect(meters(route.at(.5), a.point), greaterThan(0));
      expect(await atlas.search('الميناء', 'ar'), contains(b));
      expect(await atlas.search('marina', 'en'), contains(b));
    },
  );
  test(
    'completed and cancelled rides retain their distinct charges and rating',
    () async {
      final j = Journey();
      addTearDown(j.dispose);
      expect(await j.plan(catalog[0], catalog[0]), isFalse);
      expect(await j.plan(catalog[0], catalog[1]), isTrue);
      j.selectCar(Car.comfort);
      await j.book();
      expect(j.stage, RideStage.searching);
      for (final stage in RideStage.values.skip(2)) {
        j.advance();
        expect(j.stage, stage);
      }
      j.rate(4);
      expect(j.history.single.rating, 4);
      await j.plan(catalog[0], catalog[2]);
      await j.book();
      j.cancel();
      await j.save();
      final restored = Journey();
      addTearDown(restored.dispose);
      await restored.restore();
      expect(restored.history.length, 2);
      expect(restored.history.first.cancelled, isTrue);
      expect(restored.history.first.amount, 0);
      expect(restored.history.last.amount, greaterThan(0));
      expect(restored.history.last.car, Car.comfort);
    },
  );
  testWidgets('360px home exposes search, pickup and Arabic navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ProviderScope(child: PassengerApp()));
    await tester.pumpAndSettle();
    expect(find.text('Where to?').hitTestable(), findsOneWidget);
    expect(find.text('Palm Square').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Where to?'));
    await tester.pumpAndSettle();
    expect(find.text('Choose on map'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('اللغة'))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'guest can create a demo session through the account entry point',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ProviderScope(child: PassengerApp()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create demo account'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email'), findsOneWidget);
      final fields = find.byType(TextFormField);
      for (final (i, s) in [
        'Sample Rider',
        'rider@example.com',
        'demo-only-123',
      ].indexed) {
        await tester.enterText(fields.at(i), s);
      }
      await tester.tap(find.text('Create demo account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      expect(find.text('Sample Rider'), findsOneWidget);
    },
  );
}
