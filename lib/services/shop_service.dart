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

}
