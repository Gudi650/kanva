import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../services/order_service.dart';

class Checkout extends StatelessWidget {
  final int items;
  final double subtotal;
  final Map<String, String>? line;

  const Checkout({super.key, required this.items, required this.subtotal, this.line});

  String _tsh(double v) => 'Tsh ${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Checkout'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
        children: [
          KCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _cardRow(Icons.location_on_outlined, 'Delivery', 'Home', 'Dar es Salaam, Tanzania'),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {},
                style: TextButton.styleFrom(
                  backgroundColor: KanvaColors.cream,
                  foregroundColor: KanvaColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(60)),
                ),
                icon: const Icon(Icons.my_location, size: 16),
                label: Text('My location', style: GoogleFonts.inknutAntiqua(fontSize: 12)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          _card('Payment', Icons.payments_outlined, 'Cash on delivery', 'Pay when it arrives'),
          const SizedBox(height: 12),
          KCard(
            child: Column(
              children: [
                _row('Items', '$items'),
                const SizedBox(height: 8),
                _row('Delivery', 'Free'),
                const SizedBox(height: 8),
                _row('Total', _tsh(subtotal), valueColor: KanvaColors.primary),
                const SizedBox(height: 16),
                _PlaceOrderButton(line: line),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, IconData icon, String line, String sub) => KCard(
    child: _cardRow(icon, title, line, sub),
  );

  Widget _cardRow(IconData icon, String title, String line, String sub) => Row(children: [
      Container(
        width: 44, height: 44,
        decoration: const BoxDecoration(color: KanvaColors.cream, shape: BoxShape.circle),
        child: Icon(icon, color: KanvaColors.primary, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
        Text(line, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
        Text(sub, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textMid)),
      ])),
      const Icon(Icons.chevron_right, color: KanvaColors.textLight),
    ]);

  Widget _row(String label, String value, {Color? valueColor}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
      Text(value, style: GoogleFonts.inknutAntiqua(fontSize: 16, color: valueColor ?? KanvaColors.textDark)),
    ],
  );
}

class _PlaceOrderButton extends StatefulWidget {
  final Map<String, String>? line;
  const _PlaceOrderButton({this.line});

  @override
  State<_PlaceOrderButton> createState() => _PlaceOrderButtonState();
}

class _PlaceOrderButtonState extends State<_PlaceOrderButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return KButton(
      label: 'Place order',
      color: KanvaColors.primary,
      busy: _busy,
      onTap: () async {
        setState(() => _busy = true);
        try {
          final line = widget.line;
          if (line == null) {
            await OrderService().place();
          } else {
            await OrderService().placeOne(
              productId: line['product_id'] ?? '',
              shopId: line['shop_id'] ?? '',
              name: line['name'] ?? '',
              price: double.tryParse(line['price'] ?? '') ?? 0,
              qty: int.tryParse(line['qty'] ?? '') ?? 1,
              size: line['size'] ?? '',
              color: line['color'] ?? '',
            );
          }
          if (context.mounted) Navigator.pop(context, true);
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      },
    );
  }
}
