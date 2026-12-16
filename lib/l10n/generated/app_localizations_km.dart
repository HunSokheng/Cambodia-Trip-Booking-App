// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appTitle => 'ដំណើរកម្សាន្តកម្ពុជា';

  @override
  String get navHome => 'ទំព័រដើម';

  @override
  String get navExplore => 'រុករក';

  @override
  String get navBookings => 'ការកក់របស់ខ្ញុំ';

  @override
  String get navProfile => 'ប្រវត្តិរូប';

  @override
  String get retry => 'ព្យាយាមម្ដងទៀត';

  @override
  String get seeAll => 'មើលទាំងអស់';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get close => 'បិទ';

  @override
  String get edit => 'កែសម្រួល';

  @override
  String get loading => 'កំពុងផ្ទុក…';

  @override
  String get search => 'ស្វែងរក';

  @override
  String get clearSearch => 'សម្អាតការស្វែងរក';

  @override
  String get clearFilters => 'សម្អាតតម្រង';

  @override
  String get perPerson => ' / នាក់';

  @override
  String get perPersonSample => 'ក្នុងម្នាក់ · តម្លៃគំរូ';

  @override
  String ratingSemantics(String rating) {
    return 'ទទួលបាន $rating លើ 5';
  }

  @override
  String ratingWithReviewsSemantics(String rating, int count) {
    return 'ទទួលបាន $rating លើ 5, មតិយោបល់ $count';
  }

  @override
  String get errorTitle => 'មានបញ្ហាកើតឡើង';

  @override
  String get errorNetwork =>
      'គ្មានការតភ្ជាប់អ៊ីនធឺណិត។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្ដងទៀត។';

  @override
  String get errorServer => 'ម៉ាស៊ីនមេមានបញ្ហា។ សូមព្យាយាមម្ដងទៀតនៅពេលក្រោយ។';

  @override
  String get errorUnauthorized => 'វគ្គរបស់អ្នកបានផុតកំណត់។ សូមចូលម្ដងទៀត។';

  @override
  String get errorNotFound => 'យើងរកមិនឃើញអ្វីដែលអ្នកកំពុងស្វែងរកទេ។';

  @override
  String get errorValidation =>
      'ព័ត៌មានមួយចំនួនមិនត្រឹមត្រូវ។ សូមពិនិត្យ ហើយព្យាយាមម្ដងទៀត។';

  @override
  String get errorStorage =>
      'យើងមិនអាចអានទិន្នន័យដែលបានរក្សាទុកនៅលើឧបករណ៍នេះបានទេ។';

  @override
  String get errorUnexpected => 'មានបញ្ហាមិនរំពឹងទុកកើតឡើង។ សូមព្យាយាមម្ដងទៀត។';

  @override
  String get catalogLoading => 'កំពុងស្វែងរកកន្លែងល្អៗបំផុតនៅកម្ពុជា…';

  @override
  String get catalogErrorTitle => 'មិនអាចផ្ទុកដំណើរកម្សាន្តបានទេ';

  @override
  String get categoryTemples => 'ប្រាសាទ';

  @override
  String get categoryBeaches => 'ឆ្នេរ';

  @override
  String get categoryNature => 'ធម្មជាតិ';

  @override
  String get categoryCity => 'ទីក្រុង';

  @override
  String get categoryCulture => 'វប្បធម៌';

  @override
  String get weekdaysDaily => 'រៀងរាល់ថ្ងៃ';

  @override
  String get weekdaysWeekends => 'ចុងសប្ដាហ៍';

  @override
  String get travellerDefaultName => 'អ្នកដំណើរ';

  @override
  String homeGreeting(String name) {
    return 'សួស្តី $name';
  }

  @override
  String get homeTitle => 'រុករកប្រទេសកម្ពុជា';

  @override
  String get homeSubtitle => 'តើអ្នកចង់ទៅណាបន្ទាប់?';

  @override
  String get homeSearchHint => 'ស្វែងរកប្រាសាទ ឆ្នេរ ដំណើរកម្សាន្ត…';

  @override
  String get homeFeatured => 'គោលដៅពេញនិយម';

  @override
  String get homePopularTrips => 'បទពិសោធន៍ពេញនិយម';

  @override
  String get homeRecommended => 'ណែនាំសម្រាប់អ្នក';

  @override
  String get homeLocalsTitle => 'ធ្វើដំណើរជាមួយអ្នកស្រុក';

  @override
  String get homeLocalsBody =>
      'ដំណើរកម្សាន្តនីមួយៗដឹកនាំដោយមគ្គុទ្ទេសក៍ខ្មែរ ដែលស្គាល់រឿងរ៉ាវ ម្ហូបអាហារ និងកន្លែងលាក់កំបាំងនៃស្រុកកំណើត។';

  @override
  String get openProfile => 'បើកប្រវត្តិរូប';

  @override
  String tripsFrom(String price) {
    return 'ដំណើរកម្សាន្តចាប់ពី $price';
  }

  @override
  String get exploreTitle => 'រុករក';

  @override
  String get exploreSearchHint => 'ស្វែងរកគោលដៅ ឬដំណើរកម្សាន្ត';

  @override
  String get exploreDestinations => 'គោលដៅ';

  @override
  String get exploreTrips => 'ដំណើរកម្សាន្ត';

  @override
  String get filterAll => 'ទាំងអស់';

  @override
  String destinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'គោលដៅចំនួន $count',
    );
    return '$_temp0';
  }

  @override
  String tripCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ដំណើរកម្សាន្តចំនួន $count',
    );
    return '$_temp0';
  }

  @override
  String get noDestinationsFound => 'រកមិនឃើញគោលដៅ';

  @override
  String get noTripsFound => 'រកមិនឃើញដំណើរកម្សាន្ត';

  @override
  String get noResultsHint => 'សូមសាកល្បងពាក្យស្វែងរកផ្សេង ឬដកតម្រងចេញ។';

  @override
  String get nothingHereYet => 'មិនទាន់មានអ្វីបង្ហាញនៅទីនេះទេ។';

  @override
  String get destinationNotFound => 'រកមិនឃើញគោលដៅ';

  @override
  String get destinationNotFoundBody =>
      'វាប្រហែលជាត្រូវបានដកចេញ។ សូមត្រឡប់ក្រោយ ហើយសាកល្បងគោលដៅផ្សេង។';

  @override
  String get travelInfo => 'ព័ត៌មានធ្វើដំណើរ';

  @override
  String get bestTimeToVisit => 'ពេលវេលាល្អបំផុតសម្រាប់ទស្សនា';

  @override
  String get suggestedStay => 'រយៈពេលស្នាក់នៅដែលណែនាំ';

  @override
  String get gettingThere => 'របៀបធ្វើដំណើរទៅដល់';

  @override
  String get entry => 'ការចូលទស្សនា';

  @override
  String get highlights => 'ចំណុចលេចធ្លោ';

  @override
  String get localTips => 'គន្លឹះពីអ្នកស្រុក';

  @override
  String tripsAndExperiences(int count) {
    return 'ដំណើរកម្សាន្ត និងបទពិសោធន៍ ($count)';
  }

  @override
  String get noTripsHere =>
      'មិនទាន់មានដំណើរកម្សាន្តនៅទីនេះនៅឡើយទេ។ រក្សាទុកគោលដៅនេះ ហើយត្រឡប់មកមើលម្ដងទៀត។';

  @override
  String saveDestination(String name) {
    return 'រក្សាទុក $name';
  }

  @override
  String unsaveDestination(String name) {
    return 'ដក $name ចេញពីបញ្ជីរក្សាទុក';
  }

  @override
  String photoOf(String name) {
    return 'រូបថត $name';
  }

  @override
  String get tripNotAvailable => 'ដំណើរកម្សាន្តមិនមានទេ';

  @override
  String get tripNotAvailableBody => 'ដំណើរកម្សាន្តនេះប្រហែលជាលែងផ្ដល់ជូនហើយ។';

  @override
  String get duration => 'រយៈពេល';

  @override
  String get departure => 'ការចេញដំណើរ';

  @override
  String departureSchedule(String days, String time) {
    return '$days ម៉ោង $time';
  }

  @override
  String get groupSize => 'ទំហំក្រុម';

  @override
  String upToTravellers(int count) {
    return 'រហូតដល់ $count នាក់';
  }

  @override
  String get languages => 'ភាសា';

  @override
  String hostedBy(String name) {
    return 'ដឹកនាំដោយ $name';
  }

  @override
  String get localHostSample => 'មគ្គុទ្ទេសក៍ក្នុងស្រុក · ប្រវត្តិរូបគំរូ';

  @override
  String get itinerary => 'កម្មវិធីធ្វើដំណើរ';

  @override
  String get whatsIncluded => 'អ្វីដែលរួមបញ្ចូល';

  @override
  String get notIncluded => 'មិនរួមបញ្ចូល';

  @override
  String get sampleListingNotice =>
      'ការផ្សាយគំរូ៖ តម្លៃ កាលវិភាគ និងមគ្គុទ្ទេសក៍ ជាឧទាហរណ៍សម្រាប់កម្មវិធីសាកល្បងនេះប៉ុណ្ណោះ។';

  @override
  String get bookNow => 'កក់ឥឡូវ';

  @override
  String get viewTrip => 'មើលដំណើរកម្សាន្ត';

  @override
  String tripSemantics(String title, String duration, String price) {
    return '$title។ $duration។ ចាប់ពី $price ក្នុងម្នាក់។';
  }

  @override
  String get bookTitle => 'កក់ដំណើរកម្សាន្តរបស់អ្នក';

  @override
  String stepLabel(int step, int total) {
    return 'ជំហាន $step នៃ $total';
  }

  @override
  String stepSemantics(int step, int total, String title) {
    return 'ជំហាន $step នៃ $total៖ $title';
  }

  @override
  String get stepTripDetails => 'ព័ត៌មានលម្អិតដំណើរកម្សាន្ត';

  @override
  String get stepReview => 'ពិនិត្យ និងបញ្ជាក់';

  @override
  String get departureDate => 'កាលបរិច្ឆេទចេញដំណើរ';

  @override
  String departsInfo(String days, String time, String point) {
    return 'ចេញដំណើរ $days ម៉ោង $time ពី $point។';
  }

  @override
  String durationAndTime(String duration, String time) {
    return '$duration · ចេញដំណើរម៉ោង $time';
  }

  @override
  String get moreDates => 'កាលបរិច្ឆេទផ្សេងទៀត';

  @override
  String get chooseDateError => 'សូមជ្រើសរើសកាលបរិច្ឆេទចេញដំណើរ';

  @override
  String get travellers => 'អ្នកដំណើរ';

  @override
  String get adults => 'មនុស្សពេញវ័យ';

  @override
  String maxPerBooking(int count) {
    return 'អតិបរមា $count នាក់ក្នុងមួយការកក់';
  }

  @override
  String get addTraveller => 'បន្ថែមអ្នកដំណើរ';

  @override
  String get removeTraveller => 'ដកអ្នកដំណើរ';

  @override
  String adultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'មនុស្សពេញវ័យ $count នាក់',
    );
    return '$_temp0';
  }

  @override
  String get leadTraveller => 'អ្នកដំណើរតំណាង';

  @override
  String get fullName => 'ឈ្មោះពេញ';

  @override
  String get email => 'អ៊ីមែល';

  @override
  String get phone => 'លេខទូរស័ព្ទ';

  @override
  String get phoneHint => '+855 12 345 678';

  @override
  String get specialRequests => 'សំណើពិសេស (ស្រេចចិត្ត)';

  @override
  String get specialRequestsLabel => 'សំណើពិសេស';

  @override
  String get specialRequestsHint =>
      'តម្រូវការអាហារ ភាពងាយស្រួល សណ្ឋាគារសម្រាប់មកទទួល…';

  @override
  String get saveToProfile => 'រក្សាទុកព័ត៌មាននេះក្នុងប្រវត្តិរូបរបស់ខ្ញុំ';

  @override
  String get storedOnDeviceOnly =>
      'រក្សាទុកដោយសុវត្ថិភាពនៅលើឧបករណ៍នេះតែប៉ុណ្ណោះ។';

  @override
  String get estimatedTotal => 'សរុបប៉ាន់ស្មាន';

  @override
  String get reviewBooking => 'ពិនិត្យការកក់';

  @override
  String get fixHighlighted => 'សូមកែប្រអប់ដែលបានសម្គាល់។';

  @override
  String get validationNameRequired => 'សូមបញ្ចូលឈ្មោះពេញរបស់អ្នក';

  @override
  String get validationNameTooShort => 'ឈ្មោះខ្លីពេក';

  @override
  String get validationNameTooLong => 'ឈ្មោះត្រូវមិនលើសពី 60 តួអក្សរ';

  @override
  String get validationEmailRequired => 'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែលរបស់អ្នក';

  @override
  String get validationEmailInvalid =>
      'សូមបញ្ចូលអ៊ីមែលត្រឹមត្រូវ ឧ. name@example.com';

  @override
  String get validationPhoneRequired => 'សូមបញ្ចូលលេខទូរស័ព្ទរបស់អ្នក';

  @override
  String get validationPhoneInvalidChars => 'សូមប្រើតែលេខ ឧ. +855 12 345 678';

  @override
  String get validationPhoneLength => 'លេខទូរស័ព្ទគួរមាន 8–15 ខ្ទង់';

  @override
  String validationTooLong(int max) {
    return 'សូមសរសេរមិនឲ្យលើសពី $max តួអក្សរ';
  }

  @override
  String get yourDetails => 'ព័ត៌មានរបស់អ្នក';

  @override
  String get priceSummary => 'សេចក្ដីសង្ខេបតម្លៃ';

  @override
  String get demoBookingNotice =>
      'ការកក់សាកល្បង៖ កម្មវិធីនេះជាគំរូរបស់និស្សិត។ មិនមានការទូទាត់ប្រាក់ ហើយក៏មិនមានការកក់ជាមួយក្រុមហ៊ុនទេសចរណ៍ណាមួយដែរ។ ការកក់របស់អ្នកត្រូវបានរក្សាទុកតែនៅលើឧបករណ៍នេះប៉ុណ្ណោះ។';

  @override
  String get demoAcknowledge =>
      'ខ្ញុំយល់ថានេះជាការកក់សាកល្បង មិនមែនជាការកក់ពិតប្រាកដទេ';

  @override
  String get continueToPayment => 'ជ្រើសរើសវិធីបង់ប្រាក់';

  @override
  String get paymentTitle => 'ការទូទាត់សាកល្បង';

  @override
  String get paymentMethod => 'វិធីបង់ប្រាក់';

  @override
  String get paymentIntro => 'ជ្រើសរើសវិធីមួយដើម្បីបញ្ចប់ការកក់សាកល្បងនេះ។';

  @override
  String get paymentDemoNotice =>
      'ការទូទាត់សាកល្បងប៉ុណ្ណោះ។ មិនមានការទូទាត់ប្រាក់ ឬការប្រមូលព័ត៌មានកាត និងធនាគារទេ។';

  @override
  String get demoOnlyLabel => 'សាកល្បងប៉ុណ្ណោះ · មិនគិតប្រាក់';

  @override
  String get paymentCard => 'កាតឥណទាន ឬឥណពន្ធ';

  @override
  String get paymentAbaPay => 'ABA Pay';

  @override
  String get paymentWingPay => 'Wing Pay';

  @override
  String get paymentCashPickup => 'សាច់ប្រាក់ពេលមកទទួល';

  @override
  String get confirmDemoBooking => 'បញ្ជាក់ការកក់សាកល្បង';

  @override
  String get savingBooking => 'កំពុងរក្សាទុកការកក់';

  @override
  String get meetingPoint => 'ទីតាំងជួបជុំ';

  @override
  String departureAt(String date, String time) {
    return '$date ម៉ោង $time';
  }

  @override
  String priceLine(String price, String adults) {
    return '$price × $adults';
  }

  @override
  String serviceFee(int percent) {
    return 'ថ្លៃសេវា (គំរូ $percent%)';
  }

  @override
  String get total => 'សរុប';

  @override
  String get bookingSavedTitle => 'បានរក្សាទុកការកក់សាកល្បង';

  @override
  String get bookingSavedBody =>
      'ដំណើរកម្សាន្តរបស់អ្នកត្រូវបានបន្ថែមទៅក្នុង «ការកក់របស់ខ្ញុំ» នៅលើឧបករណ៍នេះ។';

  @override
  String bookingReference(String reference) {
    return 'លេខយោង  $reference';
  }

  @override
  String get bookingNotFound => 'រកមិនឃើញការកក់';

  @override
  String get bookingNotFoundBody =>
      'សូមពិនិត្យ «ការកក់របស់ខ្ញុំ» សម្រាប់ដំណើរកម្សាន្តដែលបានរក្សាទុក។';

  @override
  String notRealReminder(String date) {
    return 'សូមចងចាំ៖ នេះមិនមែនជាការកក់ពិតប្រាកដទេ ហើយមិនមានការទូទាត់ប្រាក់ឡើយ។ បានកក់នៅ $date។';
  }

  @override
  String get tabUpcoming => 'នាពេលខាងមុខ';

  @override
  String get tabPast => 'កន្លងមក';

  @override
  String get tabCancelled => 'បានលុបចោល';

  @override
  String tabWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get loadingBookings => 'កំពុងផ្ទុកការកក់របស់អ្នក…';

  @override
  String get noUpcomingTitle => 'មិនមានដំណើរកម្សាន្តនាពេលខាងមុខ';

  @override
  String get noUpcomingBody => 'នៅពេលអ្នកកក់ដំណើរកម្សាន្ត វានឹងបង្ហាញនៅទីនេះ។';

  @override
  String get findTrip => 'ស្វែងរកដំណើរកម្សាន្ត';

  @override
  String get noPastTitle => 'មិនទាន់មានដំណើរកម្សាន្តកន្លងមក';

  @override
  String get noPastBody =>
      'ដំណើរកម្សាន្តដែលបានបញ្ចប់នឹងត្រូវរក្សាទុកនៅទីនេះជាប្រវត្តិធ្វើដំណើររបស់អ្នក។';

  @override
  String get noCancelledTitle => 'មិនមានការកក់ដែលបានលុបចោល';

  @override
  String get noCancelledBody => 'ការកក់ដែលអ្នកលុបចោលនឹងបង្ហាញនៅទីនេះ។';

  @override
  String get statusUpcoming => 'នាពេលខាងមុខ · សាកល្បង';

  @override
  String get statusCompleted => 'បានបញ្ចប់';

  @override
  String get statusCancelled => 'បានលុបចោល';

  @override
  String get tripUnavailable => 'ដំណើរកម្សាន្តលែងមានទៀតហើយ';

  @override
  String bookingCardSemantics(
    String title,
    String date,
    String status,
    String reference,
  ) {
    return '$title, $date, $status។ លេខយោង $reference។';
  }

  @override
  String get bookingDetailsTitle => 'ព័ត៌មានលម្អិតការកក់';

  @override
  String bookedOn(String date) {
    return 'បានកក់ $date';
  }

  @override
  String get demoStoredNotice =>
      'ការកក់សាកល្បងរក្សាទុកតែនៅលើឧបករណ៍នេះ។ មិនមានការទូទាត់ប្រាក់ ហើយមិនបានទាក់ទងក្រុមហ៊ុនណាមួយទេ។';

  @override
  String get cancelBooking => 'លុបចោលការកក់';

  @override
  String get cancelling => 'កំពុងលុបចោល…';

  @override
  String get cancelDialogTitle => 'លុបចោលការកក់នេះមែនទេ?';

  @override
  String get cancelDialogBody =>
      'ការកក់នឹងត្រូវផ្លាស់ទៅ «បានលុបចោល»។ សកម្មភាពនេះមិនអាចត្រឡប់វិញបានទេ។';

  @override
  String get keepBooking => 'រក្សាការកក់';

  @override
  String get bookingCancelled => 'បានលុបចោលការកក់។';

  @override
  String get bookingRemovedBody => 'វាប្រហែលជាត្រូវបានលុបចេញពីឧបករណ៍នេះ។';

  @override
  String get profileTitle => 'ប្រវត្តិរូប';

  @override
  String get addDetailsPrompt => 'បន្ថែមព័ត៌មានរបស់អ្នក ដើម្បីកក់បានលឿនជាងមុន';

  @override
  String get editProfile => 'កែសម្រួលប្រវត្តិរូប';

  @override
  String get statUpcoming => 'នាពេលខាងមុខ';

  @override
  String get statTripsTaken => 'ដំណើរបានធ្វើ';

  @override
  String get statSaved => 'បានរក្សាទុក';

  @override
  String get nextTrip => 'ដំណើរកម្សាន្តបន្ទាប់';

  @override
  String get upcomingTrip => 'ដំណើរកម្សាន្តនាពេលខាងមុខ';

  @override
  String get accountSection => 'គណនី';

  @override
  String get personalDetails => 'ព័ត៌មានផ្ទាល់ខ្លួន';

  @override
  String get savedDestinations => 'គោលដៅដែលបានរក្សាទុក';

  @override
  String get bookingHistory => 'ប្រវត្តិការកក់';

  @override
  String get settings => 'ការកំណត់';

  @override
  String get privacyNotice =>
      'ព័ត៌មានរបស់អ្នកត្រូវបានអ៊ិនគ្រីប និងរក្សាទុកតែនៅលើឧបករណ៍នេះ។ វាត្រូវបានប្រើដើម្បីបំពេញទម្រង់កក់ដោយស្វ័យប្រវត្តិ។ កុំបញ្ចូលពាក្យសម្ងាត់ ឬលេខកាតនៅទីនេះ។';

  @override
  String get homeCountry => 'ប្រទេសកំណើត (ស្រេចចិត្ត)';

  @override
  String get profileSaved => 'បានរក្សាទុកប្រវត្តិរូប។';

  @override
  String get nothingSavedTitle => 'មិនទាន់មានអ្វីរក្សាទុក';

  @override
  String get nothingSavedBody =>
      'ចុចរូបបេះដូងលើគោលដៅណាមួយ ដើម្បីរក្សាទុកវានៅទីនេះសម្រាប់ពេលក្រោយ។';

  @override
  String get exploreDestinationsAction => 'រុករកគោលដៅ';

  @override
  String get appearance => 'រូបរាង';

  @override
  String get themeSystem => 'តាមប្រព័ន្ធ';

  @override
  String get themeLight => 'ភ្លឺ';

  @override
  String get themeDark => 'ងងឹត';

  @override
  String get language => 'ភាសា';

  @override
  String get languageSystem => 'តាមប្រព័ន្ធ';

  @override
  String get aboutSection => 'អំពី';

  @override
  String get aboutAndCredits => 'អំពី និងឥណទានរូបថត';

  @override
  String get resetData => 'កំណត់ទិន្នន័យកម្មវិធីឡើងវិញ';

  @override
  String get resetDialogTitle => 'កំណត់ទិន្នន័យកម្មវិធីឡើងវិញមែនទេ?';

  @override
  String get resetDialogBody =>
      'សកម្មភាពនេះនឹងលុបព័ត៌មានប្រវត្តិរូប គោលដៅដែលបានរក្សាទុក ការកក់សាកល្បង និងការកំណត់ ចេញពីឧបករណ៍នេះ។';

  @override
  String get reset => 'កំណត់ឡើងវិញ';

  @override
  String get dataReset => 'បានកំណត់ទិន្នន័យកម្មវិធីឡើងវិញ។';

  @override
  String versionFooter(String version) {
    return 'ដំណើរកម្សាន្តកម្ពុជា $version · គំរូរបស់និស្សិត';
  }

  @override
  String get aboutTitle => 'អំពី';

  @override
  String get aboutBody =>
      'ស្វែងយល់ពីប្រាសាទ កោះ និងជនបទរបស់កម្ពុជា ហើយធ្វើដំណើរជាមួយមគ្គុទ្ទេសក៍ក្នុងស្រុក។ បង្កើតឡើងដោយប្រើ Flutter ជាគម្រោង UI/UX នៅសាកលវិទ្យាល័យភូមិន្ទភ្នំពេញ ផ្អែកលើគំនិត TripLocal។';

  @override
  String get prototypeNotice =>
      'នេះជាកម្មវិធីគំរូ។ ដំណើរកម្សាន្ត តម្លៃ មគ្គុទ្ទេសក៍ និងការវាយតម្លៃ ជាទិន្នន័យគំរូ។ ការកក់គឺជាការសាកល្បងដែលរក្សាទុកនៅលើឧបករណ៍នេះ៖ មិនមានការទូទាត់ប្រាក់ និងមិនមានការកក់ពិតប្រាកដទេ។';

  @override
  String get photoCredits => 'ឥណទានរូបថត';

  @override
  String get photoCreditsBody =>
      'រូបថតគោលដៅមកពី Wikimedia Commons ប្រើប្រាស់ក្រោមអាជ្ញាប័ណ្ណ Creative Commons (បានប្ដូរទំហំ)។';

  @override
  String get openSourceLicences => 'អាជ្ញាប័ណ្ណកូដចំហ';

  @override
  String get contentLanguageNote =>
      'ការពិពណ៌នាគោលដៅ និងដំណើរកម្សាន្ត បច្ចុប្បន្នមានតែជាភាសាអង់គ្លេសប៉ុណ្ណោះ។';
}
