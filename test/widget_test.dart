import 'package:cambodia_trip_booking/app/app.dart';
import 'package:cambodia_trip_booking/app/theme/app_theme.dart';
import 'package:cambodia_trip_booking/app/theme/app_tokens.dart';
import 'package:cambodia_trip_booking/features/bookings/domain/entities/booking.dart';
import 'package:cambodia_trip_booking/features/trips/domain/entities/trip.dart';
import 'package:cambodia_trip_booking/shared/models/catalog.dart';
import 'package:cambodia_trip_booking/shared/providers/catalog_providers.dart';
import 'package:cambodia_trip_booking/features/bookings/presentation/bookings_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CheckboxListTile, ChoiceChip, TextFormField;

import 'helpers.dart';

void main() {
  testWidgets('home opens with the TripLocal discovery layout', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      overrides: [
        ...testOverrides(),
        catalogProvider.overrideWith(
          (ref) async => Catalog(destinations: const [], trips: const []),
        ),
      ],
    );

    expect(find.byType(CambodiaTripApp), findsOneWidget);
    expect(find.text('TripLocal'), findsOneWidget);
    expect(find.text('Explore Cambodia'), findsOneWidget);
    expect(find.text('Popular destinations'), findsOneWidget);
  });

  testWidgets('demo booking selects a payment method and saves locally', (
    WidgetTester tester,
  ) async {
    const trip = Trip(
      id: 'angkor_demo',
      destinationId: 'angkor_wat',
      title: 'Angkor sunrise walk',
      summary: 'Explore the temples with a local guide.',
      imageAsset: 'assets/images/destinations/angkor_wat.jpg',
      pricePerPerson: 45,
      durationLabel: '1 day',
      durationDays: 1,
      departurePoint: 'Siem Reap city center',
      departureTime: '04:45',
      departureWeekdays: {1, 2, 3, 4, 5, 6, 7},
      maxGroupSize: 4,
      rating: 4.9,
      reviewCount: 12,
      hostName: 'Sokha',
      hostBio: 'A local guide from Siem Reap.',
      languages: ['English', 'Khmer'],
      included: ['Local guide'],
      notIncluded: ['Lunch'],
      itinerary: [ItineraryStep('05:00', 'Meet your guide', 'At the hotel.')],
      isPopular: true,
    );
    final catalog = Catalog(destinations: const [], trips: const [trip]);
    final container = await pumpApp(
      tester,
      overrides: [
        ...testOverrides(),
        catalogProvider.overrideWith((ref) async => catalog),
      ],
    );

    await tester.ensureVisible(find.text(trip.title));
    await tester.tap(find.text(trip.title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.bookNow));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ChoiceChip).first);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Dara Sok');
    await tester.enterText(fields.at(1), 'dara@example.com');
    await tester.enterText(fields.at(2), '+85512345678');
    await tester.tap(find.text(en.reviewBooking));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    await tester.tap(find.text(en.continueToPayment));
    await tester.pumpAndSettle();
    expect(find.text(en.paymentTitle), findsOneWidget);

    await tester.tap(find.text(en.paymentAbaPay));
    await tester.tap(find.text(en.confirmDemoBooking));
    await tester.pumpAndSettle();

    final bookings = container.read(bookingsProvider).value!;
    expect(bookings, hasLength(1));
    expect(bookings.single.request.paymentMethod, DemoPaymentMethod.abaPay);
    expect(find.text(en.bookingSavedTitle), findsOneWidget);
    expect(find.text(en.paymentAbaPay), findsOneWidget);
  });

  test('light theme uses the TripLocal green and ivory palette', () {
    final theme = AppTheme.light();

    expect(
      theme.colorScheme.primary.g,
      greaterThan(theme.colorScheme.primary.r),
    );
    expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    expect(theme.colorScheme.surfaceContainerLow, AppColors.card);
  });
}
