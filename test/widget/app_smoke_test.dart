import 'package:acadex/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
    expect(find.text('02 unread'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Academic information'), findsOneWidget);
  });
}
