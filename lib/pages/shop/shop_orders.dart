import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/shop_service.dart';
import '../../widgets/skeleton.dart';
import '../order_details.dart';
import 'shop_order.dart';

class ShopOrders extends StatefulWidget {
  const ShopOrders({super.key});

  @override
  State<ShopOrders> createState() => _ShopOrdersState();
}

class _ShopOrdersState extends State<ShopOrders> {
  List<Map<String, dynamic>> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await ShopService().orders();
      if (mounted) setState(() { _orders = rows; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, Object> _tile(Map<String, dynamic> o) {
    final status = '${o['status'] ?? 'pending'}';
    final items = o['order_items'];
    final item = items is List && items.isNotEmpty && items.first is Map ? '${items.first['name'] ?? 'Order'}' : 'Order';
    final profile = o['profiles'];
    return {
      'item': item,
      'buyer': profile is Map ? '${profile['full_name'] ?? ''}' : '',
      'amount': orderTsh(o['total']),
      'status': orderStageLabel(status),
      'color': orderStageColor(status),
    };
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Orders', showBack: false),
      body: _loading
          ? ListView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 88),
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
          : _orders.isEmpty
              ? const Center(child: Text('No orders yet', style: TextStyle(fontSize: 13, color: KanvaColors.textLight)))
              : ListView(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 88),
                  children: [
                    for (final o in _orders) Padding(padding: const EdgeInsets.only(bottom: 10), child: shopOrderTile(context, _tile(o))),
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
