import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class SRHIService {
  static final SRHIService _instance = SRHIService._privateConstructor();

  SRHIService._privateConstructor();

  factory SRHIService() => _instance;

  final String _baseUrl = '$apiBaseUrl/api/SRHI';


  Future<String> submitSRHI(List<int> answers) async {
    final token = AuthService.token;
    if (token == null) {
      throw Exception('Token not found. User might not be logged in.');
    }

    final url = Uri.parse('$_baseUrl/result');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(answers),
    );

    if (response.statusCode == 200) {

      return response.body;
    } else {
      throw Exception('Failed to submit SRHI form: ${response.body}');
    }
  }
}
