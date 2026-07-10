import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vytaria/main.dart';

void main() {
  testWidgets('App boots and shows a loading state', (WidgetTester tester) async {
    await tester.pumpWidget(const VytariaApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
