/// Local asset constants for wood-grain and related Nador Westwood visuals.
///
/// Keep this as the single source of truth for all textured backgrounds.
/// Add corresponding asset files in `assets/images/` and declare them in
/// `pubspec.yaml` under `flutter.assets`.
class WoodTextures {
  WoodTextures._();

  // Existing image assets (already present in project).
  static const String carousel1 = 'assets/images/carousel_1.jpeg';
  static const String carousel2 = 'assets/images/carousel_2.jpeg';
  static const String categoryParticule = 'assets/images/cat_panneau_particule.png';
  static const String categoryMdfMelamine = 'assets/images/cat_mdf_melamine.png';
  static const String categoryMdfHydrofuge = 'assets/images/cat_mdf_hydrofuge.png';

  // Recommended dedicated wood texture assets for UI backgrounds.
  // Add these files to unlock the redesigned premium texture system.
  static const String textureWalnut = 'assets/images/textures/wood_walnut.webp';
  static const String textureOak = 'assets/images/textures/wood_oak.webp';
  static const String textureAsh = 'assets/images/textures/wood_ash.webp';
  static const String textureDark = 'assets/images/textures/wood_dark.webp';
  static const String textureLight = 'assets/images/textures/wood_light.webp';

  static const List<String> allTextures = <String>[
    textureWalnut,
    textureOak,
    textureAsh,
    textureDark,
    textureLight,
  ];
}
