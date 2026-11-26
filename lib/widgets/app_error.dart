import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/theme.dart';

void showAppError(BuildContext context, Object error) {
  final raw = switch (error) {
    AuthException e => e.message,
    PostgrestException e => e.message,
    _ => '$error',
  };
  final text = raw.replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        text.isEmpty ? 'Something went wrong' : text,
        style: GoogleFonts.inknutAntiqua(fontSize: 13, color: Colors.white),
      ),
      backgroundColor: KanvaColors.error,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 16),
    ),
  );
}
