import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ledgerflow/main.dart';

void main() {
  testWidgets('LedgerFlowApp renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LedgerFlowApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
