import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';

const _stages = [
  ('pending', 'Placed', Icons.receipt_long_outlined),
  ('packing', 'Packing', Icons.inventory_2_outlined),
  ('shipped', 'On the way', Icons.local_shipping_outlined),
  ('delivered', 'Delivered', Icons.home_outlined),
];

int orderStageIndex(String status) {
  if (status == 'packing') return 1;
  if (status == 'shipped' || status == 'on_the_way') return 2;
  if (status == 'delivered') return 3;
  return 0;
}

String orderStageLabel(String status) => _stages[orderStageIndex(status)].$2;

Color orderStageColor(String status) {
  switch (orderStageIndex(status)) {
    case 1:
      return KanvaColors.warning;
    case 2:
      return KanvaColors.success;
    case 3:
      return KanvaColors.primary;
    default:
      return KanvaColors.warning;
  }
}

String orderShopName(Map order) {
  final shops = order['shops'];
  if (shops is Map && shops['name'] != null) return '${shops['name']}';
  return 'Order';
}

String orderDate(dynamic raw) {
  final d = DateTime.tryParse('$raw')?.toLocal();
  if (d == null) return '';
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  return '${d.day} ${m[d.month - 1]} ${d.year}';
}

String orderTsh(dynamic v) {
  final n = double.tryParse('$v');
  return n == null ? '' : 'Tsh ${n.toStringAsFixed(2)}';
}

class OrderDetails extends StatelessWidget {
  final Map<String, dynamic> order;
  const OrderDetails({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final raw = order['order_items'];
    final items = raw is List ? raw : const [];
    final status = '${order['status'] ?? 'pending'}';
    final step = orderStageIndex(status);
    final id = '${order['id'] ?? ''}';
    final shortId = id.length > 8 ? id.substring(0, 8) : id;
    final color = orderStageColor(status);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Order'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
        children: [
          KCard(
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(color: KanvaColors.cream, shape: BoxShape.circle),
                child: const Icon(Icons.storefront_outlined, color: KanvaColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(orderShopName(order), maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
                Text('${orderDate(order['created_at'])} · #$shortId', style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Text(orderStageLabel(status), style: GoogleFonts.inknutAntiqua(fontSize: 11, color: color)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          KCard(
            child: Row(children: [
              for (var i = 0; i < _stages.length; i++)
                Expanded(child: _step(_stages[i].$2, _stages[i].$3, i, step)),
            ]),
          ),
          const SizedBox(height: 12),
          KCard(
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(color: KanvaColors.cream, shape: BoxShape.circle),
                child: const Icon(Icons.location_on_outlined, color: KanvaColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Delivery', style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
                Text('${order['address'] ?? ''}', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
              ])),
            ]),
          ),
          const SizedBox(height: 12),
          KCard(
            child: Column(children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 16, color: KanvaColors.divider),
                _item(items[i] is Map ? items[i] as Map : const {}),
              ],
              const Divider(height: 20, color: KanvaColors.divider),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Total', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
                Text(orderTsh(order['total']), style: GoogleFonts.inknutAntiqua(fontSize: 16, color: KanvaColors.primary)),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _step(String label, IconData icon, int index, int step) {
    final done = index <= step;
    return Column(children: [
      Row(children: [
        Expanded(child: Container(height: 2, color: index == 0 ? Colors.transparent : (index <= step ? KanvaColors.primary : KanvaColors.divider))),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: done ? KanvaColors.primary : KanvaColors.inputBg, shape: BoxShape.circle),
          child: Icon(icon, size: 15, color: done ? KanvaColors.cream : KanvaColors.textLight),
        ),
        Expanded(child: Container(height: 2, color: index == _stages.length - 1 ? Colors.transparent : (index < step ? KanvaColors.primary : KanvaColors.divider))),
      ]),
      const SizedBox(height: 6),
      Text(label, textAlign: TextAlign.center, maxLines: 2, style: GoogleFonts.inknutAntiqua(fontSize: 9, color: done ? KanvaColors.textDark : KanvaColors.textLight)),
    ]);
  }

  Widget _item(Map item) {
    final price = double.tryParse('${item['price']}') ?? 0;
    final qty = int.tryParse('${item['qty']}') ?? 1;
    final extra = [
      if ('${item['size'] ?? ''}'.isNotEmpty) 'Size ${item['size']}',
      if ('${item['color'] ?? ''}'.isNotEmpty) '${item['color']}',
    ].join(' · ');
    return Row(children: [
      Container(
        width: 36, height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: KanvaColors.cream, borderRadius: BorderRadius.circular(10)),
        child: Text('$qty', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.primary)),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${item['name'] ?? ''}', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textDark)),
        if (extra.isNotEmpty) Text(extra, style: GoogleFonts.inknutAntiqua(fontSize: 11, color: KanvaColors.textLight)),
      ])),
      Text(orderTsh(price * qty), style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textDark)),
    ]);
  }
}
