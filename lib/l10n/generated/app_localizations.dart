import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('km'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Cambodia Trip'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get navBookings;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @perPerson.
  ///
  /// In en, this message translates to:
  /// **' / person'**
  String get perPerson;

  /// No description provided for @perPersonSample.
  ///
  /// In en, this message translates to:
  /// **'per person · sample price'**
  String get perPersonSample;

  /// No description provided for @ratingSemantics.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String ratingSemantics(String rating);

  /// No description provided for @ratingWithReviewsSemantics.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5, {count} reviews'**
  String ratingWithReviewsSemantics(String rating, int count);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Please try again later.'**
  String get errorServer;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Some details aren’t valid. Please check and try again.'**
  String get errorValidation;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t read data saved on this device.'**
  String get errorStorage;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get errorUnexpected;

  /// No description provided for @catalogLoading.
  ///
  /// In en, this message translates to:
  /// **'Finding the best of Cambodia…'**
  String get catalogLoading;

  /// No description provided for @catalogErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load trips'**
  String get catalogErrorTitle;

  /// No description provided for @categoryTemples.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get categoryTemples;

  /// No description provided for @categoryBeaches.
  ///
  /// In en, this message translates to:
  /// **'Beaches'**
  String get categoryBeaches;

  /// No description provided for @categoryNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get categoryNature;

  /// No description provided for @categoryCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get categoryCity;

  /// No description provided for @categoryCulture.
  ///
  /// In en, this message translates to:
  /// **'Culture'**
  String get categoryCulture;

  /// No description provided for @weekdaysDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get weekdaysDaily;

  /// No description provided for @weekdaysWeekends.
  ///
  /// In en, this message translates to:
  /// **'Weekends'**
  String get weekdaysWeekends;

  /// No description provided for @travellerDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Traveller'**
  String get travellerDefaultName;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'សួស្តី · Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore Cambodia'**
  String get homeTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where will you go next?'**
  String get homeSubtitle;

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search temples, beaches, trips…'**
  String get homeSearchHint;

  /// No description provided for @homeFeatured.
  ///
  /// In en, this message translates to:
  /// **'Popular destinations'**
  String get homeFeatured;

  /// No description provided for @homePopularTrips.
  ///
  /// In en, this message translates to:
  /// **'Top experiences'**
  String get homePopularTrips;

  /// No description provided for @homeRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get homeRecommended;

  /// No description provided for @homeLocalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Travel with locals'**
  String get homeLocalsTitle;

  /// No description provided for @homeLocalsBody.
  ///
  /// In en, this message translates to:
  /// **'Every trip is hosted by a Cambodian guide who knows the stories, food and hidden corners of home.'**
  String get homeLocalsBody;

  /// No description provided for @openProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfile;

  /// No description provided for @tripsFrom.
  ///
  /// In en, this message translates to:
  /// **'Trips from {price}'**
  String tripsFrom(String price);

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search destinations or trips'**
  String get exploreSearchHint;

  /// No description provided for @exploreDestinations.
  ///
  /// In en, this message translates to:
  /// **'Destinations'**
  String get exploreDestinations;

  /// No description provided for @exploreTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get exploreTrips;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @destinationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 destination} other{{count} destinations}}'**
  String destinationCount(int count);

  /// No description provided for @tripCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trip} other{{count} trips}}'**
  String tripCount(int count);

  /// No description provided for @noDestinationsFound.
  ///
  /// In en, this message translates to:
  /// **'No destinations found'**
  String get noDestinationsFound;

  /// No description provided for @noTripsFound.
  ///
  /// In en, this message translates to:
  /// **'No trips found'**
  String get noTripsFound;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or remove filters.'**
  String get noResultsHint;

  /// No description provided for @nothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to show here yet.'**
  String get nothingHereYet;

  /// No description provided for @destinationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Destination not found'**
  String get destinationNotFound;

  /// No description provided for @destinationNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed. Please go back and try another destination.'**
  String get destinationNotFoundBody;

  /// No description provided for @travelInfo.
  ///
  /// In en, this message translates to:
  /// **'Travel information'**
  String get travelInfo;

  /// No description provided for @bestTimeToVisit.
  ///
  /// In en, this message translates to:
  /// **'Best time to visit'**
  String get bestTimeToVisit;

  /// No description provided for @suggestedStay.
  ///
  /// In en, this message translates to:
  /// **'Suggested stay'**
  String get suggestedStay;

  /// No description provided for @gettingThere.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get gettingThere;

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @highlights.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights;

  /// No description provided for @localTips.
  ///
  /// In en, this message translates to:
  /// **'Local tips'**
  String get localTips;

  /// No description provided for @tripsAndExperiences.
  ///
  /// In en, this message translates to:
  /// **'Trips & experiences ({count})'**
  String tripsAndExperiences(int count);

  /// No description provided for @noTripsHere.
  ///
  /// In en, this message translates to:
  /// **'No trips are available here yet. Save this destination and check back soon.'**
  String get noTripsHere;

  /// No description provided for @saveDestination.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String saveDestination(String name);

  /// No description provided for @unsaveDestination.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from saved'**
  String unsaveDestination(String name);

  /// No description provided for @photoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo of {name}'**
  String photoOf(String name);

  /// No description provided for @tripNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Trip not available'**
  String get tripNotAvailable;

  /// No description provided for @tripNotAvailableBody.
  ///
  /// In en, this message translates to:
  /// **'This trip may no longer be offered.'**
  String get tripNotAvailableBody;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @departure.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get departure;

  /// No description provided for @departureSchedule.
  ///
  /// In en, this message translates to:
  /// **'{days} at {time}'**
  String departureSchedule(String days, String time);

  /// No description provided for @groupSize.
  ///
  /// In en, this message translates to:
  /// **'Group size'**
  String get groupSize;

  /// No description provided for @upToTravellers.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} travellers'**
  String upToTravellers(int count);

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @hostedBy.
  ///
  /// In en, this message translates to:
  /// **'Hosted by {name}'**
  String hostedBy(String name);

  /// No description provided for @localHostSample.
  ///
  /// In en, this message translates to:
  /// **'Local host · sample profile'**
  String get localHostSample;

  /// No description provided for @itinerary.
  ///
  /// In en, this message translates to:
  /// **'Itinerary'**
  String get itinerary;

  /// No description provided for @whatsIncluded.
  ///
  /// In en, this message translates to:
  /// **'What’s included'**
  String get whatsIncluded;

  /// No description provided for @notIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included'**
  String get notIncluded;

  /// No description provided for @sampleListingNotice.
  ///
  /// In en, this message translates to:
  /// **'Sample listing: prices, schedules and hosts are illustrative for this demo app.'**
  String get sampleListingNotice;

  /// No description provided for @bookNow.
  ///
  /// In en, this message translates to:
  /// **'Book now'**
  String get bookNow;

  /// No description provided for @viewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get viewTrip;

  /// No description provided for @tripSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}. {duration}. From {price} per person.'**
  String tripSemantics(String title, String duration, String price);

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book your trip'**
  String get bookTitle;

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'STEP {step} OF {total}'**
  String stepLabel(int step, int total);

  /// No description provided for @stepSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {title}'**
  String stepSemantics(int step, int total, String title);

  /// No description provided for @stepTripDetails.
  ///
  /// In en, this message translates to:
  /// **'Trip details'**
  String get stepTripDetails;

  /// No description provided for @stepReview.
  ///
  /// In en, this message translates to:
  /// **'Review and confirm'**
  String get stepReview;

  /// No description provided for @departureDate.
  ///
  /// In en, this message translates to:
  /// **'Departure date'**
  String get departureDate;

  /// No description provided for @departsInfo.
  ///
  /// In en, this message translates to:
  /// **'Departs {days} at {time} from {point}.'**
  String departsInfo(String days, String time, String point);

  /// No description provided for @durationAndTime.
  ///
  /// In en, this message translates to:
  /// **'{duration} · departs {time}'**
  String durationAndTime(String duration, String time);

  /// No description provided for @moreDates.
  ///
  /// In en, this message translates to:
  /// **'More dates'**
  String get moreDates;

  /// No description provided for @chooseDateError.
  ///
  /// In en, this message translates to:
  /// **'Please choose a departure date'**
  String get chooseDateError;

  /// No description provided for @travellers.
  ///
  /// In en, this message translates to:
  /// **'Travellers'**
  String get travellers;

  /// No description provided for @adults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get adults;

  /// No description provided for @maxPerBooking.
  ///
  /// In en, this message translates to:
  /// **'Maximum {count} per booking'**
  String maxPerBooking(int count);

  /// No description provided for @addTraveller.
  ///
  /// In en, this message translates to:
  /// **'Add a traveller'**
  String get addTraveller;

  /// No description provided for @removeTraveller.
  ///
  /// In en, this message translates to:
  /// **'Remove a traveller'**
  String get removeTraveller;

  /// No description provided for @adultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 adult} other{{count} adults}}'**
  String adultCount(int count);

  /// No description provided for @leadTraveller.
  ///
  /// In en, this message translates to:
  /// **'Lead traveller'**
  String get leadTraveller;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'+855 12 345 678'**
  String get phoneHint;

  /// No description provided for @specialRequests.
  ///
  /// In en, this message translates to:
  /// **'Special requests (optional)'**
  String get specialRequests;

  /// No description provided for @specialRequestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Special requests'**
  String get specialRequestsLabel;

  /// No description provided for @specialRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Dietary needs, accessibility, pick-up hotel…'**
  String get specialRequestsHint;

  /// No description provided for @saveToProfile.
  ///
  /// In en, this message translates to:
  /// **'Save these details to my profile'**
  String get saveToProfile;

  /// No description provided for @storedOnDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Stored securely on this device only.'**
  String get storedOnDeviceOnly;

  /// No description provided for @estimatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Estimated total'**
  String get estimatedTotal;

  /// No description provided for @reviewBooking.
  ///
  /// In en, this message translates to:
  /// **'Review booking'**
  String get reviewBooking;

  /// No description provided for @fixHighlighted.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get fixHighlighted;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get validationNameRequired;

  /// No description provided for @validationNameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get validationNameTooShort;

  /// No description provided for @validationNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 60 characters or fewer'**
  String get validationNameTooLong;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email, e.g. name@example.com'**
  String get validationEmailInvalid;

  /// No description provided for @validationPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get validationPhoneRequired;

  /// No description provided for @validationPhoneInvalidChars.
  ///
  /// In en, this message translates to:
  /// **'Use digits only, e.g. +855 12 345 678'**
  String get validationPhoneInvalidChars;

  /// No description provided for @validationPhoneLength.
  ///
  /// In en, this message translates to:
  /// **'Phone number should have 8–15 digits'**
  String get validationPhoneLength;

  /// No description provided for @validationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Please keep this under {max} characters'**
  String validationTooLong(int max);

  /// No description provided for @yourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get yourDetails;

  /// No description provided for @priceSummary.
  ///
  /// In en, this message translates to:
  /// **'Price summary'**
  String get priceSummary;

  /// No description provided for @demoBookingNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo booking: this app is a student prototype. No payment will be taken and no reservation is made with any tour operator. Your booking is saved only on this device.'**
  String get demoBookingNotice;

  /// No description provided for @demoAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand this is a demo booking, not a real reservation'**
  String get demoAcknowledge;

  /// No description provided for @continueToPayment.
  ///
  /// In en, this message translates to:
  /// **'Choose payment method'**
  String get continueToPayment;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo payment'**
  String get paymentTitle;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @paymentIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a method to complete this demo booking.'**
  String get paymentIntro;

  /// No description provided for @paymentDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo checkout only. No payment is processed, and no card or banking details are collected.'**
  String get paymentDemoNotice;

  /// No description provided for @demoOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo only · no charge'**
  String get demoOnlyLabel;

  /// No description provided for @paymentCard.
  ///
  /// In en, this message translates to:
  /// **'Credit or debit card'**
  String get paymentCard;

  /// No description provided for @paymentAbaPay.
  ///
  /// In en, this message translates to:
  /// **'ABA Pay'**
  String get paymentAbaPay;

  /// No description provided for @paymentWingPay.
  ///
  /// In en, this message translates to:
  /// **'Wing Pay'**
  String get paymentWingPay;

  /// No description provided for @paymentCashPickup.
  ///
  /// In en, this message translates to:
  /// **'Cash on pickup'**
  String get paymentCashPickup;

  /// No description provided for @confirmDemoBooking.
  ///
  /// In en, this message translates to:
  /// **'Confirm demo booking'**
  String get confirmDemoBooking;

  /// No description provided for @savingBooking.
  ///
  /// In en, this message translates to:
  /// **'Saving booking'**
  String get savingBooking;

  /// No description provided for @meetingPoint.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get meetingPoint;

  /// No description provided for @departureAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String departureAt(String date, String time);

  /// No description provided for @priceLine.
  ///
  /// In en, this message translates to:
  /// **'{price} × {adults}'**
  String priceLine(String price, String adults);

  /// No description provided for @serviceFee.
  ///
  /// In en, this message translates to:
  /// **'Service fee (sample {percent}%)'**
  String serviceFee(int percent);

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @bookingSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo booking saved'**
  String get bookingSavedTitle;

  /// No description provided for @bookingSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Your trip has been added to My Bookings on this device.'**
  String get bookingSavedBody;

  /// No description provided for @bookingReference.
  ///
  /// In en, this message translates to:
  /// **'Reference  {reference}'**
  String bookingReference(String reference);

  /// No description provided for @bookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Booking not found'**
  String get bookingNotFound;

  /// No description provided for @bookingNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Check My Bookings for your saved trips.'**
  String get bookingNotFoundBody;

  /// No description provided for @notRealReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder: this is not a real reservation and no payment was made. Booked on {date}.'**
  String notRealReminder(String date);

  /// No description provided for @tabUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tabUpcoming;

  /// No description provided for @tabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tabPast;

  /// No description provided for @tabCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get tabCancelled;

  /// No description provided for @tabWithCount.
  ///
  /// In en, this message translates to:
  /// **'{label} ({count})'**
  String tabWithCount(String label, int count);

  /// No description provided for @loadingBookings.
  ///
  /// In en, this message translates to:
  /// **'Loading your bookings…'**
  String get loadingBookings;

  /// No description provided for @noUpcomingTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming trips'**
  String get noUpcomingTitle;

  /// No description provided for @noUpcomingBody.
  ///
  /// In en, this message translates to:
  /// **'When you book a trip it will appear here, ready for the big day.'**
  String get noUpcomingBody;

  /// No description provided for @findTrip.
  ///
  /// In en, this message translates to:
  /// **'Find a trip'**
  String get findTrip;

  /// No description provided for @noPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past trips yet'**
  String get noPastTitle;

  /// No description provided for @noPastBody.
  ///
  /// In en, this message translates to:
  /// **'Completed trips will be kept here as your travel history.'**
  String get noPastBody;

  /// No description provided for @noCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'No cancelled bookings'**
  String get noCancelledTitle;

  /// No description provided for @noCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'Bookings you cancel will be listed here.'**
  String get noCancelledBody;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming · demo'**
  String get statusUpcoming;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @tripUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Trip no longer available'**
  String get tripUnavailable;

  /// No description provided for @bookingCardSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title}, {date}, {status}. Reference {reference}.'**
  String bookingCardSemantics(
    String title,
    String date,
    String status,
    String reference,
  );

  /// No description provided for @bookingDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking details'**
  String get bookingDetailsTitle;

  /// No description provided for @bookedOn.
  ///
  /// In en, this message translates to:
  /// **'Booked {date}'**
  String bookedOn(String date);

  /// No description provided for @demoStoredNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo booking stored on this device only. No payment was taken and no operator has been contacted.'**
  String get demoStoredNotice;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @cancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get cancelling;

  /// No description provided for @cancelDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get cancelDialogTitle;

  /// No description provided for @cancelDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The booking will move to Cancelled. This can’t be undone.'**
  String get cancelDialogBody;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @bookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get bookingCancelled;

  /// No description provided for @bookingRemovedBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed from this device.'**
  String get bookingRemovedBody;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @addDetailsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add your details to book faster'**
  String get addDetailsPrompt;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @statUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statUpcoming;

  /// No description provided for @statTripsTaken.
  ///
  /// In en, this message translates to:
  /// **'Trips taken'**
  String get statTripsTaken;

  /// No description provided for @statSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get statSaved;

  /// No description provided for @nextTrip.
  ///
  /// In en, this message translates to:
  /// **'Next trip'**
  String get nextTrip;

  /// No description provided for @upcomingTrip.
  ///
  /// In en, this message translates to:
  /// **'Upcoming trip'**
  String get upcomingTrip;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get personalDetails;

  /// No description provided for @savedDestinations.
  ///
  /// In en, this message translates to:
  /// **'Saved destinations'**
  String get savedDestinations;

  /// No description provided for @bookingHistory.
  ///
  /// In en, this message translates to:
  /// **'Booking history'**
  String get bookingHistory;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your details are encrypted and stored only on this device. They are used to pre-fill booking forms. Never enter passwords or card numbers here.'**
  String get privacyNotice;

  /// No description provided for @homeCountry.
  ///
  /// In en, this message translates to:
  /// **'Home country (optional)'**
  String get homeCountry;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @nothingSavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get nothingSavedTitle;

  /// No description provided for @nothingSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any destination to keep it here for later.'**
  String get nothingSavedBody;

  /// No description provided for @exploreDestinationsAction.
  ///
  /// In en, this message translates to:
  /// **'Explore destinations'**
  String get exploreDestinationsAction;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @aboutAndCredits.
  ///
  /// In en, this message translates to:
  /// **'About & photo credits'**
  String get aboutAndCredits;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Reset app data'**
  String get resetData;

  /// No description provided for @resetDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset app data?'**
  String get resetDialogTitle;

  /// No description provided for @resetDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your profile details, saved destinations, demo bookings and settings from this device.'**
  String get resetDialogBody;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @dataReset.
  ///
  /// In en, this message translates to:
  /// **'App data has been reset.'**
  String get dataReset;

  /// No description provided for @versionFooter.
  ///
  /// In en, this message translates to:
  /// **'Cambodia Trip {version} · Student prototype'**
  String versionFooter(String version);

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Discover Cambodia’s temples, islands and countryside, and travel with local hosts. Built with Flutter as a UI/UX project at the Royal University of Phnom Penh, based on the TripLocal concept.'**
  String get aboutBody;

  /// No description provided for @prototypeNotice.
  ///
  /// In en, this message translates to:
  /// **'This is a prototype. Trips, prices, hosts and ratings are sample data. Bookings are demos saved on this device: no payment is processed and no reservation is made.'**
  String get prototypeNotice;

  /// No description provided for @photoCredits.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get photoCredits;

  /// No description provided for @photoCreditsBody.
  ///
  /// In en, this message translates to:
  /// **'Destination photos are from Wikimedia Commons, used under their Creative Commons licences (resized).'**
  String get photoCreditsBody;

  /// No description provided for @openSourceLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get openSourceLicences;

  /// No description provided for @contentLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Destination and trip descriptions are currently available in English only.'**
  String get contentLanguageNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'km'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'km':
      return AppLocalizationsKm();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
