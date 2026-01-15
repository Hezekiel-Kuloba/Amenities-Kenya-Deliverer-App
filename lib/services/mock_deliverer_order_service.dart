import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amenities_deliverer/models/order.dart'; // For Order model
import 'package:amenities_deliverer/constants.dart';

/// A service for managing orders from the deliverer's perspective via API.
class MockDelivererOrderService {
  final ApiClient _apiClient;

  MockDelivererOrderService(this._apiClient);

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("deliverer_token") ?? '';
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Fetches all orders assigned to a specific deliverer using the API.
  Future<List<Order>> getAssignedOrders(String delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/assigned-orders',
      headers: headers,
      {}, // Postman indicates an empty body for this POST
    );

    if (response['result_code'] == 1) {
      final List<dynamic> orderData = response['orders'];
      return orderData.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch assigned orders.');
    }
  }

  /// Updates the status of an order using the API.
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/update-order-status',
      headers: headers,
      {
        'order_id': orderId,
        'status': newStatus,
      },
    );

    if (response['result_code'] != 1) {
      throw Exception(response['message'] ?? 'Failed to update order status.');
    }
  }

  /// Fetches available orders for the deliverer using the API.
  Future<List<Order>> getAvailableOrders(String delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/available-orders',
      headers: headers,
      {}, // Postman indicates an empty body for this POST
    );

    if (response['result_code'] == 1) {
      final List<dynamic> orderData = response['orders'];
      return orderData.map((json) => Order.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to fetch available orders.');
    }
  }

  /// Accepts an available order, assigning it to the deliverer via API.
  Future<Order> acceptOrder(String orderId, String delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/accept-order',
      headers: headers,
      {
        'order_id': orderId,
        'deliverer_id': delivererId,
      },
    );

    if (response['result_code'] == 1) {
      return Order.fromJson(response['order']);
    } else {
      throw Exception(response['message'] ?? 'Failed to accept order.');
    }
  }

  /// Rejects an assigned or available order via API.
  Future<void> rejectOrder(String orderId, String delivererId) async {
    final headers = await _getAuthHeaders();
    final response = await _apiClient.post(
      '/deliverers/reject-order',
      headers: headers,
      {
        'order_id': orderId,
        'deliverer_id': delivererId,
      },
    );

    if (response['result_code'] != 1) {
      throw Exception(response['message'] ?? 'Failed to reject order.');
    }
  }

  // The following methods are not directly supported by the provided Postman collection APIs for deliverers.
  // Payment processing and supplier rating from a deliverer's perspective are outside the scope of current APIs.

  /// Not implemented: There is no direct API for deliverers to rate suppliers.
  Future<void> rateSupplier(String supplierId, String delivererId, int rating, String? comment) async {
    throw UnimplementedError('rateSupplier is not supported by current API definition for deliverers.');
  }

  /// Not implemented: Payment processing is typically handled by users or a dedicated payment gateway, not directly by deliverers.
  Future<void> processPayment(String orderId, String paymentMethod, double amount) async {
    throw UnimplementedError('processPayment is not supported by current API definition for deliverers.');
  }
}

final mockDelivererOrderServiceProvider = Provider<MockDelivererOrderService>((ref) {
  return MockDelivererOrderService(ApiClient());
});