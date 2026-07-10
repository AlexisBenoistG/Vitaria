import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sortir/main.dart';

void main() {
  testWidgets('App boots and shows a loading state', (WidgetTester tester) async {
    await tester.pumpWidget(const SortirApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
