import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import 'shop_order.dart';

class ShopOrders extends StatelessWidget {
  const ShopOrders({super.key});

  static const orders = [
    {'item': 'Linen Shirt', 'buyer': 'Amina K.', 'amount': 'Tsh 45.00', 'status': 'Placed', 'color': KanvaColors.warning},
    {'item': 'Kids Tee', 'buyer': 'Neema S.', 'amount': 'Tsh 18.00', 'status': 'Packing', 'color': KanvaColors.warning},
    {'item': 'Denim Jacket', 'buyer': 'John M.', 'amount': 'Tsh 85.00', 'status': 'On the way', 'color': KanvaColors.success},
    {'item': 'Canvas Bag', 'buyer': 'Amina K.', 'amount': 'Tsh 28.00', 'status': 'Delivered', 'color': KanvaColors.primary},
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Orders', showBack: false),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 88),
        children: [
          for (final o in orders) Padding(padding: const EdgeInsets.only(bottom: 10), child: shopOrderTile(context, o)),
        ],
      ),
    );
  }
}

Widget shopOrderTile(BuildContext context, Map<String, Object> o) => KCard(
  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopOrder(
    item: o['item'] as String,
    buyer: o['buyer'] as String,
    amount: o['amount'] as String,
    status: o['status'] as String,
  ))),
  child: Row(children: [
    Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: KanvaColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: const Icon(Icons.receipt_long_outlined, color: KanvaColors.primary),
    ),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(o['item'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
      Text('${o['buyer']} · ${o['amount']}', style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
    ])),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: (o['color'] as Color).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
      child: Text(o['status'] as String, style: TextStyle(color: o['color'] as Color, fontSize: 12, fontWeight: FontWeight.bold)),
    ),
  ]),
);
