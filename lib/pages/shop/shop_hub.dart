import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import '../../services/shop_service.dart';
import '../../widgets/skeleton.dart';
import '../order_details.dart';
import 'shop_orders.dart';

class ShopHub extends StatefulWidget {
  const ShopHub({super.key});

  @override
  State<ShopHub> createState() => _ShopHubState();
}

class _ShopHubState extends State<ShopHub> {
  Map<String, dynamic> _home = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final home = await ShopService().home();
      if (mounted) setState(() { _home = home; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final shop = (_home['shop'] as Map?) ?? {};
    final waiting = (_home['waiting'] as List?) ?? const [];
    final revenue = (_home['revenue'] as num?)?.toStringAsFixed(0) ?? '0';
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'My Shop'),
      body: ListView(
        padding: EdgeInsets.only(bottom: bottom + 88),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
            decoration: const BoxDecoration(
              color: KanvaColors.primary,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
            ),
            child: Column(children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: KanvaColors.cream,
                child: Icon(Icons.storefront, size: 30, color: KanvaColors.primary),
              ),
              const SizedBox(height: 10),
              if (_loading) ...[
                const SkeletonBar(width: 160, height: 18, color: KanvaColors.cream),
                const SizedBox(height: 8),
                const SkeletonBar(width: 110, height: 12, color: KanvaColors.cream),
              ] else ...[
                Text('${shop['name'] ?? ''}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${shop['location'] ?? ''}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: [
              _Stat(label: 'Orders', value: _loading ? '–' : '${_home['orders'] ?? 0}'),
              const SizedBox(width: 10),
              _Stat(label: 'Revenue', value: _loading ? '–' : revenue),
              const SizedBox(width: 10),
              _Stat(label: 'Products', value: _loading ? '–' : '${_home['products'] ?? 0}'),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('Needs action', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _loading
                ? const SkeletonBar(width: 280, height: 64)
                : waiting.isEmpty
                    ? const Text('No orders need action', style: TextStyle(fontSize: 13, color: KanvaColors.textLight))
                    : Column(children: [
                        for (final raw in waiting)
                          Padding(padding: const EdgeInsets.only(bottom: 10), child: shopOrderTile(context, _tile(raw))),
                      ]),
          ),
        ],
      ),
    );
  }

  Map<String, Object> _tile(dynamic raw) {
    final o = raw is Map ? raw : const {};
    final status = '${o['status'] ?? 'pending'}';
    final items = o['order_items'];
    final item = items is List && items.isNotEmpty && items.first is Map ? '${items.first['name'] ?? 'Order'}' : 'Order';
    final profile = o['profiles'];
    final buyer = profile is Map ? '${profile['full_name'] ?? ''}' : '';
    return {
      'item': item,
      'buyer': buyer,
      'amount': orderTsh(o['total']),
      'status': orderStageLabel(status),
      'color': orderStageColor(status),
    };
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
    child: KCard(
      child: Column(children: [
        Text(value, style: const TextStyle(color: KanvaColors.primary, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: KanvaColors.textLight, fontSize: 11)),
      ]),
    ),
  );
}
