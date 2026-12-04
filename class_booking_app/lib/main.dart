import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'repositories/booking_repository.dart';
import 'screens/calendar_page.dart';
import 'services/booking_api_client.dart';
import 'styles/app_styles.dart';

void main() {
  const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );
  runApp(
    MyApp(
      repository: RestBookingRepository(
        apiClient: BookingApiClient(baseUrl: Uri.parse(apiBaseUrl)),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.repository});

  final BookingRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Class Booking App',
      home: HomeScreen(repository: repository),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.repository});

  final BookingRepository repository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _userIdController = TextEditingController(text: 'demo-user-1');
  String? _userIdError;

  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  void _login() {
    final userId = _userIdController.text.trim();
    if (userId.isEmpty) {
      setState(() {
        _userIdError = 'Enter a user ID';
      });
      return;
    }

    setState(() {
      _userIdError = null;
    });
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CalendarPage(repository: widget.repository, userId: userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/images/class_booking_logo.svg',
              width: 120,
              height: 120,
              semanticsLabel: 'Class Booking App logo',
            ),
            const SizedBox(height: 24),
            Text('Class Booking App', style: AppStyles.homeTitle),
            const SizedBox(height: 24),
            SizedBox(
              width: 240,
              child: TextField(
                controller: _userIdController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: 'User ID',
                  errorText: _userIdError,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _login(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _login,
              style: AppStyles.loginButton,
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
