import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taxigo/main.dart';

void main() {
  testWidgets(
    'a demo request reaches trip history and the UI switches to RTL',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1240, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const ProviderScope(child: PassengerApp()));
      await tester.pumpAndSettle();
      expect(find.text('Where to?'), findsOneWidget);

      await tester.tap(find.text('Union Station'));
      await tester.pumpAndSettle();
      expect(find.text('AED 23'), findsOneWidget);
      await tester.tap(find.text('Comfort'));
      await tester.pumpAndSettle();
      expect(find.text('AED 32'), findsOneWidget);

      await tester.tap(find.text('Request demo ride'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm demo ride'));
      await tester.pumpAndSettle();
      expect(find.text('Your trips'), findsOneWidget);
      expect(find.text('Union Station'), findsOneWidget);

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      final title = find.text('رحلاتك');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
    },
  );

  testWidgets('signup validates sample fields and opens a local demo session', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1240, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ProviderScope(child: PassengerApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create demo account'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid example email.'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sample Rider');
    await tester.enterText(fields.at(1), 'rider@example.com');
    await tester.enterText(fields.at(2), 'demo-only-123');
    await tester.tap(find.text('Create demo account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Rider'), findsOneWidget);
    await tester.tap(find.text('End demo session'));
    await tester.pumpAndSettle();
    expect(find.text('You’re exploring as a guest'), findsOneWidget);
  });
}
