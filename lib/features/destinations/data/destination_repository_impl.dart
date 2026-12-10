import '../../../core/data/json_asset_source.dart';
import '../../../core/errors/app_exception.dart';
import '../domain/entities/destination.dart';
import '../domain/repositories/destination_repository.dart';

/// Maps the destinations JSON (API-shaped) to domain entities.
abstract final class DestinationMapper {
  static const imageDir = 'assets/images/destinations';

  static Destination fromJson(Map<String, Object?> j) => Destination(
    id: j['id']! as String,
    name: j['name']! as String,
    khmerName: j['khmerName'] as String? ?? '',
    province: j['province']! as String,
    category:
        DestinationCategory.values.asNameMap()[j['category']] ??
        DestinationCategory.culture,
    tagline: j['tagline'] as String? ?? '',
    description: j['description'] as String? ?? '',
    imageAsset: '$imageDir/${j['image']}',
    rating: (j['rating']! as num).toDouble(),
    reviewCount: (j['reviewCount'] as num? ?? 0).toInt(),
    bestTimeToVisit: j['bestTimeToVisit'] as String? ?? '',
    suggestedStay: j['suggestedStay'] as String? ?? '',
    gettingThere: j['gettingThere'] as String? ?? '',
    entryInfo: j['entryInfo'] as String? ?? '',
    highlights: _strings(j['highlights']),
    travelTips: _strings(j['travelTips']),
    isFeatured: j['isFeatured'] as bool? ?? false,
  );

  static List<String> _strings(Object? v) =>
      (v as List<Object?>? ?? const []).whereType<String>().toList();
}

/// Reads destinations from the bundled sample data. Replace the source with
/// a Dio-backed remote source when the API exists; the contract is unchanged.
class DestinationRepositoryImpl implements DestinationRepository {
  DestinationRepositoryImpl(this._source);

  static const path = 'assets/mock_data/destinations.json';

  final JsonAssetSource _source;

  @override
  Future<List<Destination>> fetchAll() async {
    final raw = await _source.list(path, 'destinations');
    try {
      return List.unmodifiable(raw.map(DestinationMapper.fromJson));
    } on Object catch (e) {
      throw UnexpectedException('Malformed destination data', e);
    }
  }
}
