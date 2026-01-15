// amenities_deliverer/screens/deliverer_order_details_screen.dart
import 'package:amenities_deliverer/l10n/app_localizations.dart';
import 'package:amenities_deliverer/models/order.dart';
import 'package:amenities_deliverer/providers/deliverer_auth_provider.dart';
import 'package:amenities_deliverer/providers/deliverer_orders_provider.dart';
import 'package:amenities_deliverer/utilities/dialogs.dart';
import 'package:amenities_deliverer/widgets/order_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

// NEW IMPORTS FOR CHAT AND CALL
import 'package:amenities_deliverer/screens/chat_screen.dart';
import 'package:amenities_deliverer/providers/chat_provider.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

// NEW: Mock service to get user phone numbers from db.json
class MockDelivererDataService {
  Future<String?> getUserPhoneNumber(String userId) async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/db.json');
      final Map<String, dynamic> db = json.decode(jsonString);
      final List<dynamic>? users = db['users'];
      if (users != null) {
        final user = users.firstWhereOrNull((u) => u['user_id'] == userId);
        return user?['phone_number'] as String?;
      }
      return null;
    } catch (e) {
      print('Error fetching user phone number from db.json: $e');
      return null;
    }
  }
}

final mockDelivererDataServiceProvider = Provider((ref) => MockDelivererDataService());


class DelivererOrderDetailsScreen extends ConsumerStatefulWidget {
  final String orderId;

  const DelivererOrderDetailsScreen({super.key, required this.orderId});

  @override
  ConsumerState<DelivererOrderDetailsScreen> createState() => _DelivererOrderDetailsScreenState();
}

class _DelivererOrderDetailsScreenState extends ConsumerState<DelivererOrderDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(delivererOrdersProvider.notifier).fetchAssignedOrders();
    });
  }

  Future<void> _updateOrderStatus(String newStatus) async {
    final translations = AppLocalizations.of(context)!;
    try {
      await ref.read(delivererOrdersProvider.notifier).updateOrderStatus(
            widget.orderId,
            newStatus,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order status updated to $newStatus.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating order status: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _openMaps(double lat, double lon) async {
    final String googleMapsUrl = 'http://maps.google.com/maps?daddr=$lat,$lon';
    final String appleMapsUrl = 'https://maps.apple.com/?daddr=$lat,$lon';

    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl));
    } else if (Theme.of(context).platform == TargetPlatform.iOS && await canLaunchUrl(Uri.parse(appleMapsUrl))) {
      await launchUrl(Uri.parse(appleMapsUrl));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch maps. Please ensure you have a map app installed.')),
      );
      print('Could not launch any map application.');
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch call to $phoneNumber')),
      );
      print('Could not launch call to $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final ordersState = ref.watch(delivererOrdersProvider);
    final currentDeliverer = ref.watch(delivererAuthProvider);
    final delivererId = currentDeliverer?.delivererId;

    final order = ordersState.value?.firstWhereOrNull(
      (o) => o.orderId == widget.orderId,
    );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(translations.error)),
        body: const Center(child: Text('Order not found or not assigned to you.')),
      );
    }

    final userPhoneNumberAsync = ref.watch(
      FutureProvider.autoDispose<String?>((ref) async {
        return ref.read(mockDelivererDataServiceProvider).getUserPhoneNumber(order.userId);
      }),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Order #${order.orderId.substring(0, 8)}', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Customer Delivery Address:', style: Theme.of(context).textTheme.titleMedium),
                    Text(order.deliveryAddress.address, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Text('Category: ${order.category}', style: Theme.of(context).textTheme.bodyLarge),
                    Text('Instructions: ${order.instructions}', style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    Text('Order Details:', style: Theme.of(context).textTheme.titleSmall),
                    OrderItemWidget(details: order.details, category: order.category),
                    const SizedBox(height: 16),
                    Text('Current Status: ${order.status}', style: Theme.of(context).textTheme.titleSmall),
                    if (order.estimatedDeliveryTime != null)
                      Text(
                        'Estimated Delivery: ${DateFormat('MMM dd, hh:mm a').format(order.estimatedDeliveryTime!.toLocal())}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Actions', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (order.deliveryAddress.coordinates.lat != null && order.deliveryAddress.coordinates.lon != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.directions),
                  label: const Text('Get Directions to Customer'),
                  onPressed: () => _openMaps(order.deliveryAddress.coordinates.lat!, order.deliveryAddress.coordinates.lon!),
                ),
              ),
            const SizedBox(height: 16),

            if (delivererId != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Contact Customer', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Consumer(
                          builder: (context, ref, child) {
                            final chatSessionAsync = ref.watch(chatSessionProvider(order));
                            return ElevatedButton.icon(
                              onPressed: () {
                                // Trigger the fetch/create logic in the notifier first
                                ref.read(chatSessionProvider(order).notifier).fetchChatSession().then((_) {
                                  // After fetch/create is complete, check the state and navigate.
                                  // We use .when to explicitly handle all states, but always navigate
                                  // if it's in a data state. ChatScreen will handle null data.
                                  final chatSessionState = ref.read(chatSessionProvider(order));
                                  chatSessionState.when( // Changed from whenOrNull
                                    loading: () {
                                      // This case should ideally not be hit after await, but for completeness.
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Chat session still loading... Please wait.')),
                                      );
                                    },
                                    error: (err, stack) {
                                      // If there's an actual error, show a SnackBar and don't navigate.
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Error initiating chat: ${err.toString()}')),
                                      );
                                    },
                                    data: (chatSession) {
                                      // If we reach the data state (even if chatSession is null), navigate.
                                      // ChatScreen handles displaying "No chat session found" if chatSession is null
                                      // or "Start a conversation!" if chatSession.messages is empty.
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (ctx) => ChatScreen(
                                            order: order, // Pass the entire order object
                                            otherParticipantPhoneNumber: userPhoneNumberAsync.value, // Pass fetched phone number
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                });
                              },
                              icon: chatSessionAsync.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.message),
                              label: chatSessionAsync.isLoading
                                  ? const Text('Loading Chat...')
                                  : const Text('Chat with User'),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: userPhoneNumberAsync.when(
                            data: (phone) => phone != null ? () => _makePhoneCall(phone) : null,
                            loading: () => null,
                            error: (err, stack) => null,
                          ),
                          icon: const Icon(Icons.call),
                          label: userPhoneNumberAsync.when(
                            data: (phone) => phone != null ? const Text('Call User') : const Text('Phone N/A'),
                            loading: () => const Text('Loading...'),
                            error: (err, stack) => const Text('Error'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            DropdownButtonFormField<String>(
              value: order.status,
              decoration: InputDecoration(
                labelText: 'Update Order Status',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['Waiting for Confirmation', 'In Progress', 'Fulfilled', 'Completed', 'Cancelled', 'Assigned']
                  .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  _updateOrderStatus(value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}