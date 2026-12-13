import 'package:acadex/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AcadexApp renders temporary HomeScreen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AcadexApp()));
    await tester.pumpAndSettle();

    expect(find.text('Acadex'), findsOneWidget);
    expect(find.text('Acadex Foundation'), findsOneWidget);
  });
}
