import 'package:amenities_deliverer/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_deliverer/models/deliverer.dart';

/// A service for deliverer authentication using actual APIs.
class MockDelivererAuthService {
  final ApiClient _apiClient;

  MockDelivererAuthService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("deliverer_token") ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Authenticates a deliverer with email and password via API.
  Future<Deliverer> login(String email, String password) async {
      final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/login',
          headers: headers,
      {'email': email, 'password': password},
    );

    if (response['result_code'] == 1) {
      final deliverer = Deliverer.fromJson(response['deliverer']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('deliverer_token', deliverer.token ?? '');

      return deliverer;
    } else {
      throw Exception(response['message'] ?? 'Login failed.');
    }
  }

  Future<Deliverer?> checkLoginStatus(String token) async {
    if (token.isEmpty) return null;

    try {
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      final response = await _apiClient.post(
        '/deliverers/profile', // Using get profile to check token validity
        headers: headers,
        {}, // No body needed for GET profile
      );

      if (response['result_code'] == 1) {
        return Deliverer.fromJson(response['deliverer']);
      } else {
        // Token might be invalid or expired
        return null;
      }
    } catch (e) {
      // Handle network errors or API errors indicating invalid token
      print('Error checking login status: $e');
      return null;
    }
  }

  /// Logs out a supplier.
  /// This functionality is not directly available via a dedicated logout API for suppliers.
  /// A client-side token invalidation might be sufficient, or an API call to a general session invalidation endpoint if available.
  Future<void> logout(String supplierId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("deliverer_token"); // Clear the token client-side
    // No API call here as there's no explicit supplier logout endpoint in the collection.
  }

  /// Sends an OTP to the deliverer's phone number via API.
  Future<String> sendOtp(String phoneNumber) async {
    final response = await _apiClient.post(
      '/deliverers/send-otp',
      headers: {'Content-Type': 'application/json'},
      {'phone_number': phoneNumber},
    );

    if (response['result_code'] == 1) {
      return response['message']; // In production, OTP should not be returned here
    } else {
      throw Exception(response['message'] ?? 'Failed to send OTP.');
    }
  }

  /// Verifies the OTP and logs in the deliverer via API.
  Future<Deliverer> verifyOtp(String phoneNumber, String otp) async {
    final response = await _apiClient.post(
      '/deliverers/verify-otp',
      headers: {'Content-Type': 'application/json'},
      {'phone_number': phoneNumber, 'otp': otp},
    );

    if (response['result_code'] == 1) {
      final deliverer = Deliverer.fromJson(response['deliverer']);
      final token = response['token'];
      if (token != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("deliverer_token", token);
      }
      return deliverer;
    } else {
      throw Exception(response['message'] ?? 'OTP verification failed.');
    }
  }
}
