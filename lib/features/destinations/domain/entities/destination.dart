import 'package:meta/meta.dart';

/// Destination type. Display names and icons live in the UI layer
/// (`AppFormats.category`, `category_icon.dart`); [label] is the English
/// keyword used for search only.
enum DestinationCategory {
  temples('Temples'),
  beaches('Beaches'),
  nature('Nature'),
  city('City'),
  culture('Culture');

  const DestinationCategory(this.label);

  final String label;
}

/// A tourist destination in Cambodia.
@immutable
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.khmerName,
    required this.province,
    required this.category,
    required this.tagline,
    required this.description,
    required this.imageAsset,
    required this.rating,
    required this.reviewCount,
    required this.bestTimeToVisit,
    required this.suggestedStay,
    required this.gettingThere,
    required this.entryInfo,
    required this.highlights,
    required this.travelTips,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String khmerName;
  final String province;
  final DestinationCategory category;
  final String tagline;
  final String description;
  final String imageAsset;
  final double rating;
  final int reviewCount;
  final String bestTimeToVisit;
  final String suggestedStay;
  final String gettingThere;
  final String entryInfo;
  final List<String> highlights;
  final List<String> travelTips;
  final bool isFeatured;

  /// Case-insensitive match against name, Khmer name, province and category.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        khmerName.contains(q) ||
        province.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q) ||
        tagline.toLowerCase().contains(q);
  }
}
