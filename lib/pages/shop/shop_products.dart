import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';

class ShopProducts extends StatelessWidget {
  const ShopProducts({super.key});

  static const _items = [
    {'name': 'Linen Shirt', 'price': 'Tsh 19.99', 'stock': '12'},
    {'name': 'Denim Jacket', 'price': 'Tsh 45.00', 'stock': '4'},
    {'name': 'Kids Tee', 'price': 'Tsh 12.00', 'stock': '0'},
    {'name': 'Canvas Bag', 'price': 'Tsh 28.00', 'stock': '7'},
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Products', showBack: false),
      body: GridView.builder(
        padding: EdgeInsets.fromLTRB(12, 12, 12, bottom + 88),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.78,
        ),
        itemCount: _items.length,
        itemBuilder: (_, i) {
          final p = _items[i];
          final stock = p['stock']!;
          return Container(
            decoration: BoxDecoration(
              color: const Color.fromRGBO(85, 101, 175, 1),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
              border: Border.all(color: Colors.black, width: 0.1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
                child: Image.asset('assets/images/shirt.jpg', height: 140, width: double.infinity, fit: BoxFit.cover),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                child: Text(p['name']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(stock == '0' ? 'Out of stock' : '$stock in stock', maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: stock == '0' ? KanvaColors.cream : Colors.white)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                child: Row(children: [
                  Expanded(child: Text(p['price']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: Colors.white))),
                  const Icon(Icons.local_offer, color: Colors.white, size: 18),
                ]),
              ),
            ]),
          );
        },
      ),
    );
  }
}
