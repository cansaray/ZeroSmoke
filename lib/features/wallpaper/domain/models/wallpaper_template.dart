class WallpaperTemplate {
  final int id;
  final String name;
  final int requiredDays;
  final String description;

  const WallpaperTemplate({
    required this.id,
    required this.name,
    required this.requiredDays,
    required this.description,
  });

  static const List<WallpaperTemplate> all = <WallpaperTemplate>[
    WallpaperTemplate(
      id: 2,
      name: "INDUSTRIAL",
      requiredDays: 0,
      description: "Clean lines and structural minimalism.",
    ),
    WallpaperTemplate(
      id: 3,
      name: "AGGRESSIVE",
      requiredDays: 0,
      description: "Bold shapes and high energy.",
    ),
    WallpaperTemplate(
      id: 1,
      name: "GOLD ACCENT",
      requiredDays: 7,
      description: "Premium elegance for the first milestone.",
    ),
    WallpaperTemplate(
      id: 0,
      name: "CYBERPUNK",
      requiredDays: 21,
      description: "Neon horizons and high-tech vibes.",
    ),
  ];
}
