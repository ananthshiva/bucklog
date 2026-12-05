import 'package:material_ui/material_ui.dart';

/// Icons a tag can use, by the key stored in the database.
const Map<String, IconData> tagIcons = {
  'food': Icons.restaurant_rounded,
  'groceries': Icons.shopping_basket_rounded,
  'transport': Icons.directions_car_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'bills': Icons.receipt_long_rounded,
  'health': Icons.favorite_rounded,
  'entertainment': Icons.movie_rounded,
  'other': Icons.category_rounded,
  'coffee': Icons.coffee_rounded,
  'fuel': Icons.local_gas_station_rounded,
  'home': Icons.home_rounded,
  'travel': Icons.flight_rounded,
  'gift': Icons.card_giftcard_rounded,
  'education': Icons.school_rounded,
  'pets': Icons.pets_rounded,
  'fitness': Icons.fitness_center_rounded,
  'kids': Icons.child_care_rounded,
  'phone': Icons.smartphone_rounded,
  'rent': Icons.apartment_rounded,
  'savings': Icons.savings_rounded,
};

IconData tagIcon(String key) => tagIcons[key] ?? Icons.label_rounded;

/// Tag colours: distinct at a glance, readable as text on light and dark.
const List<int> tagColors = [
  0xFFE0703A, // orange
  0xFF2E9E6A, // green
  0xFF3A7BD5, // blue
  0xFFC2459A, // magenta
  0xFF8A5CD0, // violet
  0xFFD64545, // red
  0xFFCC9A06, // mustard
  0xFF1E9AA8, // teal
  0xFF6B7A8F, // slate
  0xFF9C6B3F, // brown
];

/// The colour of a tag, tuned for the current brightness.
Color tagColor(BuildContext context, int argb) {
  final c = Color(argb);
  if (Theme.of(context).brightness == Brightness.light) return c;
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness + 0.14).clamp(0, 0.78)).toColor();
}

/// A soft tint of a tag colour for chip and icon backgrounds.
Color tagTint(BuildContext context, int argb) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return tagColor(context, argb).withValues(alpha: dark ? 0.22 : 0.13);
}
