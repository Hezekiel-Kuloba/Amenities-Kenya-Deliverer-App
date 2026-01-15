import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amenities_deliverer/models/deliverer.dart';
import 'package:amenities_deliverer/models/supplier.dart'; // For Supplier model
import 'package:amenities_deliverer/services/mock_deliverer_data_service.dart';
import 'package:amenities_deliverer/providers/deliverer_auth_provider.dart';

/// Represents the deliverer's profile and their associated supplier's basic info.
class DelivererProfile {
  final Deliverer deliverer;
  final Supplier? supplier; // Basic supplier info

  DelivererProfile({required this.deliverer, this.supplier});
}

/// Provider for managing the current deliverer's profile and associated supplier info.
final delivererProfileProvider = StateNotifierProvider.autoDispose<DelivererProfileNotifier, AsyncValue<DelivererProfile>>((ref) {
  final currentDeliverer = ref.watch(delivererAuthProvider);
  return DelivererProfileNotifier(ref.read(mockDelivererDataServiceProvider), currentDeliverer);
});

class DelivererProfileNotifier extends StateNotifier<AsyncValue<DelivererProfile>> {
  final MockDelivererDataService _delivererDataService;
  final Deliverer? _currentDeliverer;

  DelivererProfileNotifier(this._delivererDataService, this._currentDeliverer) : super(const AsyncValue.loading()) {
    if (_currentDeliverer != null) {
      fetchDelivererProfile();
    } else {
      state = AsyncValue.error('No deliverer logged in', StackTrace.current);
    }
  }

  /// Fetches the deliverer's profile and their supplier's basic info.
  Future<void> fetchDelivererProfile() async {
    if (_currentDeliverer == null) {
      state = AsyncValue.error('No deliverer ID available to fetch profile', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final deliverer = await _delivererDataService.getDelivererProfile(_currentDeliverer.delivererId);
      print("deliverer is ${deliverer.toJson()}");
      final supplier = await _delivererDataService.getSupplierInfo();
      print ("supplier is ${supplier?.toJson()}");
      state = AsyncValue.data(DelivererProfile(deliverer: deliverer, supplier: supplier));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Updates the deliverer's status.
  Future<void> updateDelivererStatus(String newStatus) async {
    if (_currentDeliverer == null) {
      state = AsyncValue.error('No deliverer logged in to update status', StackTrace.current);
      return;
    }
    try {
      await _delivererDataService.updateDelivererStatus(_currentDeliverer!.delivererId, newStatus);
      await fetchDelivererProfile(); // Refresh profile
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
