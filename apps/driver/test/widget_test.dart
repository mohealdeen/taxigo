import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taxigo_driver/features/operations/driver_shift.dart';
import 'package:taxigo_driver/main.dart';

void main() {
  test('out-of-order completion cannot add a trip or inflate earnings', () {
    final state = ProviderContainer();
    addTearDown(state.dispose);
    final controller = state.read(shiftProvider.notifier);
    controller.completeTrip();
    controller.toggle();
    controller.accept();
    controller.completeTrip();
    expect(state.read(shiftProvider).earnings, 0);
    controller.startTrip();
    controller.completeTrip();
    controller.completeTrip();
    expect(state.read(shiftProvider).earnings, 32);
  });

  testWidgets('a demo shift completes an accepted trip and shows activity', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1240, 960));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: DriverApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go online'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    expect(find.text('City Museum'), findsOneWidget);
    await tester.tap(find.text('Accept request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete trip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Simulated earnings · AED 38'), findsOneWidget);
  });
}
