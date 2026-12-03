import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';

class ProfileService {

  //method for user to get their profile
  Future<Map<String, dynamic>> getProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return {};
    final row = await supabase.from('profiles').select().eq('id', user.id).maybeSingle();
    return {
      'full_name': row?['full_name'] ?? '',
      'phone': row?['phone'] ?? '',
      'location': row?['location'] ?? '',
      'email': user.email ?? '',
      'avatar': row?['avatar'] ?? '',
    };
  }

  //read the saved photo using the logged-in user, not the public link
  Future<Uint8List?> loadAvatar() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;
    try {
      return await supabase.storage.from('avatars').download('${user.id}/avatar.jpg');
    } catch (_) {
      return null;
    }
  }

  Future<void> updateProfile({required String name, required String phone, required String location}) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User is not logged in');
    try {
      await supabase.from('profiles').update({
        'full_name': name,
        'phone': phone,
        'location': location,
      }).eq('id', user.id);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  //upload one square photo and save its link on the profile
  Future<String> setAvatar(Uint8List bytes) async {
    final user = supabase.auth.currentUser;
    if (user == null) throw Exception('User is not logged in');
    final path = '${user.id}/avatar.jpg';
    try {
      await supabase.storage.from('avatars').uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
      );
      final url = '${supabase.storage.from('avatars').getPublicUrl(path)}?t=${DateTime.now().millisecondsSinceEpoch}';
      await supabase.from('profiles').update({'avatar': url}).eq('id', user.id);
      return url;
    } on StorageException catch (e) {
      throw Exception(e.message);
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}
