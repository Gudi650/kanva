import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'package:flutter/material.dart';
import '../pages/homepage.dart';
import '../pages/signin.dart';
import '../widgets/navigationBar.dart';
import '../widgets/app_error.dart';

class AuthService {

  //method for user to signup with email and password
  Future<void> signUpWithEmail(String email, String password, String fullName, String phone, BuildContext context) async {
    try{
      final AuthResponse res = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName, 'phone': phone}
      );

      final User? user = res.user;

      if(context.mounted){

        showDialog(context: context, builder: (context) => AlertDialog(
          title: Text('Sign up successful'),
          content: Text('Welcome ${user?.email}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('OK')),
          ],
        ));

        if(user != null){

          Navigator.push(context, MaterialPageRoute(builder: (context) => Homepage()));

        } else {
          showAppError(context, 'Failed to sign up');
        }
      }

    } on PostgrestException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    on AuthException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
  }


  //method for user to signin with email and password
  Future<void> signInWithEmail(String email, String password, BuildContext context, {bool remember = true}) async {
    try{
      final AuthResponse res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final User? user = res.user;

      if(context.mounted){
        showDialog(context: context, builder: (context) => AlertDialog(
          title: Text('Sign in successful'),
          content: Text('Welcome ${user?.email}'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('OK')),
          ],
        ));
        if(user != null){
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('remember_me', remember);
          if (!context.mounted) return;
          Navigator.push(context, MaterialPageRoute(builder: (context) => const Navigation()));
        } else {
          showAppError(context, 'Failed to sign in');
        }
      }
    }
    on PostgrestException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    on AuthException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
  }

  //method for user to logout
  Future<void> signOut(BuildContext context) async {
    try{
      await supabase.auth.signOut();
      
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const Signin()),
          (_) => false,
        );
      }
    }
    on PostgrestException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    on AuthException catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
    catch (e) {
      if(context.mounted){
        showAppError(context, e);
      }
    }
  }
  

}
