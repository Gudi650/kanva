import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';

const _stages = ['Placed', 'Packing', 'On the way', 'Delivered'];
const _icons = [Icons.receipt_long_outlined, Icons.inventory_2_outlined, Icons.local_shipping_outlined, Icons.home_outlined];

class ShopOrder extends StatefulWidget {
  final String item;
  final String buyer;
  final String amount;
  final String status;

  const ShopOrder({super.key, required this.item, required this.buyer, required this.amount, required this.status});

  @override
  State<ShopOrder> createState() => _ShopOrderState();
}

class _ShopOrderState extends State<ShopOrder> {
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.status;
  }

  int get _step => _stages.indexOf(_status).clamp(0, 3);

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final done = _step >= 3;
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
          _info(Icons.person_outline, 'Buyer', widget.buyer),
          const SizedBox(height: 12),
          _info(Icons.location_on_outlined, 'Delivery', 'Dar es Salaam, Tanzania'),
          const SizedBox(height: 12),
          KCard(child: Column(children: [
            Row(children: [
              Container(
                width: 36, height: 36, alignment: Alignment.center,
                decoration: BoxDecoration(color: KanvaColors.cream, borderRadius: BorderRadius.circular(10)),
                child: Text('1', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.primary)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(widget.item, style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textDark))),
              Text(widget.amount, style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textDark)),
            ]),
            const Divider(height: 20, color: KanvaColors.divider),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Total', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
              Text(widget.amount, style: GoogleFonts.inknutAntiqua(fontSize: 16, color: KanvaColors.primary)),
            ]),
          ])),
          const SizedBox(height: 16),
          if (!done)
            KButton(
              label: 'Mark ${_stages[_step + 1].toLowerCase()}',
              color: KanvaColors.primary,
              onTap: () => setState(() => _status = _stages[_step + 1]),
            ),
        ],
      ),
    );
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
      Text(_stages[i], textAlign: TextAlign.center, maxLines: 2, style: GoogleFonts.inknutAntiqua(fontSize: 9, color: on ? KanvaColors.textDark : KanvaColors.textLight)),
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
