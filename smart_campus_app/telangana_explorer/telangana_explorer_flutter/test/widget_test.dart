// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:telangana_explorer/data/telangana_data.dart';
import 'package:telangana_explorer/main.dart';

void main() {
  test('Telangana districts list contains all 33 unique districts', () {
    expect(districts.length, 33);
    expect(districts.toSet().length, 33);
  });

  testWidgets('SectionTitle renders heading text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SectionTitle(title: 'Telangana Explorer'),
        ),
      ),
    );
    expect(find.text('Telangana Explorer'), findsOneWidget);
  });
}
