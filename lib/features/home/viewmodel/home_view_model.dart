import 'package:acadex/features/home/model/home_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ViewModel for the temporary Home screen.
class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    return const HomeState(
      title: 'Acadex Foundation',
      subtitle: 'Phase 1: Riverpod, go_router, and Material 3 are wired up.',
    );
  }
}

final homeViewModelProvider = NotifierProvider<HomeViewModel, HomeState>(
  HomeViewModel.new,
);
