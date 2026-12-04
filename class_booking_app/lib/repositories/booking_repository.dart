import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/class_offering.dart';
import '../models/user_profile.dart';
import '../services/booking_api_client.dart';

class BookingData {
  const BookingData({
    required this.profile,
    required this.classes,
    required this.bookedClassIds,
  });

  final UserProfile profile;
  final List<ClassOffering> classes;
  final Set<String> bookedClassIds;
}

abstract interface class BookingRepository {
  Future<BookingData> load(String userId);

  Future<void> saveBookedClassIds(String userId, Set<String> classIds);
}

class RestBookingRepository implements BookingRepository {
  RestBookingRepository({required this.apiClient});

  static const _bookedClassIdsKey = 'booked_class_ids';

  final BookingApiClient apiClient;

  @override
  Future<BookingData> load(String userId) async {
    final profile = await apiClient.fetchUser(userId);
    final classes = await apiClient.fetchClasses();
    final preferences = await SharedPreferences.getInstance();
    final bookedClassIds = _decodeStringSet(
      preferences.getString(_bookingsKey(userId)) ?? '[]',
      'saved booked class IDs',
    );

    return BookingData(
      profile: profile,
      classes: classes,
      bookedClassIds: bookedClassIds,
    );
  }

  @override
  Future<void> saveBookedClassIds(String userId, Set<String> classIds) async {
    final preferences = await SharedPreferences.getInstance();
    final sortedIds = classIds.toList()..sort();
    final saved = await preferences.setString(
      _bookingsKey(userId),
      jsonEncode(sortedIds),
    );
    if (!saved) {
      throw StateError('Could not save booked classes.');
    }
  }

  String _bookingsKey(String userId) => '${_bookedClassIdsKey}_$userId';

  Set<String> _decodeStringSet(String source, String description) {
    final value = jsonDecode(source);
    if (value is! List<Object?> || value.any((item) => item is! String)) {
      throw FormatException('$description must be a JSON string array.');
    }
    return value.cast<String>().toSet();
  }
}
