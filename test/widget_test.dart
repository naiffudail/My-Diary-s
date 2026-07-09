import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:diaryapp/main.dart';

void main() {
  testWidgets('shows the diary app screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(appLockEnabled: false));

    expect(find.text("Awie's Diary"), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
