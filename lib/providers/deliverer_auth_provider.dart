import 'package:amenities_deliverer/constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amenities_deliverer/models/deliverer.dart';
import 'package:amenities_deliverer/services/mock_deliverer_auth_service.dart';
import 'package:amenities_deliverer/services/preferences_service.dart';

// Auth Provider for Deliverers
final delivererAuthProvider = StateNotifierProvider<DelivererAuthNotifier, Deliverer?>((ref) {
  return DelivererAuthNotifier(ref.read(preferencesServiceProvider), MockDelivererAuthService(ApiClient()));
});

class DelivererAuthNotifier extends StateNotifier<Deliverer?> {
  final PreferencesService _preferencesService;
  final MockDelivererAuthService _authService;

  DelivererAuthNotifier(this._preferencesService, this._authService) : super(null) {
    _checkLoginStatus();
  }

  /// Checks if a deliverer is already logged in from previous sessions.
  Future<void> _checkLoginStatus() async {
    final token = await _preferencesService.getString("deliverer_token");
    if (token != null) {
      try {
        final deliverer = await _authService.checkLoginStatus(token);
        if (deliverer != null) {
          state = deliverer;
        } else {
          await _preferencesService.remove("deliverer_token"); // Clear invalid token
        }
      } catch (e) {
        print('Error checking deliverer login status: $e');
        await _preferencesService.remove("deliverer_token"); // Clear token on error
      }
    }
  }

  /// Handles deliverer login.
  Future<String> login(String email, String password) async {
    try {
      final deliverer = await _authService.login(email, password);
      state = deliverer;
      // In a real app, deliverer.token would be populated by the backend
      // For mock, we'll just use a dummy token
      await _preferencesService.setString("deliverer_token", deliverer.token!); // Use ID as dummy token
      return deliverer.token!;
    } catch (e) {
      rethrow;
    }
  }

  /// Logs out the current deliverer.
  Future<void> logout() async {
    if (state == null) return;
    try {
      // In a real app, this would invalidate the token on the backend
      await _preferencesService.remove("deliverer_token");
      state = null;
    } catch (e) {
      rethrow;
    }
  }
}