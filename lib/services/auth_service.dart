import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthService with ChangeNotifier {
  String baseUrl =
      'http://192.168.1.70:5000'; // IP du PC pour les tests Android
  UserProfile? _user;

  UserProfile? get user => _user;
  bool get isAuthenticated => _user != null;

  Future<void> register(UserProfile profile) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': profile.name,
        'surname': profile.surname,
        'phone': profile.phone,
        'photoUrl': profile.photoUrl,
        'birthDate': profile.birthDate.toIso8601String(),
        'cell': profile.cell,
        'address': profile.address,
        'status': profile.status,
      }),
    );
    if (response.statusCode != 201) {
      throw Exception('Registration failed: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> sendOTP(String phone) async {
    final response = await http.post(
      Uri.parse('$baseUrl/send-otp'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to send OTP: ${response.body}');
    }
    return json.decode(response.body);
  }

  Future<void> verifyOTP(String phone, String otp) async {
    final response = await http.post(
      Uri.parse('$baseUrl/verify-otp'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'phone': phone, 'otp': otp}),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      _user = UserProfile.fromMap(data['user']);
      notifyListeners();
    } else {
      throw Exception('Invalid OTP: ${response.body}');
    }
  }

  Future<void> signOut() async {
    _user = null;
    notifyListeners();
  }
}
