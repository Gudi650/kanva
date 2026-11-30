import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled1/main.dart';
import 'package:untitled1/widgets/navigationBar.dart';
import 'package:untitled1/widgets/three_dot_loader.dart';
import 'package:untitled1/pages/signin.dart';
import 'package:untitled1/pages/welcome.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () async {
      if (!mounted) return;
      final session = supabase.auth.currentSession;
      final prefs = await SharedPreferences.getInstance();
      final remember = prefs.getBool('remember_me') ?? true;
      final seen = prefs.getBool('seen_welcome') ?? false;
      if (!mounted) return;
      if (session != null && !remember) {
        await supabase.auth.signOut();
        if (!mounted) return;
      }
      final home = session != null && remember ? const Navigation() : const Signin();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => seen ? home : Welcome(next: home)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(85, 101, 175, 1.0),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 240,
                    height: 240,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromRGBO(255, 251, 205, 1.0),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Kanva',
                    style: GoogleFonts.inknutAntiqua(
                      fontSize: 60,
                      fontWeight: FontWeight.w300,
                      color: const Color.fromRGBO(255, 251, 205, 1),
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'design . deliver . wear',
                    style: GoogleFonts.inknutAntiqua(
                      fontSize: 18,
                      color: const Color.fromRGBO(255, 251, 205, 1),
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const ThreeDotLoader(),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Text(
                  'Made for creators',
                  style: GoogleFonts.inknutAntiqua(
                    fontSize: 16,
                    color: const Color.fromRGBO(255, 251, 205, 1),
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}