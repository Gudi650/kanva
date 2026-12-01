import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/shop_service.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/product_photo.dart';
import 'shop_product_details.dart';
import 'post_product.dart';

class ShopProducts extends StatefulWidget {
  const ShopProducts({super.key});

  @override
  State<ShopProducts> createState() => _ShopProductsState();
}

class _ShopProductsState extends State<ShopProducts> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await ShopService().products();
      if (mounted)
        setState(() {
          _items = rows;
          _loading = false;
        });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<String, String> _text(Map<String, dynamic> row) => {
    'id': '${row['id'] ?? ''}',
    'name': '${row['name'] ?? ''}',
    'price': '${row['price'] ?? ''}',
    'stock': '${row['stock'] ?? '0'}',
    'description': '${row['description'] ?? ''}',
    'sizes': row['sizes'] is List
        ? (row['sizes'] as List).join(', ')
        : '${row['sizes'] ?? ''}',
    'colors': row['colors'] is List
        ? (row['colors'] as List).join(', ')
        : '${row['colors'] ?? ''}',
    'color_codes': row['color_codes'] is List
        ? (row['color_codes'] as List).join(', ')
        : '${row['color_codes'] ?? ''}',
    'hidden': '${row['hidden'] ?? false}',
    'category': row['categories'] is Map ? '${row['categories']['name'] ?? ''}' : '',
    'type': row['types'] is Map ? '${row['types']['name'] ?? ''}' : '',
    'type_id': row['types'] is Map ? '${row['types']['id'] ?? ''}' : '${row['type_id'] ?? ''}',
    'image': coverOf(row),
    'images': imageUrls(row).join('|'),
  };

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: KAppBar(
        title: 'Products',
        showBack: false,
        actions: [
          GestureDetector(
            onTap: () async {
              final posted = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const PostProduct()),
              );
              if (posted == true) _load();
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: KanvaColors.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: KanvaColors.primary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonBar(width: 280, height: 180),
            )
          : RefreshIndicator(
          color: KanvaColors.primary,
          onRefresh: _load,
          child: _items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [SizedBox(height: 320, child: Center(
              child: Text(
                'No products yet',
                style: TextStyle(fontSize: 13, color: KanvaColors.textLight),
              ),
            ))],
            )
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(12, 12, 12, bottom + 88),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: _items.length,
              itemBuilder: (_, i) {
                final p = _text(_items[i]);
                final stock = p['stock']!;
                return GestureDetector(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ShopProductDetails(product: p),
                      ),
                    );
                    _load();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(85, 101, 175, 1),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      border: Border.all(color: Colors.black, width: 0.1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(20),
                            topRight: Radius.circular(20),
                          ),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: PageView(
                              children: [
                                for (final src in imageUrls(p).isEmpty ? [p['image'] ?? ''] : imageUrls(p))
                                  ProductPhoto(src, height: 140, width: double.infinity),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                          child: Text(
                            p['name']!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inknutAntiqua(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            stock == '0' ? 'Out of stock' : '$stock in stock',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inknutAntiqua(
                              fontSize: 14,
                              color: stock == '0'
                                  ? KanvaColors.cream
                                  : Colors.white,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Tsh ${p['price']}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inknutAntiqua(
                                    fontSize: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.local_offer,
                                color: Colors.white,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
    );
  }
}
