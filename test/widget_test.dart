import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_club/screens/onboarding_screen.dart';

void main() {
  testWidgets('Redmi 7 Preview', (WidgetTester tester) async {
    // Set the logical size of the screen to match Redmi 7 (360x760 approx)
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: OnboardingScreen(),
      ),
    );

    // Let the animations run for a split second so the elements pop in
    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(OnboardingScreen),
      matchesGoldenFile('redmi7_preview.png'),
    );
  });
}
