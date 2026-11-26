import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/shop_service.dart';
import '../order_details.dart';

const _stages = ['pending', 'packing', 'shipped', 'delivered'];
const _icons = [Icons.receipt_long_outlined, Icons.inventory_2_outlined, Icons.local_shipping_outlined, Icons.home_outlined];

class ShopOrder extends StatefulWidget {
  final Map<String, dynamic> order;
  const ShopOrder({super.key, required this.order});

  @override
  State<ShopOrder> createState() => _ShopOrderState();
}

class _ShopOrderState extends State<ShopOrder> {
  late String _status = '${widget.order['status'] ?? 'pending'}';
  bool _busy = false;

  int get _step => orderStageIndex(_status);

  Future<void> _advance() async {
    if (_busy || _step >= 3) return;
    final next = _stages[_step + 1];
    setState(() => _busy = true);
    try {
      await ShopService().setStatus('${widget.order['id']}', next);
      if (mounted) setState(() => _status = next);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final raw = widget.order['order_items'];
    final items = raw is List ? raw : const [];
    final profile = widget.order['profiles'];
    final buyer = profile is Map ? '${profile['full_name'] ?? ''}' : '';
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Order'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
        children: [
          KCard(child: Row(children: [
            for (var i = 0; i < _stages.length; i++) Expanded(child: _stepDot(i)),
          ])),
          const SizedBox(height: 12),
          _info(Icons.person_outline, 'Buyer', buyer),
          const SizedBox(height: 12),
          _info(Icons.location_on_outlined, 'Delivery', '${widget.order['address'] ?? ''}'),
          const SizedBox(height: 12),
          KCard(child: Column(children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const Divider(height: 16, color: KanvaColors.divider),
              _item(items[i] is Map ? items[i] as Map : const {}),
            ],
            const Divider(height: 20, color: KanvaColors.divider),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Total', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
              Text(orderTsh(widget.order['total']), style: GoogleFonts.inknutAntiqua(fontSize: 16, color: KanvaColors.primary)),
            ]),
          ])),
          const SizedBox(height: 16),
          if (_step < 3)
            KButton(
              label: 'Mark ${orderStageLabel(_stages[_step + 1]).toLowerCase()}',
              color: KanvaColors.primary,
              busy: _busy,
              onTap: _advance,
            ),
        ],
      ),
    );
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
        width: 36, height: 36, alignment: Alignment.center,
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

  Widget _stepDot(int i) {
    final on = i <= _step;
    return Column(children: [
      Row(children: [
        Expanded(child: Container(height: 2, color: i == 0 ? Colors.transparent : (i <= _step ? KanvaColors.primary : KanvaColors.divider))),
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: on ? KanvaColors.primary : KanvaColors.inputBg, shape: BoxShape.circle),
          child: Icon(_icons[i], size: 15, color: on ? KanvaColors.cream : KanvaColors.textLight),
        ),
        Expanded(child: Container(height: 2, color: i == 3 ? Colors.transparent : (i < _step ? KanvaColors.primary : KanvaColors.divider))),
      ]),
      const SizedBox(height: 6),
      Text(orderStageLabel(_stages[i]), textAlign: TextAlign.center, maxLines: 2, style: GoogleFonts.inknutAntiqua(fontSize: 9, color: on ? KanvaColors.textDark : KanvaColors.textLight)),
    ]);
  }

  Widget _info(IconData icon, String title, String line) => KCard(child: Row(children: [
    Container(
      width: 44, height: 44,
      decoration: const BoxDecoration(color: KanvaColors.cream, shape: BoxShape.circle),
      child: Icon(icon, color: KanvaColors.primary, size: 20),
    ),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
      Text(line, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
    ])),
  ]));
}
