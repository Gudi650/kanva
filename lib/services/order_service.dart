import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'cart_service.dart';
import 'user_id.dart';

class OrderService {
  final _cart = CartService();

  Future<void> place({String address = 'Dar es Salaam, Tanzania'}) async {
    final userId = UserId.getLoggedInUserId();
    if (userId.isEmpty) throw Exception('User is not logged in');

    final rows = await _cart.getCartItems();
    if (rows.isEmpty) return;

    final byShop = <String, List<Map<String, dynamic>>>{};
    for (final row in rows) {
      final product = (row['products'] as Map?) ?? {};
      final shopId = '${product['shop_id'] ?? ''}';
      if (shopId.isEmpty) continue;
      byShop.putIfAbsent(shopId, () => []).add(row);
    }

    try {
      for (final entry in byShop.entries) {
        var total = 0.0;
        final items = <Map<String, dynamic>>[];
        for (final row in entry.value) {
          final product = (row['products'] as Map?) ?? {};
          final price = double.tryParse('${product['price']}') ?? 0;
          final qty = int.tryParse('${row['qty']}') ?? 1;
          total += price * qty;
          items.add({
            'product_id': row['product_id'],
            'name': '${product['name'] ?? ''}',
            'price': price,
            'qty': qty,
          });
        }
        final created = await supabase.from('orders').insert({
          'user_id': userId,
          'shop_id': entry.key,
          'address': address,
          'total': total,
        }).select('id').single();
        for (final item in items) {
          item['order_id'] = created['id'];
        }
        await supabase.from('order_items').insert(items);
      }
      await supabase.from('cart_items').delete().eq('user_id', userId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}
