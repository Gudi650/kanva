import 'dart:typed_data';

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
    final rows = await supabase
        .from('shops')
        .select()
        .eq('owner_id', userId)
        .limit(1);
    if (rows.isEmpty) return null;
    return rows.first;
  }

  //method to get the home data of the shop
  Future<Map<String, dynamic>> home() async {
    final shop = await getMine();
    if (shop == null) return {};
    try {
      final orders = List<Map<String, dynamic>>.from(
        await supabase
            .from('orders')
            .select(
              'id,status,total,address,order_items(name,qty,price,size,color),profiles(full_name)',
            )
            .eq('shop_id', shop['id'])
            .order('created_at', ascending: false),
      );
      final products = await supabase
          .from('products')
          .select('id')
          .eq('shop_id', shop['id']);
      var revenue = 0.0;
      for (final o in orders) {
        revenue += double.tryParse('${o['total']}') ?? 0;
      }
      return {
        'shop': shop,
        'orders': orders.length,
        'revenue': revenue,
        'products': (products as List).length,
        'waiting': orders
            .where((o) => o['status'] == 'pending' || o['status'] == 'packing')
            .toList(),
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
          .select(
            'id,status,total,address,order_items(name,qty,price,size,color),profiles(full_name)',
          )
          .eq('shop_id', shop['id'])
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  List<String> _parts(String raw) =>
      raw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  Future<void> postProduct({
    required String name,
    required double price,
    required int stock,
    required String category,
    required String typeId,
    required String sizes,
    required String colors,
    required String colorCodes,
    required String description,
    List<Uint8List> images = const [],
  }) async {
    final shop = await getMine();
    if (shop == null) throw Exception('Create a shop first');
    try {
      final cat = await supabase
          .from('categories')
          .select('id')
          .eq('name', category)
          .maybeSingle();
      if (cat == null) throw Exception('Category not found');
      final created = await supabase.from('products').insert({
        'shop_id': shop['id'],
        'category_id': cat['id'],
        'name': name,
        'price': price,
        'stock': stock,
        'description': description,
        'sizes': _parts(sizes),
        'colors': _parts(colors),
        'color_codes': _parts(colorCodes),
        if (typeId.isNotEmpty) 'type_id': typeId,
      }).select('id').single();
      await _saveImages('${created['id']}', images);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } on StorageException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> _saveImages(String productId, List<Uint8List> images) async {
    if (images.isEmpty) return;
    final userId = supabase.auth.currentUser?.id ?? '';
    if (userId.isEmpty) throw Exception('User is not logged in');
    final rows = <Map<String, dynamic>>[];
    for (var i = 0; i < images.length; i++) {
      final path = '$userId/$productId/$i.jpg';
      await supabase.storage.from('product-images').uploadBinary(
        path,
        images[i],
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
      );
      rows.add({
        'product_id': productId,
        'url': supabase.storage.from('product-images').getPublicUrl(path),
        'position': i,
      });
    }
    await supabase.from('product_images').insert(rows);
  }

  Future<List<Map<String, dynamic>>> products() async {
    final shop = await getMine();
    if (shop == null) return [];
    try {
      final rows = await supabase
          .from('products')
          .select('*,categories(name),types(id, name),product_images(url,position)')
          .eq('shop_id', shop['id']);
      return List<Map<String, dynamic>>.from(rows);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<List<String>> setImages(String id, List<String> keep, List<Uint8List> added) async {
    try {
      final old = await supabase.from('product_images').select('url').eq('product_id', id);
      final keepSet = keep.toSet();
      final drop = [for (final row in old) if (!keepSet.contains('${row['url']}')) '${row['url']}'];
      await supabase.from('product_images').delete().eq('product_id', id);
      final userId = supabase.auth.currentUser?.id ?? '';
      if (added.isNotEmpty && userId.isEmpty) throw Exception('User is not logged in');
      final rows = <Map<String, dynamic>>[
        for (var i = 0; i < keep.length; i++) {'product_id': id, 'url': keep[i], 'position': i},
      ];
      final stamp = DateTime.now().millisecondsSinceEpoch;
      for (var i = 0; i < added.length; i++) {
        final path = '$userId/$id/${stamp}_$i.jpg';
        await supabase.storage.from('product-images').uploadBinary(
          path,
          added[i],
          fileOptions: const FileOptions(contentType: 'image/jpeg'),
        );
        rows.add({
          'product_id': id,
          'url': supabase.storage.from('product-images').getPublicUrl(path),
          'position': keep.length + i,
        });
      }
      if (rows.isNotEmpty) await supabase.from('product_images').insert(rows);
      final paths = [
        for (final url in drop)
          if (url.contains('/product-images/')) Uri.decodeComponent(url.split('/product-images/').last.split('?').first),
      ];
      if (paths.isNotEmpty) {
        try {
          await supabase.storage.from('product-images').remove(paths);
        } catch (_) {}
      }
      return [for (final row in rows) '${row['url']}'];
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    } on StorageException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    required int stock,
    required String sizes,
    required String colors,
    required String colorCodes,
    required String description,
    required String typeId,
  }) async {
    try {
      await supabase.from('products').update({
        'name': name,
        'price': price,
        'stock': stock,
        'description': description,
        'sizes': _parts(sizes),
        'colors': _parts(colors),
        'color_codes': _parts(colorCodes),
        'type_id': typeId.isEmpty ? null : typeId,
      }).eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> setHidden(String id, bool hidden) async {
    try {
      await supabase.from('products').update({'hidden': hidden}).eq('id', id);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<void> setStatus(String orderId, String status) async {
    try {
      await supabase
          .from('orders')
          .update({'status': status})
          .eq('id', orderId);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}
