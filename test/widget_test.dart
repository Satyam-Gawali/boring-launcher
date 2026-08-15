/// Smoke test for the Boring Launcher app.
///
/// Verifies the app starts and displays the placeholder home screen.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:launcher/app.dart';


void main() {
  testWidgets('App renders home screen placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: BoringLauncherApp(),
      ),
    );

    // Allow the router to settle.
    await tester.pumpAndSettle();

    // The home screen shows the app name.
    expect(find.text('Boring Launcher'), findsOneWidget);
  });
}
