import 'package:amenities_deliverer/services/mock_deliverer_data_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amenities_deliverer/models/order.dart';
import 'package:amenities_deliverer/services/mock_deliverer_order_service.dart';
import 'package:amenities_deliverer/providers/deliverer_auth_provider.dart';

/// Provider for managing orders assigned to the current deliverer.
final delivererOrdersProvider = StateNotifierProvider.autoDispose<DelivererOrdersNotifier, AsyncValue<List<Order>>>((ref) {
  final currentDelivererId = ref.watch(delivererAuthProvider.select((deliverer) => deliverer?.delivererId));
  return DelivererOrdersNotifier(ref.read(mockDelivererOrderServiceProvider), currentDelivererId);
});

class DelivererOrdersNotifier extends StateNotifier<AsyncValue<List<Order>>> {
  final MockDelivererOrderService _orderService;
  final String? _delivererId;

  DelivererOrdersNotifier(this._orderService, this._delivererId) : super(const AsyncValue.loading()) {
    if (_delivererId != null) {
      fetchAssignedOrders();
    } else {
      state = AsyncValue.error('No deliverer logged in to load orders', StackTrace.current);
    }
  }

  /// Fetches all orders assigned to the logged-in deliverer.
  Future<void> fetchAssignedOrders() async {
    if (_delivererId == null) {
      state = AsyncValue.error('No deliverer ID available to fetch orders', StackTrace.current);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final orders = await _orderService.getAssignedOrders(_delivererId!);
      state = AsyncValue.data(orders);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Updates the status of a specific order.
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    if (_delivererId == null) {
      state = AsyncValue.error('No deliverer logged in to update order status', StackTrace.current);
      return;
    }
    try {
      await _orderService.updateOrderStatus(orderId, newStatus);
      await fetchAssignedOrders(); // Refresh to get updated list
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // /// Updates the deliverer's current location (mock).
  // Future<void> updateDelivererLocation(String delivererId, double lat, double lon) async {
  //   try {
  //     await _orderService.updateDelivererLocation(delivererId, lat, lon);
  //     // No need to refetch orders, but can update deliverer profile if needed
  //   } catch (e, stack) {
  //     print('Error updating deliverer location: $e, $stack');
  //   }
  // }
}