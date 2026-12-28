import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class RecommendationService {
  final supabase = Supabase.instance.client;

  // Local FastAPI address for Flutter Web on this laptop.
  static const baseUrl = String.fromEnvironment(
    'RECOMMENDATION_API_URL',
    defaultValue: 'https://mycsd-cat304.onrender.com',
  );

  Future<List<Map<String, dynamic>>> getRecommendations() async {
    final session = supabase.auth.currentSession;

    if (session == null) {
      throw Exception('Please sign in first.');
    }

    // Send the current student's access token to FastAPI.
    final response = await http.get(
      Uri.parse('$baseUrl/recommendations/me'),
      headers: {
        'Authorization': 'Bearer ${session.accessToken}',
        'Accept': 'application/json',
      },
    ).timeout(const Duration(seconds: 120));

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to load recommendations (HTTP ${response.statusCode}).',
      );
    }

    // An empty list is valid when no eligible events exist.
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['recommendations'] as List);
  }
}
