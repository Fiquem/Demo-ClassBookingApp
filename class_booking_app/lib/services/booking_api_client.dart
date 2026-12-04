import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/class_offering.dart';
import '../models/user_profile.dart';

class BookingApiClient {
  BookingApiClient({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final Uri baseUrl;
  final http.Client _client;

  Future<List<ClassOffering>> fetchClasses() async {
    final response = await _getObject(baseUrl.resolve('/api/classes'));
    final data = response['data'];
    if (data is! List<Object?>) {
      throw const FormatException(
        'The classes response must contain a data array.',
      );
    }

    return data
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException('Every class must be a JSON object.');
          }
          return ClassOffering.fromJson(value);
        })
        .toList(growable: false);
  }

  Future<UserProfile> fetchUser(String userId) async {
    final endpoint = baseUrl.resolve(
      '/api/users/${Uri.encodeComponent(userId)}',
    );
    final response = await _getObject(endpoint);
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException(
        'The user response must contain a data object.',
      );
    }
    return UserProfile.fromJson(data);
  }

  Future<Map<String, dynamic>> _getObject(Uri endpoint) async {
    final response = await _client
        .get(endpoint, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw BookingApiException(
        'The API returned status ${response.statusCode} for ${endpoint.path}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('The API response must be a JSON object.');
    }
    return decoded;
  }
}

class BookingApiException implements Exception {
  const BookingApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
