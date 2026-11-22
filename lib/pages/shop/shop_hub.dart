import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import 'shop_orders.dart';

class ShopHub extends StatelessWidget {
  const ShopHub({super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final waiting = ShopOrders.orders.where((o) => o['status'] == 'Placed' || o['status'] == 'Packing');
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
            child: const Column(children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: KanvaColors.cream,
                child: Icon(Icons.storefront, size: 30, color: KanvaColors.primary),
              ),
              SizedBox(height: 10),
              Text('Kanva Studio', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Dar es Salaam', style: TextStyle(color: Colors.white70, fontSize: 13)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(children: const [
              _Stat(label: 'Orders', value: '4'),
              SizedBox(width: 10),
              _Stat(label: 'Revenue', value: '176'),
              SizedBox(width: 10),
              _Stat(label: 'Products', value: '4'),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text('Needs action', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(children: [
              for (final o in waiting) Padding(padding: const EdgeInsets.only(bottom: 10), child: shopOrderTile(context, o)),
            ]),
          ),
        ],
      ),
    );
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
