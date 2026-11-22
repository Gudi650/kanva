import 'package:flutter/material.dart';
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
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Order'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          KCard(
            child: Column(children: [
              for (var i = 0; i < _stages.length; i++)
                _step(_stages[i].$2, _stages[i].$3, done: i <= step, last: i == _stages.length - 1, line: i < step),
            ]),
          ),
          const SizedBox(height: 12),
          KCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _line('Shop', orderShopName(order)),
              _line('Order', id.length > 8 ? id.substring(0, 8) : id),
              _line('Date', orderDate(order['created_at'])),
              _line('Status', orderStageLabel(status)),
              _line('Address', '${order['address'] ?? ''}'),
              _line('Total', orderTsh(order['total'])),
            ]),
          ),
          const SizedBox(height: 12),
          const Text('Items', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
          const SizedBox(height: 12),
          ...items.map((row) {
            final item = row is Map ? row : const {};
            final price = double.tryParse('${item['price']}') ?? 0;
            final qty = int.tryParse('${item['qty']}') ?? 1;
            final extra = [
              if ('${item['size'] ?? ''}'.isNotEmpty) 'Size ${item['size']}',
              if ('${item['color'] ?? ''}'.isNotEmpty) '${item['color']}',
            ].join(' · ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: KCard(
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${item['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
                    Text('Qty $qty${extra.isEmpty ? '' : ' · $extra'}', style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
                  ])),
                  Text(orderTsh(price * qty), style: const TextStyle(color: KanvaColors.textDark)),
                ]),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _step(String label, IconData icon, {required bool done, required bool last, required bool line}) {
    final color = done ? KanvaColors.primary : KanvaColors.divider;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: done ? KanvaColors.primary : KanvaColors.divider, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: done ? KanvaColors.cream : KanvaColors.textLight),
        ),
        if (!last) Container(width: 2, height: 22, color: line ? KanvaColors.primary : KanvaColors.divider),
      ]),
      const SizedBox(width: 12),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(label, style: TextStyle(fontSize: 14, fontWeight: done ? FontWeight.w600 : FontWeight.w400, color: color == KanvaColors.divider ? KanvaColors.textLight : KanvaColors.textDark)),
      ),
    ]);
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 72, child: Text(label, style: const TextStyle(fontSize: 13, color: KanvaColors.textLight))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: KanvaColors.textDark))),
    ]),
  );
}
