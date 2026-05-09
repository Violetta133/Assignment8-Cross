import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:release_ready_flutter_app/data/mock_data.dart';
import 'package:release_ready_flutter_app/firebase/firebase_bootstrap.dart';
import 'package:release_ready_flutter_app/providers.dart';
import 'package:release_ready_flutter_app/screens/detail_page.dart';

Widget _buildWrappedWidget(Widget child) {
  return ProviderScope(
    overrides: [
      firebaseBootstrapProvider.overrideWithValue(
        const FirebaseBootstrapResult(
          isInitialized: false,
          message: 'Firebase is disabled in widget tests.',
        ),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  group('DetailPage', () {
    // Checking whether text appears on screen.
    testWidgets('shows the initial price and volume on screen', (tester) async {
      final item = kAllMenu.first;

      await tester.pumpWidget(_buildWrappedWidget(DetailPage(item: item)));

      expect(find.text('₸900'), findsOneWidget);
      expect(find.text('300 ml'), findsOneWidget);
    });

    // Testing whether tapping a button changes text.
    testWidgets('changes price and volume when Large is selected',
        (tester) async {
      final item = kAllMenu.first;

      await tester.pumpWidget(_buildWrappedWidget(DetailPage(item: item)));

      await tester.scrollUntilVisible(
        find.text('Large'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();

      expect(find.text('₸1050'), findsOneWidget);
      expect(find.text('400 ml'), findsOneWidget);
    });

    // Tapping a button.
    testWidgets('taps the Large size option', (tester) async {
      final item = kAllMenu.first;

      await tester.pumpWidget(_buildWrappedWidget(DetailPage(item: item)));

      await tester.scrollUntilVisible(
        find.text('Large'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();

      expect(find.text('Large'), findsOneWidget);
    });
  });
}
