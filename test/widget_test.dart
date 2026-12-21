import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_window/main.dart';
import 'package:study_window/models/study_models.dart';
import 'package:study_window/services/plan_service.dart';
import 'package:study_window/services/study_controller.dart';
import 'package:study_window/services/weather_service.dart';

void main() {
  testWidgets('dashboard, save and navigation flow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = StudyController(
      WeatherService(MockClient((_) async => http.Response("", 503))),
      PlanService(),
    );
    final hour = StudyHour(DateTime.utc(2026, 12, 19, 10), 23, 0, 4, 0);
    state.forecast = CityForecast(StudyCity.alexandria, [hour]);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: state, child: const StudyWindowApp()),
    );
    expect(find.text('Your study dashboard'), findsOneWidget);
    await tester.tap(find.text('Save this window'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save session'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Study session'), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore cities'), findsOneWidget);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Local mode'), findsOneWidget);
    state.dispose();
  });
}
