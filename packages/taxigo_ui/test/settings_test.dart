import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taxigo_ui/taxigo_ui.dart';

void main() {
  test('shared settings toggle language and appearance', () {
    final state = ProviderContainer();
    addTearDown(state.dispose);
    state.read(taxiLocaleProvider.notifier).toggle();
    expect(state.read(taxiLocaleProvider), const Locale('ar'));
    state.read(taxiLocaleProvider.notifier).toggle();
    expect(state.read(taxiLocaleProvider), const Locale('en'));
    state.read(taxiThemeProvider.notifier).toggle(Brightness.light);
    expect(state.read(taxiThemeProvider), ThemeMode.dark);
    state.read(taxiThemeProvider.notifier).toggle(Brightness.dark);
    expect(state.read(taxiThemeProvider), ThemeMode.light);
  });
}
