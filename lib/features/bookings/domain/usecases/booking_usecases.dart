import '../../../../core/errors/app_exception.dart';
import '../../../../core/validators/validators.dart';
import '../../../trips/domain/entities/trip.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

/// Validates a booking draft against the trip's rules and saves it.
///
/// Rules enforced here (not only in the form) so any future entry point,
/// such as deep links or an API, gets the same guarantees.
class CreateBooking {
  CreateBooking(this._repository, {required this._clock});

  final BookingRepository _repository;
  final DateTime Function() _clock;

  Future<Booking> call(Trip trip, BookingRequest request) async {
    final today = _dateOnly(_clock());
    final date = _dateOnly(request.departureDate);

    if (request.tripId != trip.id) {
      throw const ValidationException('Request does not match trip');
    }
    if (request.travellers < 1 || request.travellers > trip.maxGroupSize) {
      throw const ValidationException('Traveller count out of range');
    }
    if (!date.isAfter(today)) {
      throw const ValidationException('Departure must be in the future');
    }
    if (!trip.departureWeekdays.contains(date.weekday)) {
      throw const ValidationException('Trip does not depart on that day');
    }
    if (request.unitPrice != trip.pricePerPerson) {
      throw const ValidationException('Price changed; please review again');
    }
    final c = request.contact;
    if (Validators.requiredName(c.fullName) != null ||
        Validators.email(c.email) != null ||
        Validators.phone(c.phone) != null ||
        Validators.maxLength(300)(request.specialRequests) != null) {
      throw const ValidationException('Invalid contact details');
    }
    return _repository.create(request);
  }
}

/// Cancels a booking. Only upcoming, confirmed bookings can be cancelled.
class CancelBooking {
  CancelBooking(this._repository, {required this._clock});

  final BookingRepository _repository;
  final DateTime Function() _clock;

  Future<Booking> call(Booking booking) async {
    if (!booking.isUpcoming(_clock())) {
      throw const ValidationException(
        'Only upcoming bookings can be cancelled',
      );
    }
    return _repository.cancel(booking.id);
  }
}

/// Bookings split into the three tabs of "My Bookings".
class BookingGroups {
  const BookingGroups({
    required this.upcoming,
    required this.past,
    required this.cancelled,
  });

  /// Soonest first.
  final List<Booking> upcoming;

  /// Most recent first.
  final List<Booking> past;
  final List<Booking> cancelled;

  /// Pure function: deterministic for a given [now].
  factory BookingGroups.from(List<Booking> bookings, DateTime now) {
    final sorted = [...bookings]
      ..sort((a, b) => a.departureDate.compareTo(b.departureDate));
    return BookingGroups(
      upcoming: sorted.where((b) => b.isUpcoming(now)).toList(),
      past: sorted.where((b) => b.isPast(now)).toList().reversed.toList(),
      cancelled: sorted
          .where((b) => b.status == BookingStatus.cancelled)
          .toList(),
    );
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
