import 'package:cambodia_trip_booking/features/bookings/domain/entities/booking.dart';

/// A valid booking request for the `angkor_sunrise` sample trip
/// (daily departures, US$45 per person).
BookingRequest testRequest({
  int travellers = 1,
  DateTime? date,
  int unitPrice = 45,
  String tripId = 'angkor_sunrise',
  TravellerContact contact = const TravellerContact(
    fullName: 'Dara Sok',
    email: 'dara@example.com',
    phone: '+85512345678',
  ),
}) => BookingRequest(
  tripId: tripId,
  departureDate: date ?? DateTime(2026, 12, 20),
  travellers: travellers,
  unitPrice: unitPrice,
  contact: contact,
);
