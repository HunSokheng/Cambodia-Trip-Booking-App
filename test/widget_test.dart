import 'package:cambodia_trip_booking/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('app builds successfully', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.byType(CambodiaTripApp), findsOneWidget);
  });
}
