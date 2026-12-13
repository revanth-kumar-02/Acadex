import 'package:acadex/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AcadexApp renders HomeScreen and navigates across tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: AcadexApp()));
    await tester.pumpAndSettle();

    expect(find.text('Acadex'), findsOneWidget);
    expect(find.text('Acadex Foundation'), findsOneWidget);

    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.text('Open Assignment Details'), findsOneWidget);

    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('Open Note Details'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications Center'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Open Settings'), findsOneWidget);
  });
}
