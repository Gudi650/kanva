import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/add_item.dart';
import '../product_details.dart';

class ShopProductDetails extends StatefulWidget {
  final Map<String, String> product;
  const ShopProductDetails({super.key, required this.product});

  @override
  State<ShopProductDetails> createState() => _ShopProductDetailsState();
}

class _ShopProductDetailsState extends State<ShopProductDetails> {
  late final _name = TextEditingController(text: widget.product['name']);
  late final _price = TextEditingController(text: widget.product['price']);
  late final _desc = TextEditingController(text: widget.product['description']);
  late final _sizes = TextEditingController(text: widget.product['sizes']);
  late final _colors = TextEditingController(text: widget.product['colors']);
  late int _stock = int.tryParse(widget.product['stock'] ?? '') ?? 0;
  bool _hidden = false;
  bool _edit = false;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    _sizes.dispose();
    _colors.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Product'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/images/shirt.jpg', height: 200, width: double.infinity, fit: BoxFit.cover),
          ),
          const SizedBox(height: 16),
          if (_hidden) ...[
            Text('Hidden from buyers', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.error)),
            const SizedBox(height: 8),
          ],
          _edit ? _field(_name, 'Name') : Text(_name.text, style: GoogleFonts.inknutAntiqua(fontSize: 20, color: KanvaColors.textDark)),
          const SizedBox(height: 12),
          _row('Price', _edit
              ? SizedBox(width: 110, child: _field(_price, 'Price'))
              : Text('Tsh ${_price.text}', style: GoogleFonts.inknutAntiqua(fontSize: 16, color: KanvaColors.primary))),
          const SizedBox(height: 12),
          _row('Stock', _edit
              ? AddItem(count: _stock, min: _stock, onChanged: (n) => setState(() => _stock = n))
              : Text(_stock == 0 ? 'Out of stock' : '$_stock in stock', style: GoogleFonts.inknutAntiqua(fontSize: 16, color: _stock == 0 ? KanvaColors.error : KanvaColors.textDark))),
          const SizedBox(height: 12),
          _block('Description', _desc, 'Description'),
          const SizedBox(height: 12),
          _block('Sizes', _sizes, 'S, M, L'),
          const SizedBox(height: 12),
          _block('Colors', _colors, 'White, Black'),
          const SizedBox(height: 16),
          KButton(
            label: _edit ? 'Save' : 'Edit',
            color: KanvaColors.primary,
            onTap: () => setState(() => _edit = !_edit),
          ),
          const SizedBox(height: 12),
          KButton(label: _hidden ? 'Show in shop' : 'Hide from shop', onTap: () => setState(() => _hidden = !_hidden)),
          const SizedBox(height: 12),
          KButton(
            label: 'Preview',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetails(preview: true, product: {
              'id': widget.product['id'] ?? '',
              'name': _name.text,
              'price': _price.text,
              'description': _desc.text,
              'sizes': _sizes.text,
              'colors': _colors.text,
              'image': 'assets/images/shirt.jpg',
              'shop_id': 'shop',
            }))),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, Widget value) => KCard(child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
      value,
    ],
  ));

  Widget _block(String label, TextEditingController c, String hint) => KCard(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
      const SizedBox(height: 6),
      _edit ? _field(c, hint) : Text(c.text, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
    ],
  ));

  Widget _field(TextEditingController c, String hint) => TextField(
    controller: c,
    style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark),
    decoration: InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textLight),
      filled: true,
      fillColor: KanvaColors.inputBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    ),
  );
}
