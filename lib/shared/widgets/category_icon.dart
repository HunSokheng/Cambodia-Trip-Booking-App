import 'package:material_ui/material_ui.dart';

import '../../features/destinations/domain/entities/destination.dart';

/// UI icon for each destination category.
extension CategoryIcon on DestinationCategory {
  IconData get icon => switch (this) {
    DestinationCategory.temples => Icons.temple_buddhist_outlined,
    DestinationCategory.beaches => Icons.beach_access_outlined,
    DestinationCategory.nature => Icons.forest_outlined,
    DestinationCategory.city => Icons.location_city_outlined,
    DestinationCategory.culture => Icons.diversity_3_outlined,
  };
}
