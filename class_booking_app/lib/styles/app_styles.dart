import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppStyles {
  static TextStyle get homeTitle =>
      GoogleFonts.playfairDisplay(fontSize: 36, fontWeight: FontWeight.bold);

  static ButtonStyle get loginButton => ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF4F46E5),
    foregroundColor: Colors.white,
    minimumSize: const Size(200, 52),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );
}
