import 'package:acadex/app/app.dart';
import 'package:acadex/core/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('AcadexApp renders HomeScreen and navigates across tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: AcadexApp()));
    await tester.pumpAndSettle();

    expect(find.text('Class'), findsOneWidget);
    expect(find.text('Good morning!'), findsOneWidget);

    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.text('All coursework'), findsOneWidget);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Featured upload'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('02 unread'), findsNothing);
    expect(find.text('You are all caught up'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Academic information'), findsOneWidget);
  });

  testWidgets('ThemeModeNotifier switches theme mode cleanly', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.light);
    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.dark);
    expect(container.read(themeModeProvider), ThemeMode.dark);
  });
}
