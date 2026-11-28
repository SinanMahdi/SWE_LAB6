import 'package:flutter_test/flutter_test.dart';

import 'package:healthfinder/main.dart';

void main() {
  testWidgets('start screen offers doctor and hospital search', (tester) async {
    await tester.pumpWidget(const HealthFinderApp());

    expect(find.text('Welcome to HealthFinder'), findsOneWidget);
    expect(find.text('Look for Doctor'), findsOneWidget);
    expect(find.text('Look for Hospital'), findsOneWidget);
  });
}
