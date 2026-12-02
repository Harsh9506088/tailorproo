import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailorproo/Core/Theme/tp_theme.dart';
import 'package:tailorproo/Core/UI/garment_glyph.dart';
import 'package:tailorproo/Core/UI/tp_widgets.dart';

Widget _host(Widget child) => MaterialApp(theme: TpTheme.light(), home: Scaffold(body: child));

void main() {
  testWidgets('an order token shows its number', (tester) async {
    await tester.pumpWidget(_host(const Center(child: OrderToken(42))));
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('grouped facts show each label and value', (tester) async {
    await tester.pumpWidget(_host(const GroupedRows(children: [
      FactRow(label: 'Delivery', value: '9 Dec'),
      FactRow(label: 'Priority', value: 'Urgent'),
    ])));
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  test('garment names map to their drawings', () {
    expect(garmentShapeFor('Shirt'), GarmentShape.shirt);
    expect(garmentShapeFor('kurta'), GarmentShape.kurta);
    expect(garmentShapeFor('Pant'), GarmentShape.trouser);
    expect(garmentShapeFor('Sherwani-ish thing'), isA<GarmentShape>());
  });

  testWidgets('a garment glyph paints at the size asked for', (tester) async {
    await tester.pumpWidget(_host(const Center(child: GarmentGlyph('Shirt', size: 32))));
    expect(tester.getSize(find.byType(GarmentGlyph)), const Size(32, 32));
  });
}
