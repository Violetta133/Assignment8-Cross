import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

class MainScreenState {
  const MainScreenState({
    this.selectedIndex = 0,
  });

  final int selectedIndex;

  MainScreenState copyWith({
    int? selectedIndex,
  }) {
    return MainScreenState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }
}

class BottomNavigationNotifier extends Notifier<MainScreenState> {
  static const _selectedTabKey = 'selected_tab_index';

  @override
  MainScreenState build() {
    final prefs = ref.read(sharedPrefsProvider);
    return MainScreenState(
      selectedIndex: prefs.getInt(_selectedTabKey) ?? 0,
    );
  }

  Future<void> updateSelectedIndex(int index) async {
    state = state.copyWith(selectedIndex: index);
    final prefs = ref.read(sharedPrefsProvider);
    await prefs.setInt(_selectedTabKey, index);
  }
}
