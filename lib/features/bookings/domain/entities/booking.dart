import 'package:meta/meta.dart';

enum BookingStatus {
  /// A demo reservation saved on this device. Not a real reservation.
  confirmed,
  requested,
  cancelled,
}

/// Payment choices shown by the prototype checkout. None processes a charge.
enum DemoPaymentMethod { card, abaPay, wingPay, cashOnPickup }

/// Contact details of the lead traveller.
@immutable
class TravellerContact {
  const TravellerContact({
    required this.fullName,
    required this.email,
    required this.phone,
  });

  final String fullName;
  final String email;
  final String phone;

  Map<String, Object?> toJson() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
  };

  factory TravellerContact.fromJson(Map<String, Object?> json) =>
      TravellerContact(
        fullName: json['fullName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
      );
}

/// What the user fills in before reviewing a booking.
@immutable
class BookingRequest {
  const BookingRequest({
    required this.tripId,
    required this.departureDate,
    required this.travellers,
    required this.unitPrice,
    required this.contact,
    this.specialRequests = '',
    this.paymentMethod,
  });

  final String tripId;
  final DateTime departureDate;
  final int travellers;

  /// Price per person captured at booking time, so later price changes do
  /// not alter an existing booking.
  final int unitPrice;
  final TravellerContact contact;
  final String specialRequests;
  final DemoPaymentMethod? paymentMethod;

  PriceBreakdown get price => PriceBreakdown(unitPrice, travellers);

  BookingRequest copyWith({DemoPaymentMethod? paymentMethod}) => BookingRequest(
    tripId: tripId,
    departureDate: departureDate,
    travellers: travellers,
    unitPrice: unitPrice,
    contact: contact,
    specialRequests: specialRequests,
    paymentMethod: paymentMethod ?? this.paymentMethod,
  );

  Map<String, Object?> toJson() => {
    'tripId': tripId,
    'departureDate': departureDate.toIso8601String(),
    'travellers': travellers,
    'unitPrice': unitPrice,
    'contact': contact.toJson(),
    'specialRequests': specialRequests,
    'paymentMethod': paymentMethod?.name,
  };

  factory BookingRequest.fromJson(Map<String, Object?> json) => BookingRequest(
    tripId: json['tripId']! as String,
    departureDate: DateTime.parse(json['departureDate']! as String),
    travellers: (json['travellers']! as num).toInt(),
    unitPrice: (json['unitPrice']! as num).toInt(),
    contact: TravellerContact.fromJson(
      (json['contact']! as Map).cast<String, Object?>(),
    ),
    specialRequests: json['specialRequests'] as String? ?? '',
    paymentMethod: DemoPaymentMethod.values.asNameMap()[json['paymentMethod']],
  );
}

/// Price calculation shared by the booking form, review and details screens.
@immutable
class PriceBreakdown {
  const PriceBreakdown(this.unitPrice, this.travellers);

  /// Illustrative service fee rate used in the demo price summary.
  static const serviceFeeRate = 0.05;

  final int unitPrice;
  final int travellers;

  int get subtotal => unitPrice * travellers;
  int get serviceFee => (subtotal * serviceFeeRate).round();
  int get total => subtotal + serviceFee;
}

/// A saved booking.
@immutable
class Booking {
  const Booking({
    required this.id,
    required this.reference,
    required this.request,
    required this.createdAt,
    this.status = BookingStatus.confirmed,
  });

  final String id;

  /// Human-readable reference. Prefixed `DEMO-` because no real reservation
  /// is made with any operator.
  final String reference;
  final BookingRequest request;
  final DateTime createdAt;
  final BookingStatus status;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Booking &&
          id == other.id &&
          reference == other.reference &&
          tripId == other.tripId &&
          departureDate == other.departureDate &&
          travellers == other.travellers &&
          unitPrice == other.unitPrice &&
          fullName == other.fullName &&
          email == other.email &&
          phone == other.phone &&
          specialRequests == other.specialRequests &&
          request.paymentMethod == other.request.paymentMethod &&
          createdAt == other.createdAt &&
          status == other.status;

  @override
  int get hashCode => Object.hash(
    id,
    reference,
    tripId,
    departureDate,
    travellers,
    unitPrice,
    fullName,
    email,
    phone,
    specialRequests,
    request.paymentMethod,
    createdAt,
    status,
  );

  String get fullName => request.contact.fullName;
  String get email => request.contact.email;
  String get phone => request.contact.phone;
  int get travellers => request.travellers;
  int get unitPrice => request.unitPrice;
  String get specialRequests => request.specialRequests;

  String get tripId => request.tripId;
  DateTime get departureDate => request.departureDate;

  bool isUpcoming(DateTime now) =>
      status != BookingStatus.cancelled &&
      !departureDate.isBefore(DateTime(now.year, now.month, now.day));

  bool isPast(DateTime now) =>
      status != BookingStatus.cancelled && !isUpcoming(now);

  Booking copyWith({BookingStatus? status}) => Booking(
    id: id,
    reference: reference,
    request: request,
    createdAt: createdAt,
    status: status ?? this.status,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'reference': reference,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    ...request.toJson(),
  };

  factory Booking.fromJson(Map<String, Object?> json) => Booking(
    id: json['id']! as String,
    reference: json['reference']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    status:
        BookingStatus.values.asNameMap()[json['status']] ??
        BookingStatus.confirmed,
    request: BookingRequest.fromJson(json),
  );
}
