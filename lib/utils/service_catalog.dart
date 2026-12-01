import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Icons a user can pick for a service. Keys are what gets stored in Firestore.
const Map<String, IconData> kServiceIcons = {
  'pets': Icons.pets,
  'grooming': Icons.content_cut,
  'bath': Icons.bathtub_outlined,
  'vet': Icons.medical_services_outlined,
  'vaccine': Icons.vaccines_outlined,
  'walk': Icons.directions_walk,
  'run': Icons.directions_run,
  'sitting': Icons.home_outlined,
  'hotel': Icons.hotel_outlined,
  'food': Icons.restaurant_outlined,
  'training': Icons.school_outlined,
  'play': Icons.sports_baseball_outlined,
  'taxi': Icons.local_taxi_outlined,
  'spa': Icons.spa_outlined,
  'love': Icons.favorite_border,
  'camera': Icons.photo_camera_outlined,
};

IconData iconFor(String key) => kServiceIcons[key] ?? Icons.pets;

class CategoryStyle {
  final Color color;
  final Color light;
  final IconData icon;
  const CategoryStyle(this.color, this.light, this.icon);
}

const Map<String, CategoryStyle> kCategories = {
  'Grooming': CategoryStyle(AppColors.rose, AppColors.roseLight, Icons.content_cut),
  'Health': CategoryStyle(AppColors.mint, AppColors.mintLight, Icons.medical_services_outlined),
  'Sitting': CategoryStyle(AppColors.peach, AppColors.peachLight, Icons.home_outlined),
  'Walking': CategoryStyle(AppColors.sky, AppColors.skyLight, Icons.directions_walk),
  'Training': CategoryStyle(AppColors.butter, AppColors.butterLight, Icons.school_outlined),
  'Other': CategoryStyle(AppColors.lavender, AppColors.lavenderLight, Icons.pets),
};

CategoryStyle styleFor(String category) =>
    kCategories[category] ?? kCategories['Other']!;
