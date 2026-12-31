import 'package:material_ui/material_ui.dart';

/// Design tokens for AquaPasar colors and gradients.
abstract final class AppColors {
  static const Color ink = Color(0xFF10302F);
  static const Color mutedInk = Color(0xFF4D6663);
  static const Color pageBg = Color(0xFFF2F6F3);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color tealStart = Color(0xFF14808A);
  static const Color tealEnd = Color(0xFF0A545B);
  static const Color tealMid = Color(0xFF0E6B73);
  static const Color sellLip = Color(0xFF06383D);

  static const Color coralStart = Color(0xFFDD5530);
  static const Color coralEnd = Color(0xFFB93A18);
  static const Color coralAccent = Color(0xFFC9421F);
  static const Color focusRing = Color(0xFFF2A48F);

  static const Color softTeal = Color(0xFFD5EAEC);
  static const Color tileMint = Color(0xFFE6F3F1);
  static const Color heroAquaStart = Color(0xFFF0FBFC);
  static const Color heroAquaEnd = Color(0xFFB9DEE2);
  static const Color initialBadge = Color(0xFFFFF0C2);

  static const Color successChip = Color(0xFFDCEFD9);
  static const Color successInk = Color(0xFF24662F);
  static const Color successMid = Color(0xFF2F7D3F);
  static const Color successAccent = Color(0xFF35884A);

  static const Color errorText = Color(0xFFA33314);
  static const Color errorChip = Color(0xFFFBE3DC);

  static const Color warningChip = Color(0xFFFFF3D6);
  static const Color warningInk = Color(0xFF6B4A00);

  static const Color border = Color(0xFFC5D6D0);
  static const Color borderSoft = Color(0xFFD3DED8);

  static const Color backChipFill = Color(0x29FFFFFF);
  static const Color cardShadowHard = Color(0x2410302F);
  static const Color cardShadowSoft = Color(0x1F10302F);
  static const Color navShadow = Color(0x1F10302F);

  static const LinearGradient tealHeaderGradient = LinearGradient(
    begin: Alignment(-0.34, -0.94),
    end: Alignment(0.34, 0.94),
    colors: [tealStart, tealEnd],
  );

  static const LinearGradient tealGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [tealStart, tealEnd],
  );

  static const LinearGradient coralGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [coralStart, coralEnd],
  );

  static const LinearGradient heroAquaGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [heroAquaStart, heroAquaEnd],
  );
}
