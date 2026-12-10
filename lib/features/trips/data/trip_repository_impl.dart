import '../../../core/data/json_asset_source.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/entities/trip.dart';
import '../domain/repositories/trip_repository.dart';

/// Maps the trips JSON (API-shaped) to domain entities.
abstract final class TripMapper {
  static const imageDir = 'assets/images/destinations';

  static Trip fromJson(Map<String, Object?> j) {
    final host = (j['host'] as Map? ?? const {}).cast<String, Object?>();
    return Trip(
      id: j['id']! as String,
      destinationId: j['destinationId']! as String,
      title: j['title']! as String,
      summary: j['summary'] as String? ?? '',
      imageAsset: '$imageDir/${j['image']}',
      pricePerPerson: (j['pricePerPerson']! as num).toInt(),
      durationLabel: j['durationLabel'] as String? ?? '',
      durationDays: (j['durationDays'] as num? ?? 1).toInt(),
      departurePoint: j['departurePoint'] as String? ?? '',
      departureTime: j['departureTime'] as String? ?? '',
      departureWeekdays: (j['departureWeekdays']! as List<Object?>)
          .map((d) => (d! as num).toInt())
          .where((d) => d >= DateTime.monday && d <= DateTime.sunday)
          .toSet(),
      maxGroupSize: (j['maxGroupSize']! as num).toInt(),
      rating: (j['rating']! as num).toDouble(),
      reviewCount: (j['reviewCount'] as num? ?? 0).toInt(),
      hostName: host['name'] as String? ?? '',
      hostBio: host['bio'] as String? ?? '',
      languages: _strings(j['languages']),
      included: _strings(j['included']),
      notIncluded: _strings(j['notIncluded']),
      itinerary: [
        for (final s in (j['itinerary'] as List<Object?>? ?? const []))
          if (s is Map)
            ItineraryStep(
              s['time'] as String? ?? '',
              s['title'] as String? ?? '',
              s['detail'] as String? ?? '',
            ),
      ],
      isPopular: j['isPopular'] as bool? ?? false,
    );
  }

  static List<String> _strings(Object? v) =>
      (v as List<Object?>? ?? const []).whereType<String>().toList();
}

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._source);

  static const path = 'assets/mock_data/trips.json';

  final JsonAssetSource _source;

  @override
  Future<List<Trip>> fetchAll() async {
    final raw = await _source.list(path, 'trips');
    try {
      return List.unmodifiable(raw.map(TripMapper.fromJson));
    } on Object catch (e) {
      throw UnexpectedException('Malformed trip data', e);
    }
  }
}
