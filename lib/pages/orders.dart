import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../services/order_service.dart';
import '../widgets/skeleton.dart';
import 'order_details.dart';

class Orders extends StatefulWidget {
  const Orders({super.key});

  @override
  State<Orders> createState() => _OrdersState();
}

class _OrdersState extends State<Orders> {
  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await OrderService().getMyOrders();
      if (mounted) setState(() { _orders = rows; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Orders'),
      body: _loading
          ? ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                KCard(
                  padding: EdgeInsets.zero,
                  child: Column(children: [
                    for (var i = 0; i < 4; i++) ...[
                      const ListTile(
                        leading: CircleAvatar(radius: 11, backgroundColor: KanvaColors.divider),
                        title: Align(alignment: Alignment.centerLeft, child: SkeletonBar(width: 150, height: 14)),
                      ),
                      if (i < 3) const Divider(height: 1, color: KanvaColors.divider),
                    ],
                  ]),
                ),
              ],
            )
          : RefreshIndicator(
              color: KanvaColors.primary,
              onRefresh: _load,
              child: _orders.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [SizedBox(height: 320, child: Center(child: Text('No orders yet', style: TextStyle(fontSize: 13, color: KanvaColors.textLight))))],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    for (final o in _orders)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _tile(context, o),
                      ),
                  ],
                ),
            ),
    );
  }

  Widget _tile(BuildContext context, Map<String, dynamic> o) {
    final status = '${o['status'] ?? 'pending'}';
    final color = orderStageColor(status);
    return KCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => OrderDetails(order: o),
      )),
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
          Text(orderShopName(o), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
          Text('${orderDate(o['created_at'])} · ${orderTsh(o['total'])}', style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
          child: Text(orderStageLabel(status), style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
      ]),
    );
  }
}
