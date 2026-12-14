import 'package:e_commerce_project/app/startup/app_variant.dart';
import 'package:e_commerce_project/app/startup/launch_firebase_app.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Firebase retries only on request in both apps', (tester) async {
    for (final variant in AppVariant.values) {
      var attempts = 0;
      await launchFirebaseApp(
        variant,
        options: () {
          attempts++;
          throw StateError('Unavailable configuration');
        },
        buildApp: (_, _) => throw StateError('Unexpected launch'),
      );
      await tester.pumpAndSettle();
      expect(attempts, 1);
      expect(
        find.text(
          'ArenaPass ${variant.label} could not initialize cloud services. '
          'Check your connection and retry.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text('Retry'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
