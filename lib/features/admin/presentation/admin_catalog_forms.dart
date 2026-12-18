import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/network/live_api.dart';

class AdminCatalogDraft {
  const AdminCatalogDraft({required this.id, required this.data});

  final String? id;
  final Json data;
}

class DestinationAdminForm extends StatefulWidget {
  const DestinationAdminForm({super.key, this.initial});

  final Json? initial;

  @override
  State<DestinationAdminForm> createState() => _DestinationAdminFormState();
}

class _DestinationAdminFormState extends State<DestinationAdminForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late String _category;
  late bool _featured;
  late bool _published;

  @override
  void initState() {
    super.initState();
    final row = widget.initial ?? const <String, dynamic>{};
    _fields = {
      for (final key in const [
        'id',
        'name',
        'khmer_name',
        'province',
        'tagline',
        'description',
        'image_asset',
        'best_time_to_visit',
        'suggested_stay',
        'getting_there',
        'entry_info',
      ])
        key: TextEditingController(text: row[key]?.toString() ?? ''),
      'highlights': TextEditingController(
        text: _join(row['highlights']),
      ),
      'travel_tips': TextEditingController(
        text: _join(row['travel_tips']),
      ),
    };
    _category = row['category']?.toString() ?? 'temples';
    _featured = row['is_featured'] == true;
    _published = row['is_published'] == true;
  }

  String _join(dynamic value) =>
      value is List ? value.map((item) => item.toString()).join(', ') : '';

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? context.l10n.adminFormRequired : null;

  Widget _field(
    String key,
    String label, {
    int lines = 1,
    String? helper,
    bool required = false,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextFormField(
      controller: _fields[key],
      maxLines: lines,
      decoration: InputDecoration(labelText: label, helperText: helper),
      validator: validator ?? (required ? _required : null),
    ),
  );

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final id = _fields['id']!.text.trim();
    final data = <String, dynamic>{
      'name': _fields['name']!.text.trim(),
      'khmer_name': _fields['khmer_name']!.text.trim(),
      'province': _fields['province']!.text.trim(),
      'category': _category,
      'tagline': _fields['tagline']!.text.trim(),
      'description': _fields['description']!.text.trim(),
      'image_asset': _fields['image_asset']!.text.trim(),
      'best_time_to_visit': _fields['best_time_to_visit']!.text.trim(),
      'suggested_stay': _fields['suggested_stay']!.text.trim(),
      'getting_there': _fields['getting_there']!.text.trim(),
      'entry_info': _fields['entry_info']!.text.trim(),
      'highlights': _split(_fields['highlights']!.text),
      'travel_tips': _split(_fields['travel_tips']!.text),
      'is_featured': _featured,
      'is_published': _published,
    };
    if (widget.initial == null) data['id'] = id;
    Navigator.pop(
      context,
      AdminCatalogDraft(id: widget.initial?['id'] as String?, data: data),
    );
  }

  List<String> _split(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.initial != null;
    final categories = {
      'temples': l10n.categoryTemples,
      'beaches': l10n.categoryBeaches,
      'nature': l10n.categoryNature,
      'city': l10n.categoryCity,
      'culture': l10n.categoryCulture,
    };

    return AlertDialog(
      title: Text(editing ? l10n.adminEditDestination : l10n.adminAddDestination),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!editing)
                  _field(
                    'id',
                    'ID',
                    helper: l10n.adminSlugHint,
                    required: true,
                    validator: (value) {
                      if (_required(value) != null) return _required(value);
                      return RegExp(r'^[a-z0-9][a-z0-9_-]{0,79}$')
                              .hasMatch(value!.trim())
                          ? null
                          : l10n.adminSlugHint;
                    },
                  ),
                _field('name', l10n.adminName, required: true),
                _field('khmer_name', l10n.adminKhmerName),
                _field('province', l10n.adminProvince, required: true),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(labelText: l10n.adminCategory),
                  items: [
                    for (final entry in categories.entries)
                      DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _field('tagline', l10n.adminTagline),
                _field('description', l10n.adminDescription, lines: 4),
                _field(
                  'image_asset',
                  l10n.adminImageAsset,
                  helper: l10n.adminImageAssetHint,
                ),
                _field('best_time_to_visit', l10n.adminBestTime),
                _field('suggested_stay', l10n.adminSuggestedStay),
                _field('getting_there', l10n.adminGettingThere, lines: 2),
                _field('entry_info', l10n.adminEntryInfo, lines: 2),
                _field(
                  'highlights',
                  l10n.adminHighlights,
                  helper: l10n.adminCommaSeparatedHint,
                ),
                _field(
                  'travel_tips',
                  l10n.adminTravelTips,
                  lines: 2,
                  helper: l10n.adminCommaSeparatedHint,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adminFeatured),
                  value: _featured,
                  onChanged: (value) => setState(() => _featured = value),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adminPublished),
                  subtitle: Text(
                    _published ? l10n.adminPublished : l10n.adminUnpublished,
                  ),
                  value: _published,
                  onChanged: (value) => setState(() => _published = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}

class TripAdminForm extends StatefulWidget {
  const TripAdminForm({
    super.key,
    this.initial,
    required this.destinations,
  });

  final Json? initial;
  final List<Json> destinations;

  @override
  State<TripAdminForm> createState() => _TripAdminFormState();
}

class _TripAdminFormState extends State<TripAdminForm> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late String? _destinationId;
  late String _currency;
  late String _status;
  late Set<int> _weekdays;
  late bool _popular;
  String? _itineraryError;

  @override
  void initState() {
    super.initState();
    final row = widget.initial ?? const <String, dynamic>{};
    final itinerary = row['itinerary'] ?? const [];
    _fields = {
      for (final key in const [
        'id',
        'title',
        'summary',
        'image_asset',
        'price_per_person',
        'duration_label',
        'duration_days',
        'departure_point',
        'departure_time',
        'max_group_size',
        'host_name',
        'host_bio',
      ])
        key: TextEditingController(text: row[key]?.toString() ?? ''),
      'languages': TextEditingController(text: _join(row['languages'])),
      'included': TextEditingController(text: _join(row['included'])),
      'not_included': TextEditingController(text: _join(row['not_included'])),
      'itinerary': TextEditingController(
        text: const JsonEncoder.withIndent('  ').convert(itinerary),
      ),
    };
    final selectedDestination = row['destination_id']?.toString();
    _destinationId = widget.destinations.any((item) => item['id'] == selectedDestination)
        ? selectedDestination
        : null;
    _currency = row['currency']?.toString() ?? 'USD';
    _status = row['status']?.toString() ?? 'draft';
    _weekdays = (row['departure_weekdays'] is List
            ? (row['departure_weekdays'] as List)
            : const [1, 2, 3, 4, 5, 6, 7])
        .whereType<int>()
        .toSet();
    _popular = row['is_popular'] == true;
  }

  String _join(dynamic value) =>
      value is List ? value.map((item) => item.toString()).join(', ') : '';

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? context.l10n.adminFormRequired : null;

  Widget _field(
    String key,
    String label, {
    int lines = 1,
    String? helper,
    bool required = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: TextFormField(
      controller: _fields[key],
      maxLines: lines,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, helperText: helper),
      validator: validator ?? (required ? _required : null),
    ),
  );

  List<String> _split(String value) => value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.l10n;
    if (_destinationId == null ||
        !widget.destinations.any((row) => row['id'] == _destinationId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminNoDestinationAvailable)),
      );
      return;
    }
    if (_weekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminFormRequired)),
      );
      return;
    }

    dynamic itinerary;
    try {
      itinerary = jsonDecode(_fields['itinerary']!.text);
    } on FormatException {
      setState(() => _itineraryError = l10n.adminInvalidJson);
      return;
    }
    if (itinerary is! List) {
      setState(() => _itineraryError = l10n.adminInvalidJson);
      return;
    }
    setState(() => _itineraryError = null);

    final data = <String, dynamic>{
      'destination_id': _destinationId,
      'title': _fields['title']!.text.trim(),
      'summary': _fields['summary']!.text.trim(),
      'image_asset': _fields['image_asset']!.text.trim(),
      'price_per_person': double.parse(_fields['price_per_person']!.text.trim()),
      'currency': _currency,
      'duration_label': _fields['duration_label']!.text.trim(),
      'duration_days': int.parse(_fields['duration_days']!.text.trim()),
      'departure_point': _fields['departure_point']!.text.trim(),
      'departure_time': _fields['departure_time']!.text.trim(),
      'departure_weekdays': _weekdays.toList()..sort(),
      'max_group_size': int.parse(_fields['max_group_size']!.text.trim()),
      'host_name': _fields['host_name']!.text.trim(),
      'host_bio': _fields['host_bio']!.text.trim(),
      'languages': _split(_fields['languages']!.text),
      'included': _split(_fields['included']!.text),
      'not_included': _split(_fields['not_included']!.text),
      'itinerary': itinerary,
      'is_popular': _popular,
      'status': _status,
    };
    if (widget.initial == null) data['id'] = _fields['id']!.text.trim();
    Navigator.pop(
      context,
      AdminCatalogDraft(id: widget.initial?['id'] as String?, data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.initial != null;
    final weekdays = {
      1: l10n.adminMonday,
      2: l10n.adminTuesday,
      3: l10n.adminWednesday,
      4: l10n.adminThursday,
      5: l10n.adminFriday,
      6: l10n.adminSaturday,
      7: l10n.adminSunday,
    };

    return AlertDialog(
      title: Text(editing ? l10n.adminEditTrip : l10n.adminAddTrip),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!editing)
                  _field(
                    'id',
                    'ID',
                    helper: l10n.adminSlugHint,
                    required: true,
                    validator: (value) {
                      if (_required(value) != null) return _required(value);
                      return RegExp(r'^[a-z0-9][a-z0-9_-]{0,79}$')
                              .hasMatch(value!.trim())
                          ? null
                          : l10n.adminSlugHint;
                    },
                  ),
                DropdownButtonFormField<String>(
                  initialValue: _destinationId,
                  decoration: InputDecoration(labelText: l10n.adminDestination),
                  items: [
                    for (final row in widget.destinations)
                      DropdownMenuItem(
                        value: row['id'] as String,
                        child: Text(row['name']?.toString() ?? row['id'].toString()),
                      ),
                  ],
                  validator: (value) => value == null ? l10n.adminFormRequired : null,
                  onChanged: (value) => setState(() => _destinationId = value),
                ),
                const SizedBox(height: AppSpacing.md),
                _field('title', l10n.adminTitle, required: true),
                _field('summary', l10n.adminSummary, lines: 3),
                _field('image_asset', l10n.adminImageAsset, helper: l10n.adminImageAssetHint),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        'price_per_person',
                        l10n.adminPrice,
                        required: true,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (_required(value) != null) return _required(value);
                          final number = double.tryParse(value!.trim());
                          return number != null && number >= 0
                              ? null
                              : l10n.adminFormRequired;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _currency,
                        decoration: InputDecoration(labelText: l10n.adminCurrency),
                        items: const [
                          DropdownMenuItem(value: 'USD', child: Text('USD')),
                          DropdownMenuItem(value: 'KHR', child: Text('KHR')),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _currency = value);
                        },
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _field(
                        'duration_days',
                        l10n.adminDurationDays,
                        required: true,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (_required(value) != null) return _required(value);
                          final number = int.tryParse(value!.trim());
                          return number != null && number >= 1 && number <= 365
                              ? null
                              : l10n.adminFormRequired;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _field('duration_label', l10n.adminDurationLabel),
                    ),
                  ],
                ),
                _field('departure_point', l10n.adminDeparturePoint),
                _field('departure_time', l10n.adminDepartureTime),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(l10n.adminDepartureWeekdays),
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final entry in weekdays.entries)
                      FilterChip(
                        label: Text(entry.value),
                        selected: _weekdays.contains(entry.key),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _weekdays.add(entry.key);
                          } else {
                            _weekdays.remove(entry.key);
                          }
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _field(
                  'max_group_size',
                  l10n.adminGroupLimit,
                  required: true,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (_required(value) != null) return _required(value);
                    final number = int.tryParse(value!.trim());
                    return number != null && number >= 1 && number <= 100
                        ? null
                        : l10n.adminFormRequired;
                  },
                ),
                _field('host_name', l10n.adminHostName),
                _field('host_bio', l10n.adminHostBio, lines: 2),
                _field('languages', l10n.adminLanguages, helper: l10n.adminCommaSeparatedHint),
                _field('included', l10n.adminIncluded, lines: 2, helper: l10n.adminCommaSeparatedHint),
                _field('not_included', l10n.adminNotIncluded, lines: 2, helper: l10n.adminCommaSeparatedHint),
                _field(
                  'itinerary',
                  l10n.adminItineraryJson,
                  lines: 6,
                  helper: l10n.adminItineraryHint,
                ),
                if (_itineraryError != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _itineraryError!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.adminPopular),
                  value: _popular,
                  onChanged: (value) => setState(() => _popular = value),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: InputDecoration(labelText: l10n.adminStatus),
                  items: [
                    DropdownMenuItem(value: 'draft', child: Text(l10n.adminDraft)),
                    DropdownMenuItem(value: 'published', child: Text(l10n.adminPublishedStatus)),
                    DropdownMenuItem(value: 'archived', child: Text(l10n.adminArchived)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _status = value);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }
}
