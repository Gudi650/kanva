import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../services/order_service.dart';
import '../widgets/app_error.dart';

class Checkout extends StatefulWidget {
  final int items;
  final double subtotal;
  final Map<String, String>? line;

  const Checkout({super.key, required this.items, required this.subtotal, this.line});

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> {
  String _address = 'Dar es Salaam, Tanzania';
  bool _locating = false;

  String _tsh(double v) => 'Tsh ${v.toStringAsFixed(2)}';

  Future<void> _useLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('Allow location to fill the address');
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 15)),
      );
      final marks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (marks.isEmpty) throw Exception('Could not read this location');
      final p = marks.first;
      final parts = <String>[];
      for (final bit in [p.street, p.subLocality, p.locality, p.administrativeArea, p.country]) {
        final text = bit?.trim() ?? '';
        if (text.isNotEmpty && !parts.contains(text)) parts.add(text);
      }
      if (parts.isEmpty) throw Exception('Could not read this location');
      if (mounted) setState(() => _address = parts.join(', '));
    } on LocationServiceDisabledException {
      if (mounted) showAppError(context, 'Turn on location');
    } catch (e) {
      if (mounted) showAppError(context, e);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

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
              _cardRow(Icons.location_on_outlined, 'Delivery', 'Home', _address),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _locating ? null : _useLocation,
                style: TextButton.styleFrom(
                  backgroundColor: KanvaColors.cream,
                  foregroundColor: KanvaColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(60)),
                ),
                icon: const Icon(Icons.my_location, size: 16),
                label: Text(_locating ? 'Finding…' : 'My location', style: GoogleFonts.inknutAntiqua(fontSize: 12)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          _card('Payment', Icons.payments_outlined, 'Cash on delivery', 'Pay when it arrives'),
          const SizedBox(height: 12),
          KCard(
            child: Column(
              children: [
                _row('Items', '${widget.items}'),
                const SizedBox(height: 8),
                _row('Delivery', ' Tsh 0.00'),
                const SizedBox(height: 8),
                _row('Total', _tsh(widget.subtotal), valueColor: KanvaColors.primary),
                const SizedBox(height: 16),
                _PlaceOrderButton(line: widget.line, address: _address),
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
  final String address;
  const _PlaceOrderButton({this.line, required this.address});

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
            await OrderService().place(address: widget.address);
          } else {
            await OrderService().placeOne(
              productId: line['product_id'] ?? '',
              shopId: line['shop_id'] ?? '',
              name: line['name'] ?? '',
              price: double.tryParse(line['price'] ?? '') ?? 0,
              qty: int.tryParse(line['qty'] ?? '') ?? 1,
              size: line['size'] ?? '',
              color: line['color'] ?? '',
              address: widget.address,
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
