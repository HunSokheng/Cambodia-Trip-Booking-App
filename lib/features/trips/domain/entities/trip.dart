import 'package:meta/meta.dart';

/// One stop in a trip itinerary.
@immutable
class ItineraryStep {
  const ItineraryStep(this.time, this.title, this.detail);

  final String time;
  final String title;
  final String detail;
}

/// A bookable trip or local experience.
@immutable
class Trip {
  const Trip({
    required this.id,
    required this.destinationId,
    required this.title,
    required this.summary,
    required this.imageAsset,
    required this.pricePerPerson,
    required this.durationLabel,
    required this.durationDays,
    required this.departurePoint,
    required this.departureTime,
    required this.departureWeekdays,
    required this.maxGroupSize,
    required this.rating,
    required this.reviewCount,
    required this.hostName,
    required this.hostBio,
    required this.languages,
    required this.included,
    required this.notIncluded,
    required this.itinerary,
    this.isPopular = false,
  });

  final String id;
  final String destinationId;
  final String title;
  final String summary;
  final String imageAsset;

  /// Sample price in whole US dollars.
  final int pricePerPerson;
  final String durationLabel;
  final int durationDays;
  final String departurePoint;
  final String departureTime;

  /// ISO weekdays this trip departs on (1 = Monday ... 7 = Sunday).
  final Set<int> departureWeekdays;
  final int maxGroupSize;
  final double rating;
  final int reviewCount;

  /// The local host leading the trip (TripLocal concept).
  final String hostName;
  final String hostBio;
  final List<String> languages;
  final List<String> included;
  final List<String> notIncluded;
  final List<ItineraryStep> itinerary;
  final bool isPopular;

  /// Next [count] departure dates strictly after [from] (date only).
  List<DateTime> upcomingDepartures(DateTime from, {int count = 12}) {
    final dates = <DateTime>[];
    var day = DateTime(from.year, from.month, from.day);
    // Scan forward at most a year to guarantee termination.
    for (var i = 0; i < 366 && dates.length < count; i++) {
      day = DateTime(day.year, day.month, day.day + 1);
      if (departureWeekdays.contains(day.weekday)) dates.add(day);
    }
    return dates;
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        summary.toLowerCase().contains(q) ||
        departurePoint.toLowerCase().contains(q) ||
        hostName.toLowerCase().contains(q);
  }
}
