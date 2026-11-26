import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'user_id.dart';

class ShopService {

  //method to create a shop
  Future<void> createShop(String name, String location) async {

    final userId = UserId.getLoggedInUserId();

    if (userId.isEmpty) throw Exception('User is not logged in');

    try {
      await supabase.from('shops').insert({
        'owner_id': userId,
        'name': name,
        'location': location,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  //method to get the shop of the logged in user
  Future<Map<String, dynamic>?> getMine() async {
    final userId = UserId.getLoggedInUserId();
    if (userId.isEmpty) return null;
    final rows = await supabase.from('shops').select().eq('owner_id', userId).limit(1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  //method to get the home data of the shop
  Future<Map<String, dynamic>> home() async {
    final shop = await getMine();
    if (shop == null) return {};
    try {
      final orders = List<Map<String, dynamic>>.from(await supabase
          .from('orders')
          .select('id,status,total,address,order_items(name,qty,price,size,color),profiles(full_name)')
          .eq('shop_id', shop['id'])
          .order('created_at', ascending: false));
      final products = await supabase.from('products').select('id').eq('shop_id', shop['id']);
      var revenue = 0.0;
      for (final o in orders) {
        revenue += double.tryParse('${o['total']}') ?? 0;
      }
      return {
        'shop': shop,
        'orders': orders.length,
        'revenue': revenue,
        'products': (products as List).length,
        'waiting': orders.where((o) => o['status'] == 'pending' || o['status'] == 'packing').toList(),
      };
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<List<Map<String, dynamic>>> orders() async {
    final shop = await getMine();
    if (shop == null) return [];
    try {
      final rows = await supabase
          .from('orders')
          .select('id,status,total,address,order_items(name,qty,price,size,color),profiles(full_name)')
          .eq('shop_id', shop['id'])
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> setStatus(String orderId, String status) async {
    try {
      await supabase.from('orders').update({'status': status}).eq('id', orderId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

}
