import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/validators/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../../shared/providers/catalog_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/common.dart';
import '../../bookings/domain/entities/booking.dart';
import '../../bookings/presentation/bookings_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../trips/domain/entities/trip.dart';
import 'widgets/booking_widgets.dart';

/// Step 1: choose a date, number of travellers and enter contact details.
class BookingFormScreen extends ConsumerWidget {
  const BookingFormScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AsyncValueView(
      value: ref.watch(tripProvider(tripId)),
      standalone: true,
      onRetry: () => ref.invalidate(catalogProvider),
      data: (trip) => trip == null
          ? Scaffold(
              appBar: AppBar(),
              body: MessageView(
                icon: Icons.event_busy_outlined,
                title: context.l10n.tripNotAvailable,
                message: context.l10n.tripNotAvailableBody,
              ),
            )
          : _BookingForm(trip: trip),
    );
  }
}

class _BookingForm extends ConsumerStatefulWidget {
  const _BookingForm({required this.trip});

  final Trip trip;

  @override
  ConsumerState<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends ConsumerState<_BookingForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _requests = TextEditingController();

  late final DateTime _today;
  late final List<DateTime> _quickDates;
  DateTime? _date;
  int _travellers = 1;
  bool _saveToProfile = true;

  Trip get trip => widget.trip;

  @override
  void initState() {
    super.initState();
    _today = ref.read(clockProvider)();
    _quickDates = trip.upcomingDepartures(_today, count: 8);

    // Restore a draft for this trip (returning from Review), otherwise
    // pre-fill from the saved profile.
    final draft = ref.read(bookingDraftProvider);
    if (draft != null && draft.tripId == trip.id) {
      _date = draft.departureDate;
      _travellers = draft.travellers;
      _name.text = draft.contact.fullName;
      _email.text = draft.contact.email;
      _phone.text = draft.contact.phone;
      _requests.text = draft.specialRequests;
    } else {
      final profile = ref.read(profileProvider).value;
      if (profile != null) {
        _name.text = profile.fullName;
        _email.text = profile.email;
        _phone.text = profile.phone;
        _saveToProfile = !profile.isComplete;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _requests.dispose();
    super.dispose();
  }

  int get _total => !ref.read(appConfigProvider).useMockData
      ? trip.pricePerPerson * _travellers
      : PriceBreakdown(trip.pricePerPerson, _travellers).total;

  Future<void> _pickOtherDate(FormFieldState<DateTime> field) async {
    final first = trip.upcomingDepartures(_today, count: 1);
    if (first.isEmpty) return;
    final picked = await showDatePicker(
      context: context,
      helpText: context.l10n.departureDate,
      initialDate: _date ?? first.first,
      firstDate: first.first,
      lastDate: DateTime(_today.year + 1, _today.month, _today.day),
      selectableDayPredicate: (d) => trip.departureWeekdays.contains(d.weekday),
    );
    if (picked != null) {
      setState(() => _date = picked);
      field.didChange(picked);
    }
  }

  Future<void> _review() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.fixHighlighted)));
      return;
    }
    final contact = TravellerContact(
      fullName: Validators.sanitize(_name.text),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
    );
    if (_saveToProfile) {
      final profiles = ref.read(profileProvider.notifier);
      final current = ref.read(profileProvider).value;
      if (current != null) {
        try {
          await profiles.save(
            current.copyWith(
              fullName: contact.fullName,
              email: contact.email,
              phone: contact.phone,
            ),
          );
        } on Object catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.formats.error(e))));
          return;
        }
        if (!mounted) return;
      }
    }
    ref
        .read(bookingDraftProvider.notifier)
        .set(
          BookingRequest(
            tripId: trip.id,
            departureDate: _date!,
            travellers: _travellers,
            unitPrice: trip.pricePerPerson,
            contact: contact,
            specialRequests: Validators.sanitize(_requests.text),
          ),
        );
    await context.push(AppRoutes.review(trip.id));
  }

  /// Adapts a language-neutral validator to a localized form validator.
  FormFieldValidator<String> _localized(
    ValidationError? Function(String?) validate, {
    int max = 0,
  }) => (value) {
    final error = validate(value);
    return error == null ? null : context.formats.validation(error, max: max);
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formats = context.formats;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookTitle)),
      body: Form(
        key: _formKey,
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.xxl,
            ),
            children: [
              StepLabel(step: 1, total: 3, title: l10n.stepTripDetails),
              const SizedBox(height: AppSpacing.lg),
              TripSummaryTile(trip: trip),
              SectionHeader(
                title: l10n.departureDate,
                padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: 4),
              ),
              Text(
                l10n.departsInfo(
                  formats.weekdays(trip.departureWeekdays),
                  trip.departureTime,
                  trip.departurePoint,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FormField<DateTime>(
                initialValue: _date,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (_) => _date == null ? l10n.chooseDateError : null,
                builder: (field) => _DatePickerField(
                  quickDates: _quickDates,
                  selected: _date,
                  errorText: field.errorText,
                  onSelected: (d) {
                    setState(() => _date = d);
                    field.didChange(d);
                  },
                  onMoreDates: () => _pickOtherDate(field),
                ),
              ),
              SectionHeader(
                title: l10n.travellers,
                padding: const EdgeInsets.only(
                  top: AppSpacing.xl,
                  bottom: AppSpacing.sm,
                ),
              ),
              _TravellerStepper(
                value: _travellers,
                max: trip.maxGroupSize,
                onChanged: (v) => setState(() => _travellers = v),
              ),
              SectionHeader(
                title: l10n.leadTraveller,
                padding: const EdgeInsets.only(
                  top: AppSpacing.xl,
                  bottom: AppSpacing.md,
                ),
              ),
              AppTextField(
                controller: _name,
                label: l10n.fullName,
                prefixIcon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                inputFormatters: [
                  LengthLimitingTextInputFormatter(Validators.nameMaxLength),
                ],
                validator: _localized(Validators.requiredName),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _email,
                label: l10n.email,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: _localized(Validators.email),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _phone,
                label: l10n.phone,
                hint: l10n.phoneHint,
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s()]')),
                  LengthLimitingTextInputFormatter(20),
                ],
                validator: _localized(Validators.phone),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _requests,
                label: l10n.specialRequests,
                hint: l10n.specialRequestsHint,
                maxLines: 4,
                maxLength: Validators.specialRequestsMaxLength,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                validator: _localized(
                  Validators.maxLength(Validators.specialRequestsMaxLength),
                  max: Validators.specialRequestsMaxLength,
                ),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _saveToProfile,
                onChanged: (v) => setState(() => _saveToProfile = v ?? false),
                title: Text(l10n.saveToProfile),
                subtitle: Text(l10n.storedOnDeviceOnly),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.estimatedTotal, style: theme.textTheme.bodySmall),
                  Text(
                    formats.usd(_total),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            AppButton(label: l10n.reviewBooking, onPressed: _review),
          ],
        ),
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.quickDates,
    required this.selected,
    required this.errorText,
    required this.onSelected,
    required this.onMoreDates,
  });

  final List<DateTime> quickDates;
  final DateTime? selected;
  final String? errorText;
  final ValueChanged<DateTime> onSelected;
  final VoidCallback onMoreDates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formats = context.formats;
    final selectedIsQuick =
        selected != null && quickDates.any((d) => d == selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final d in quickDates)
              ChoiceChip(
                label: Text(formats.dayAndDate(d)),
                tooltip: formats.date(d),
                selected: selected == d,
                onSelected: (_) => onSelected(d),
              ),
            ActionChip(
              avatar: const Icon(Icons.calendar_month_outlined, size: 18),
              label: Text(
                selected != null && !selectedIsQuick
                    ? formats.date(selected!)
                    : context.l10n.moreDates,
              ),
              onPressed: onMoreDates,
            ),
          ],
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _TravellerStepper extends StatelessWidget {
  const _TravellerStepper({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.adults, style: theme.textTheme.titleSmall),
                  Text(
                    l10n.maxPerBooking(max),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              tooltip: l10n.removeTraveller,
              onPressed: value > 1 ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            Semantics(
              liveRegion: true,
              label: l10n.adultCount(value),
              child: ExcludeSemantics(
                child: SizedBox(
                  width: 44,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
            ),
            IconButton.outlined(
              tooltip: l10n.addTraveller,
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
