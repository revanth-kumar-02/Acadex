import 'package:acadex/features/home/viewmodel/home_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HomeViewModel initializes with expected Phase 1 state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final state = container.read(homeViewModelProvider);

    expect(state.title, 'Acadex Foundation');
    expect(
      state.subtitle,
      'Phase 1: Riverpod, go_router, and Material 3 are wired up.',
    );
  });
}
