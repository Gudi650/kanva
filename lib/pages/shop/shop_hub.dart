import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import 'shop_order.dart';

class ShopHub extends StatelessWidget {
  const ShopHub({super.key});

  static const _orders = [
    {'item': 'Linen Shirt', 'buyer': 'Amina K.', 'amount': 'Tsh 45.00', 'status': 'Placed', 'color': KanvaColors.warning},
    {'item': 'Kids Tee', 'buyer': 'Neema S.', 'amount': 'Tsh 18.00', 'status': 'Packing', 'color': KanvaColors.warning},
    {'item': 'Denim Jacket', 'buyer': 'John M.', 'amount': 'Tsh 85.00', 'status': 'On the way', 'color': KanvaColors.success},
    {'item': 'Canvas Bag', 'buyer': 'Amina K.', 'amount': 'Tsh 28.00', 'status': 'Delivered', 'color': KanvaColors.primary},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'My Shop'),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              decoration: const BoxDecoration(
                color: KanvaColors.primary,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: const Column(children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: KanvaColors.cream,
                  child: Icon(Icons.storefront, size: 36, color: KanvaColors.primary),
                ),
                SizedBox(height: 12),
                Text('Kanva Studio', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Dar es Salaam', style: TextStyle(color: Colors.white70, fontSize: 13)),
                SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Stat(label: 'Orders', value: '4'),
                  SizedBox(width: 28),
                  _Stat(label: 'Revenue', value: '176'),
                  SizedBox(width: 28),
                  _Stat(label: 'Products', value: '9'),
                ]),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Orders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
                const SizedBox(height: 12),
                ..._orders.map((o) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: KCard(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ShopOrder(
                      item: o['item'] as String,
                      buyer: o['buyer'] as String,
                      amount: o['amount'] as String,
                      status: o['status'] as String,
                    ))),
                    child: Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: KanvaColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.receipt_long_outlined, color: KanvaColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o['item'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
                        Text('${o['buyer']} · ${o['amount']}', style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (o['color'] as Color).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(o['status'] as String, style: TextStyle(color: o['color'] as Color, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ),
                )),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]);
}
