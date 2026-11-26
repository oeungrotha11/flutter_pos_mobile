import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_mobile/screens/cart_screen.dart';

void main() {
  testWidgets('cart delayed animation does not update after disposal', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CartScreen()));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
  });
}
