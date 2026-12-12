// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cambodia Trip';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navBookings => 'My Bookings';

  @override
  String get navProfile => 'Profile';

  @override
  String get retry => 'Try again';

  @override
  String get seeAll => 'See all';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get edit => 'Edit';

  @override
  String get loading => 'Loading…';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get perPerson => ' / person';

  @override
  String get perPersonSample => 'per person · sample price';

  @override
  String ratingSemantics(String rating) {
    return 'Rated $rating out of 5';
  }

  @override
  String ratingWithReviewsSemantics(String rating, int count) {
    return 'Rated $rating out of 5, $count reviews';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorServer => 'The server had a problem. Please try again later.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorNotFound => 'We couldn’t find what you were looking for.';

  @override
  String get errorValidation =>
      'Some details aren’t valid. Please check and try again.';

  @override
  String get errorStorage => 'We couldn’t read data saved on this device.';

  @override
  String get errorUnexpected =>
      'Something unexpected happened. Please try again.';

  @override
  String get catalogLoading => 'Finding the best of Cambodia…';

  @override
  String get catalogErrorTitle => 'Couldn’t load trips';

  @override
  String get categoryTemples => 'Temples';

  @override
  String get categoryBeaches => 'Beaches';

  @override
  String get categoryNature => 'Nature';

  @override
  String get categoryCity => 'City';

  @override
  String get categoryCulture => 'Culture';

  @override
  String get weekdaysDaily => 'Daily';

  @override
  String get weekdaysWeekends => 'Weekends';

  @override
  String get travellerDefaultName => 'Traveller';

  @override
  String homeGreeting(String name) {
    return 'សួស្តី · Hello, $name';
  }

  @override
  String get homeTitle => 'Explore Cambodia';

  @override
  String get homeSubtitle => 'Where will you go next?';

  @override
  String get homeSearchHint => 'Search temples, beaches, trips…';

  @override
  String get homeFeatured => 'Popular destinations';

  @override
  String get homePopularTrips => 'Top experiences';

  @override
  String get homeRecommended => 'Recommended for you';

  @override
  String get homeLocalsTitle => 'Travel with locals';

  @override
  String get homeLocalsBody =>
      'Every trip is hosted by a Cambodian guide who knows the stories, food and hidden corners of home.';

  @override
  String get openProfile => 'Open profile';

  @override
  String tripsFrom(String price) {
    return 'Trips from $price';
  }

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSearchHint => 'Search destinations or trips';

  @override
  String get exploreDestinations => 'Destinations';

  @override
  String get exploreTrips => 'Trips';

  @override
  String get filterAll => 'All';

  @override
  String destinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count destinations',
      one: '1 destination',
    );
    return '$_temp0';
  }

  @override
  String tripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String get noDestinationsFound => 'No destinations found';

  @override
  String get noTripsFound => 'No trips found';

  @override
  String get noResultsHint => 'Try a different search term or remove filters.';

  @override
  String get nothingHereYet => 'There is nothing to show here yet.';

  @override
  String get destinationNotFound => 'Destination not found';

  @override
  String get destinationNotFoundBody =>
      'It may have been removed. Please go back and try another destination.';

  @override
  String get travelInfo => 'Travel information';

  @override
  String get bestTimeToVisit => 'Best time to visit';

  @override
  String get suggestedStay => 'Suggested stay';

  @override
  String get gettingThere => 'Getting there';

  @override
  String get entry => 'Entry';

  @override
  String get highlights => 'Highlights';

  @override
  String get localTips => 'Local tips';

  @override
  String tripsAndExperiences(int count) {
    return 'Trips & experiences ($count)';
  }

  @override
  String get noTripsHere =>
      'No trips are available here yet. Save this destination and check back soon.';

  @override
  String saveDestination(String name) {
    return 'Save $name';
  }

  @override
  String unsaveDestination(String name) {
    return 'Remove $name from saved';
  }

  @override
  String photoOf(String name) {
    return 'Photo of $name';
  }

  @override
  String get tripNotAvailable => 'Trip not available';

  @override
  String get tripNotAvailableBody => 'This trip may no longer be offered.';

  @override
  String get duration => 'Duration';

  @override
  String get departure => 'Departure';

  @override
  String departureSchedule(String days, String time) {
    return '$days at $time';
  }

  @override
  String get groupSize => 'Group size';

  @override
  String upToTravellers(int count) {
    return 'Up to $count travellers';
  }

  @override
  String get languages => 'Languages';

  @override
  String hostedBy(String name) {
    return 'Hosted by $name';
  }

  @override
  String get localHostSample => 'Local host · sample profile';

  @override
  String get itinerary => 'Itinerary';

  @override
  String get whatsIncluded => 'What’s included';

  @override
  String get notIncluded => 'Not included';

  @override
  String get sampleListingNotice =>
      'Sample listing: prices, schedules and hosts are illustrative for this demo app.';

  @override
  String get bookNow => 'Book now';

  @override
  String get viewTrip => 'View trip';

  @override
  String tripSemantics(String title, String duration, String price) {
    return '$title. $duration. From $price per person.';
  }

  @override
  String get bookTitle => 'Book your trip';

  @override
  String stepLabel(int step, int total) {
    return 'STEP $step OF $total';
  }

  @override
  String stepSemantics(int step, int total, String title) {
    return 'Step $step of $total: $title';
  }

  @override
  String get stepTripDetails => 'Trip details';

  @override
  String get stepReview => 'Review and confirm';

  @override
  String get departureDate => 'Departure date';

  @override
  String departsInfo(String days, String time, String point) {
    return 'Departs $days at $time from $point.';
  }

  @override
  String durationAndTime(String duration, String time) {
    return '$duration · departs $time';
  }

  @override
  String get moreDates => 'More dates';

  @override
  String get chooseDateError => 'Please choose a departure date';

  @override
  String get travellers => 'Travellers';

  @override
  String get adults => 'Adults';

  @override
  String maxPerBooking(int count) {
    return 'Maximum $count per booking';
  }

  @override
  String get addTraveller => 'Add a traveller';

  @override
  String get removeTraveller => 'Remove a traveller';

  @override
  String adultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adults',
      one: '1 adult',
    );
    return '$_temp0';
  }

  @override
  String get leadTraveller => 'Lead traveller';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get phoneHint => '+855 12 345 678';

  @override
  String get specialRequests => 'Special requests (optional)';

  @override
  String get specialRequestsLabel => 'Special requests';

  @override
  String get specialRequestsHint =>
      'Dietary needs, accessibility, pick-up hotel…';

  @override
  String get saveToProfile => 'Save these details to my profile';

  @override
  String get storedOnDeviceOnly => 'Stored securely on this device only.';

  @override
  String get estimatedTotal => 'Estimated total';

  @override
  String get reviewBooking => 'Review booking';

  @override
  String get fixHighlighted => 'Please fix the highlighted fields.';

  @override
  String get validationNameRequired => 'Please enter your full name';

  @override
  String get validationNameTooShort => 'Name is too short';

  @override
  String get validationNameTooLong => 'Name must be 60 characters or fewer';

  @override
  String get validationEmailRequired => 'Please enter your email address';

  @override
  String get validationEmailInvalid =>
      'Enter a valid email, e.g. name@example.com';

  @override
  String get validationPhoneRequired => 'Please enter your phone number';

  @override
  String get validationPhoneInvalidChars =>
      'Use digits only, e.g. +855 12 345 678';

  @override
  String get validationPhoneLength => 'Phone number should have 8–15 digits';

  @override
  String validationTooLong(int max) {
    return 'Please keep this under $max characters';
  }

  @override
  String get yourDetails => 'Your details';

  @override
  String get priceSummary => 'Price summary';

  @override
  String get demoBookingNotice =>
      'Demo booking: this app is a student prototype. No payment will be taken and no reservation is made with any tour operator. Your booking is saved only on this device.';

  @override
  String get demoAcknowledge =>
      'I understand this is a demo booking, not a real reservation';

  @override
  String get continueToPayment => 'Choose payment method';

  @override
  String get paymentTitle => 'Demo payment';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentIntro => 'Choose a method to complete this demo booking.';

  @override
  String get paymentDemoNotice =>
      'Demo checkout only. No payment is processed, and no card or banking details are collected.';

  @override
  String get demoOnlyLabel => 'Demo only · no charge';

  @override
  String get paymentCard => 'Credit or debit card';

  @override
  String get paymentAbaPay => 'ABA Pay';

  @override
  String get paymentWingPay => 'Wing Pay';

  @override
  String get paymentCashPickup => 'Cash on pickup';

  @override
  String get confirmDemoBooking => 'Confirm demo booking';

  @override
  String get savingBooking => 'Saving booking';

  @override
  String get meetingPoint => 'Meeting point';

  @override
  String departureAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String priceLine(String price, String adults) {
    return '$price × $adults';
  }

  @override
  String serviceFee(int percent) {
    return 'Service fee (sample $percent%)';
  }

  @override
  String get total => 'Total';

  @override
  String get bookingSavedTitle => 'Demo booking saved';

  @override
  String get bookingSavedBody =>
      'Your trip has been added to My Bookings on this device.';

  @override
  String bookingReference(String reference) {
    return 'Reference  $reference';
  }

  @override
  String get bookingNotFound => 'Booking not found';

  @override
  String get bookingNotFoundBody => 'Check My Bookings for your saved trips.';

  @override
  String notRealReminder(String date) {
    return 'Reminder: this is not a real reservation and no payment was made. Booked on $date.';
  }

  @override
  String get tabUpcoming => 'Upcoming';

  @override
  String get tabPast => 'Past';

  @override
  String get tabCancelled => 'Cancelled';

  @override
  String tabWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get loadingBookings => 'Loading your bookings…';

  @override
  String get noUpcomingTitle => 'No upcoming trips';

  @override
  String get noUpcomingBody =>
      'When you book a trip it will appear here, ready for the big day.';

  @override
  String get findTrip => 'Find a trip';

  @override
  String get noPastTitle => 'No past trips yet';

  @override
  String get noPastBody =>
      'Completed trips will be kept here as your travel history.';

  @override
  String get noCancelledTitle => 'No cancelled bookings';

  @override
  String get noCancelledBody => 'Bookings you cancel will be listed here.';

  @override
  String get statusUpcoming => 'Upcoming · demo';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get tripUnavailable => 'Trip no longer available';

  @override
  String bookingCardSemantics(
    String title,
    String date,
    String status,
    String reference,
  ) {
    return '$title, $date, $status. Reference $reference.';
  }

  @override
  String get bookingDetailsTitle => 'Booking details';

  @override
  String bookedOn(String date) {
    return 'Booked $date';
  }

  @override
  String get demoStoredNotice =>
      'Demo booking stored on this device only. No payment was taken and no operator has been contacted.';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get cancelling => 'Cancelling…';

  @override
  String get cancelDialogTitle => 'Cancel this booking?';

  @override
  String get cancelDialogBody =>
      'The booking will move to Cancelled. This can’t be undone.';

  @override
  String get keepBooking => 'Keep booking';

  @override
  String get bookingCancelled => 'Booking cancelled.';

  @override
  String get bookingRemovedBody => 'It may have been removed from this device.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get addDetailsPrompt => 'Add your details to book faster';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get statUpcoming => 'Upcoming';

  @override
  String get statTripsTaken => 'Trips taken';

  @override
  String get statSaved => 'Saved';

  @override
  String get nextTrip => 'Next trip';

  @override
  String get upcomingTrip => 'Upcoming trip';

  @override
  String get accountSection => 'Account';

  @override
  String get personalDetails => 'Personal details';

  @override
  String get savedDestinations => 'Saved destinations';

  @override
  String get bookingHistory => 'Booking history';

  @override
  String get settings => 'Settings';

  @override
  String get privacyNotice =>
      'Your details are encrypted and stored only on this device. They are used to pre-fill booking forms. Never enter passwords or card numbers here.';

  @override
  String get homeCountry => 'Home country (optional)';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get nothingSavedTitle => 'Nothing saved yet';

  @override
  String get nothingSavedBody =>
      'Tap the heart on any destination to keep it here for later.';

  @override
  String get exploreDestinationsAction => 'Explore destinations';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutAndCredits => 'About & photo credits';

  @override
  String get resetData => 'Reset app data';

  @override
  String get resetDialogTitle => 'Reset app data?';

  @override
  String get resetDialogBody =>
      'This removes your profile details, saved destinations, demo bookings and settings from this device.';

  @override
  String get reset => 'Reset';

  @override
  String get dataReset => 'App data has been reset.';

  @override
  String versionFooter(String version) {
    return 'Cambodia Trip $version · Student prototype';
  }

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutBody =>
      'Discover Cambodia’s temples, islands and countryside, and travel with local hosts. Built with Flutter as a UI/UX project at the Royal University of Phnom Penh, based on the TripLocal concept.';

  @override
  String get prototypeNotice =>
      'This is a prototype. Trips, prices, hosts and ratings are sample data. Bookings are demos saved on this device: no payment is processed and no reservation is made.';

  @override
  String get photoCredits => 'Photo credits';

  @override
  String get photoCreditsBody =>
      'Destination photos are from Wikimedia Commons, used under their Creative Commons licences (resized).';

  @override
  String get openSourceLicences => 'Open-source licences';

  @override
  String get contentLanguageNote =>
      'Destination and trip descriptions are currently available in English only.';
}
