import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puthu_lanang_flutter/models/menu_item.dart';
import 'package:puthu_lanang_flutter/state/app_state.dart';
import 'package:puthu_lanang_flutter/widgets/menu_card.dart';

void main() {
  testWidgets('MenuCard shows category, stock, price and opens details',
      (tester) async {
    final state = AppState();
    const item = MenuItem(
      id: 'menu-1',
      name: 'Puthu Bambu',
      category: 'pusaka',
      description: 'Puthu kukus dengan kelapa gurih.',
      image: '/images/puthu_bambu.png',
      price: 12000,
      stock: 5,
      rating: 4.9,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: MenuCard(item: item, state: state),
        ),
      ),
    );

    expect(find.text('Puthu Bambu'), findsOneWidget);
    expect(find.text('pusaka'), findsOneWidget);
    expect(find.text('Tersedia'), findsOneWidget);
    expect(find.text('Rp 12.000'), findsOneWidget);

    await tester.tap(find.byType(MenuCard));
    await tester.pumpAndSettle();

    expect(find.text('Tambah ke Keranjang'), findsOneWidget);
  });
}
