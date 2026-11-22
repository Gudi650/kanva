import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class ShopProducts extends StatelessWidget {
  const ShopProducts({super.key});

  static const _items = [
    {'name': 'Linen Shirt', 'price': 'Tsh 19.99', 'stock': '12'},
    {'name': 'Denim Jacket', 'price': 'Tsh 45.00', 'stock': '4'},
    {'name': 'Kids Tee', 'price': 'Tsh 12.00', 'stock': '0'},
    {'name': 'Canvas Bag', 'price': 'Tsh 28.00', 'stock': '7'},
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Products', showBack: false),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 88),
        children: [
          for (final p in _items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: KCard(child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: const BoxDecoration(color: KanvaColors.cream, shape: BoxShape.circle),
                  child: const Icon(Icons.checkroom_outlined, color: KanvaColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['name']!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
                  Text(p['price']!, style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
                ])),
                Text(
                  '${p['stock']} in stock',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: p['stock'] == '0' ? KanvaColors.error : KanvaColors.primary,
                  ),
                ),
              ])),
            ),
        ],
      ),
    );
  }
}
