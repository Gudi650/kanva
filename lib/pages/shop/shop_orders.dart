import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Text(o['item'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 15, color: KanvaColors.textDark))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: (o['color'] as Color).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Text(o['status'] as String, style: GoogleFonts.inknutAntiqua(fontSize: 11, color: o['color'] as Color)),
      ),
    ]),
    const SizedBox(height: 10),
    Row(children: [
      const Icon(Icons.person_outline, size: 16, color: KanvaColors.textLight),
      const SizedBox(width: 6),
      Expanded(child: Text(o['buyer'] as String, style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textMid))),
      Text(o['amount'] as String, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.primary)),
    ]),
  ]),
);
