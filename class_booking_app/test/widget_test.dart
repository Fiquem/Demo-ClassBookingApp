import 'package:class_booking_app/main.dart';
import 'package:class_booking_app/models/class_offering.dart';
import 'package:class_booking_app/models/user_profile.dart';
import 'package:class_booking_app/repositories/booking_repository.dart';
import 'package:class_booking_app/screens/calendar_page.dart';
import 'package:class_booking_app/services/booking_api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('displays the home screen content and styles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(MyApp(repository: _FakeBookingRepository()));

    expect(find.bySemanticsLabel('Class Booking App logo'), findsOneWidget);
    expect(find.text('Class Booking App'), findsOneWidget);
    final title = tester.widget<Text>(find.text('Class Booking App'));
    expect(title.style?.fontSize, 36);
    expect(title.style?.fontWeight, FontWeight.bold);
    expect(title.style?.fontFamily, startsWith('PlayfairDisplay'));
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('Class Booking App'),
        matching: find.byType(Center),
      ),
      findsOneWidget,
    );
  });

  testWidgets('login opens the calendar page', (WidgetTester tester) async {
    final repository = _FakeBookingRepository();
    await tester.pumpWidget(MyApp(repository: repository));

    await tester.enterText(find.byType(TextField), 'demo-user-2');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(repository.loadedUserId, 'demo-user-2');
    expect(find.text('Available Classes'), findsOneWidget);
    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('only available dates can show classes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarPage(
          repository: _FakeBookingRepository(),
          userId: 'demo-user-1',
          referenceDate: DateTime(2026, 12, 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final calendar = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(calendar.selectableDayPredicate!(DateTime(2026, 12, 8)), isTrue);
    expect(calendar.selectableDayPredicate!(DateTime(2026, 12, 9)), isFalse);
    expect(find.text('Morning Yoga'), findsNothing);

    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();

    expect(find.text('Morning Yoga'), findsOneWidget);
    expect(find.text('Pilates Fundamentals'), findsOneWidget);
  });

  testWidgets('bottom navigation opens booked classes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarPage(
          repository: _FakeBookingRepository(),
          userId: 'demo-user-1',
          referenceDate: DateTime(2026, 12, 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Book Class'), findsOneWidget);
    expect(find.text('My Classes'), findsOneWidget);

    await tester.tap(find.text('My Classes'));
    await tester.pumpAndSettle();

    expect(find.text('No classes booked yet'), findsOneWidget);
    expect(
      find.text('Book a class from the calendar to see it here.'),
      findsOneWidget,
    );
  });

  testWidgets('confirmed bookings appear in the class list', (
    WidgetTester tester,
  ) async {
    final repository = _FakeBookingRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarPage(
          repository: repository,
          userId: 'demo-user-1',
          referenceDate: DateTime(2026, 12, 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('8'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning Yoga'));
    await tester.pumpAndSettle();

    expect(find.text('Book this class?'), findsOneWidget);
    expect(
      find.text('Would you like to book Morning Yoga at 9:00 AM?'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Book'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Classes'));
    await tester.pumpAndSettle();

    expect(find.text('Morning Yoga'), findsOneWidget);
    expect(find.text('8/12/2026 - 9:00 AM'), findsOneWidget);
    expect(repository.bookedClassIds, contains('morning-yoga-2026-12-08'));
  });

  testWidgets('profile icon opens the user profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarPage(
          repository: _FakeBookingRepository(),
          userId: 'demo-user-1',
          referenceDate: DateTime(2026, 12, 4),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Alex Morgan'), findsOneWidget);
    expect(find.text('alex.morgan@example.com'), findsOneWidget);
    expect(find.text('15 June 1992'), findsOneWidget);
  });

  test('REST repository loads classes and persists bookings', () async {
    SharedPreferences.setMockInitialValues({});
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      if (request.url.path.startsWith('/api/users/')) {
        final userId = request.url.pathSegments.last;
        return http.Response(
          '''
          {
            "data": {
              "id": "$userId",
              "fullName": "Alex Morgan",
              "email": "alex.morgan@example.com",
              "dateOfBirth": "1992-06-15"
            }
          }
          ''',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      if (request.url.path == '/api/classes') {
        return http.Response(
          '''
        {
          "data": [
            {
              "id": "morning-yoga-2026-12-08",
              "name": "Morning Yoga",
              "startsAt": "2026-12-08T09:00:00"
            }
          ]
        }
        ''',
          200,
          headers: {'content-type': 'application/json'},
        );
      }
      return http.Response('{"error":"Not found"}', 404);
    });
    final repository = RestBookingRepository(
      apiClient: BookingApiClient(
        baseUrl: Uri.parse('http://localhost:8080'),
        client: client,
      ),
    );

    final initialData = await repository.load('demo-user-1');
    expect(initialData.profile.id, 'demo-user-1');
    expect(initialData.profile.fullName, 'Alex Morgan');
    expect(initialData.classes, hasLength(1));
    expect(initialData.bookedClassIds, isEmpty);

    await repository.saveBookedClassIds('demo-user-1', {
      'morning-yoga-2026-12-08',
    });
    final reloadedData = await repository.load('demo-user-1');
    final secondUserData = await repository.load('demo-user-2');

    expect(reloadedData.bookedClassIds, contains('morning-yoga-2026-12-08'));
    expect(secondUserData.bookedClassIds, isEmpty);
  });
}

class _FakeBookingRepository implements BookingRepository {
  final Set<String> bookedClassIds = {};
  String? loadedUserId;

  final UserProfile profile = UserProfile(
    id: 'demo-user-1',
    fullName: 'Alex Morgan',
    email: 'alex.morgan@example.com',
    dateOfBirth: DateTime(1992, 6, 15),
  );

  late final List<ClassOffering> classes = [
    ClassOffering(
      id: 'morning-yoga-2026-12-08',
      name: 'Morning Yoga',
      startsAt: DateTime(2026, 12, 8, 9),
    ),
    ClassOffering(
      id: 'pilates-fundamentals-2026-12-08',
      name: 'Pilates Fundamentals',
      startsAt: DateTime(2026, 12, 8, 18),
    ),
    ClassOffering(
      id: 'hiit-express-2026-12-18',
      name: 'HIIT Express',
      startsAt: DateTime(2026, 12, 18, 12, 30),
    ),
    ClassOffering(
      id: 'evening-spin-2026-12-26',
      name: 'Evening Spin',
      startsAt: DateTime(2026, 12, 26, 17, 30),
    ),
    ClassOffering(
      id: 'restorative-yoga-2026-12-26',
      name: 'Restorative Yoga',
      startsAt: DateTime(2026, 12, 26, 19),
    ),
  ];

  @override
  Future<BookingData> load(String userId) async {
    loadedUserId = userId;
    return BookingData(
      profile: profile,
      classes: classes,
      bookedClassIds: Set.unmodifiable(bookedClassIds),
    );
  }

  @override
  Future<void> saveBookedClassIds(String userId, Set<String> classIds) async {
    loadedUserId = userId;
    bookedClassIds
      ..clear()
      ..addAll(classIds);
  }
}
