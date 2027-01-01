import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_motion.dart';

/// Resolves an AquaPasar product `art` key (and fallback type) to a bundled
/// PNG or SVG asset widget.
///
/// Unknown fish keys fall back to `fish_general.png`; unknown vegetable keys
/// (or any other type) fall back to `leaf.svg`.
class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.artKey,
    this.isFish = false,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticLabel,
  });

  final String artKey;
  final bool isFish;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  static const String tilapiaAsset = 'assets/art/tilapia.svg';
  static const String leafAsset = 'assets/art/leaf.svg';
  static const String kangkungAsset = 'assets/art/kangkung.png';
  static const String lettuceAsset = 'assets/art/lettuce.png';
  static const String catfishAsset = 'assets/art/catfish.png';
  static const String fishGeneralAsset = 'assets/art/fish_general.png';

  static String assetPathFor(String artKey, {bool isFish = false}) {
    switch (artKey.trim().toLowerCase()) {
      case 'tilapia':
        return tilapiaAsset;
      case 'kangkung':
        return kangkungAsset;
      case 'lettuce':
        return lettuceAsset;
      case 'catfish':
        return catfishAsset;
      case 'fish':
      case 'fish_general':
      case 'patin':
        return fishGeneralAsset;
      case 'leaf':
      case 'vegetable':
      case 'spinach':
        return leafAsset;
      default:
        return isFish ? fishGeneralAsset : leafAsset;
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = assetPathFor(artKey, isFish: isFish);
    final normalizedKey = artKey.trim().toLowerCase();
    final art = path.endsWith('.svg')
        ? SvgPicture.asset(
            path,
            width: width,
            height: height,
            fit: fit,
            semanticsLabel: semanticLabel,
          )
        : Image.asset(
            path,
            width: width,
            height: height,
            fit: fit,
            semanticLabel: semanticLabel,
          );
    if (isFish && AppMotion.isEnabled(context)) {
      return SwimmingFish(child: art);
    }
    if (AppMotion.isEnabled(context)) {
      final motion = switch (normalizedKey) {
        'kangkung' => PlantMotionStyle.sway,
        'lettuce' => PlantMotionStyle.breathe,
        _ => null,
      };
      if (motion != null) {
        return PlantMotion(style: motion, child: art);
      }
    }
    return art;
  }
}
