import 'package:amenities_deliverer/models/supplier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_deliverer/models/deliverer.dart';
import 'package:amenities_deliverer/constants.dart';

/// A service for managing deliverer-specific data via API.
class MockDelivererDataService {
  final ApiClient _apiClient;

  MockDelivererDataService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("deliverer_token") ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Fetches a specific deliverer's profile using the API.
  Future<Deliverer> getDelivererProfile(String delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/profile',
      headers: headers,
      {}, // Empty body as per Postman for fetching profile
    );

    if (response['result_code'] == 1) {
      return Deliverer.fromJson(response['deliverer']);
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch deliverer profile.');
    }
  }

  /// Updates the deliverer's profile using the API.
  /// This method now handles updating name, email, phone number, status, and current location.
  Future<Deliverer> updateDelivererProfile({
    required String delivererId,
    String? name,
    String? email,
    String? phoneNumber,
    String? status, // Now included for update
    double? lat, // For current_location update
    double? lon, // For current_location update
  }) async {
    final headers = await _getAuthHeaders();
    final data = {
      'deliverer_id': delivererId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (status != null) 'status': status, // Pass status
      if (lat != null && lon != null)
        'current_location': {
          'lat': lat,
          'lon': lon,
        },
    };

    final response = await _apiClient.post(
      '/deliverers/update-profile',
      headers: headers,
      data,
    );

    if (response['result_code'] == 1) {
      return Deliverer.fromJson(response['deliverer']);
    } else {
      throw Exception(response['message'] ?? 'Failed to update deliverer profile.');
    }
  }

  /// Fetches basic supplier information for a given supplier ID using the API.
  Future<Supplier?> getSupplierInfo() async {
    final headers = await _getAuthHeaders(); // Assuming deliverer token is needed
    final response = await _apiClient.post(
      '/deliverers/supplier-info',
      headers: headers,
      {},
    );

     if (response['result_code'] == 1) {
      return Supplier.fromJson(response['supplier']);
    } else {
      throw Exception(
        response['message'] ?? 'Failed to fetch supplier profile.',
      );
    }
  }

  // The following methods are now integrated into updateDelivererProfile
  // as per the API's 'update-profile' endpoint handling these fields.

  /// Updates the deliverer's status via updateDelivererProfile.
  /// [DEPRECATED] - Use `updateDelivererProfile` with `status` parameter instead.
  @Deprecated('Use updateDelivererProfile with status parameter instead.')
  Future<void> updateDelivererStatus(String delivererId, String newStatus) async {
    await updateDelivererProfile(delivererId: delivererId, status: newStatus);
  }

  /// Updates a deliverer's current location via updateDelivererProfile.
  /// [DEPRECATED] - Use `updateDelivererProfile` with `lat` and `lon` parameters instead.
  @Deprecated('Use updateDelivererProfile with lat and lon parameters instead.')
  Future<void> updateDelivererLocation(String delivererId, double lat, double lon) async {
    await updateDelivererProfile(delivererId: delivererId, lat: lat, lon: lon);
  }
}

final mockDelivererDataServiceProvider = Provider<MockDelivererDataService>((ref) {
  return MockDelivererDataService(ApiClient());
});