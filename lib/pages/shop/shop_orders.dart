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
                  padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 88),
                  children: [
                    for (final o in _orders) Padding(padding: const EdgeInsets.only(bottom: 10), child: shopOrderTile(context, o, onChanged: _load)),
                  ],
                ),
            ),
    );
  }
}

Widget shopOrderTile(BuildContext context, Map<String, dynamic> o, {VoidCallback? onChanged}) {
  final status = '${o['status'] ?? 'pending'}';
  final items = o['order_items'];
  final item = items is List && items.isNotEmpty && items.first is Map ? '${items.first['name'] ?? 'Order'}' : 'Order';
  final profile = o['profiles'];
  final buyer = profile is Map ? '${profile['full_name'] ?? ''}' : '';
  final color = orderStageColor(status);
  return KCard(
  onTap: () async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => ShopOrder(order: o)));
    onChanged?.call();
  },
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [
      Expanded(child: Text(item, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 15, color: KanvaColors.textDark))),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
        child: Text(orderStageLabel(status), style: GoogleFonts.inknutAntiqua(fontSize: 11, color: color)),
      ),
    ]),
    const SizedBox(height: 10),
    Row(children: [
      const Icon(Icons.person_outline, size: 16, color: KanvaColors.textLight),
      const SizedBox(width: 6),
      Expanded(child: Text(buyer, style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textMid))),
      Text(orderTsh(o['total']), style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.primary)),
    ]),
  ]),
  );
}
