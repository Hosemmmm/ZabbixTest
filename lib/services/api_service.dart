import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/problem.dart';

class ApiService {
  /// Web builds should usually target the local backend on 8080.
  /// Override with --dart-define=API_BASE_URL=http://<host>:<port> if needed.
  static String get baseUrl {
    if (kIsWeb) {
      return const String.fromEnvironment('API_BASE_URL',
          defaultValue: 'http://localhost:8080');
    }
    return const String.fromEnvironment('API_BASE_URL',
        defaultValue: 'http://192.168.170.195:8080');
  }

  static const Duration timeout = Duration(seconds: 300); // 5 minutes for long-running queries

  Future<ProblemsResponse> getProblems({
    int page = 1,
    String search = '',
    String group = '',
  }) async {
    final queryParams = <String, String>{'page': page.toString()};
    if (search.isNotEmpty) queryParams['search'] = search;
    if (group.isNotEmpty) queryParams['group'] = group;

    final uri = Uri.parse('$baseUrl/api/problems')
        .replace(queryParameters: queryParams);

    final response = await _get(uri);

    if (response.statusCode == 200) {
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        // Check for error field in response
        if (json.containsKey('error')) {
          throw Exception(json['message'] ?? 'Server returned an error');
        }
        return ProblemsResponse.fromJson(json);
      } catch (e) {
        throw Exception('Invalid response format: $e');
      }
    } else {
      throw Exception('Server error ${response.statusCode}: ${response.body}');
    }
  }

  Future<Stats> getStats() async {
    final uri = Uri.parse('$baseUrl/api/problems/stats');
    final response = await _get(uri);

    if (response.statusCode == 200) {
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        // Check for error field in response
        if (json.containsKey('error')) {
          throw Exception(json['message'] ?? 'Failed to fetch stats');
        }
        return Stats.fromJson(json);
      } catch (e) {
        throw Exception('Invalid stats response: $e');
      }
    } else {
      throw Exception('Server error ${response.statusCode}');
    }
  }

  Future<List<String>> getGroups() async {
    final uri = Uri.parse('$baseUrl/api/problems/groups');
    final response = await _get(uri);

    if (response.statusCode == 200) {
      try {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        // Check for error field in response
        if (json.containsKey('error')) {
          throw Exception(json['message'] ?? 'Failed to fetch groups');
        }
        return List<String>.from(json['groups'] ?? []);
      } catch (e) {
        throw Exception('Invalid groups response: $e');
      }
    } else {
      throw Exception('Server error ${response.statusCode}');
    }
  }

  Future<http.Response> _get(Uri uri, {Duration? timeoutDuration}) async {
    timeoutDuration ??= timeout;

    try {
      final response = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      }).timeout(timeoutDuration);

      return response;
    } on TimeoutException {
      throw Exception(
          'Request timed out after ${timeoutDuration.inSeconds}s: ${uri.toString()}');
    } catch (e) {
      throw Exception('Network error when calling ${uri.toString()}: $e');
    }
  }

  Future<bool> checkHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final response =
          await _get(uri, timeoutDuration: const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
