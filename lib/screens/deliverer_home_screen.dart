import 'package:amenities_deliverer/l10n/app_localizations.dart';
import 'package:amenities_deliverer/providers/deliverer_auth_provider.dart';
import 'package:amenities_deliverer/providers/deliverer_orders_provider.dart';
import 'package:amenities_deliverer/providers/deliverer_profile_provider.dart';
import 'package:amenities_deliverer/utilities/dialogs.dart';
import 'package:amenities_deliverer/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';

class DelivererHomeScreen extends ConsumerStatefulWidget {
  const DelivererHomeScreen({super.key});

  @override
  _DelivererHomeScreenState createState() => _DelivererHomeScreenState();
}

class _DelivererHomeScreenState extends ConsumerState<DelivererHomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Ensure orders are fetched when entering home screen
      ref.read(delivererOrdersProvider.notifier).fetchAssignedOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final translations = AppLocalizations.of(context)!;
    final deliverer = ref.watch(delivererAuthProvider);

    if (deliverer == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, NavigationService.delivererLogin);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final List<Widget> _screens = [
      _DelivererDashboardScreen(),
      _DelivererOrdersScreen(),
      _DelivererProfileScreenContent(),
    ];

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: 'My Orders',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

class _DelivererDashboardScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = AppLocalizations.of(context)!;
    final delivererProfileState = ref.watch(delivererProfileProvider);
    final assignedOrdersState = ref.watch(delivererOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: delivererProfileState.when(
          data: (profile) => Text('Welcome, ${profile.deliverer.firstName}!', style: Theme.of(context).textTheme.titleLarge),
          loading: () => Text('Loading...', style: Theme.of(context).textTheme.titleLarge),
          error: (e, s) => Text('Error', style: Theme.of(context).textTheme.titleLarge),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(delivererAuthProvider.notifier).logout();
              Navigator.pushReplacementNamed(context, NavigationService.delivererLogin);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            delivererProfileState.when(
              data: (profile) => Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Your Status:', style: Theme.of(context).textTheme.titleMedium),
                      Text(profile.deliverer.status.replaceAll('_', ' ').toTitleCase(),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      Text('Your Supplier:', style: Theme.of(context).textTheme.titleMedium),
                      if (profile.supplier != null)
                        Text(
                          '${profile.supplier!.name} (${profile.supplier!.category})',
                          style: Theme.of(context).textTheme.bodyLarge,
                        )
                      else
                        Text('Supplier information not available.', style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.person),
                          label: Text('View My Profile'),
                          onPressed: () {
                            // Navigate to profile tab
                            DefaultTabController.of(context)?.animateTo(2); // Assuming profile is at index 2
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error loading profile: $e')),
            ),
            const SizedBox(height: 24),
            Text(
              'Assigned Orders',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            assignedOrdersState.when(
              data: (orders) {
                final activeOrders = orders.where((order) => order.status == 'In Progress' || order.status == 'Waiting for Confirmation').toList();
                if (activeOrders.isEmpty) {
                  return Center(
                    child: Column(
                      children: [
                        Lottie.asset('assets/animations/no_data.json', height: 150),
                        Text('No active assigned orders at the moment.', style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeOrders.take(3).length,
                  itemBuilder: (context, index) {
                    final order = activeOrders[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: const Icon(Icons.delivery_dining, color: Colors.green),
                        title: Text('Order #${order.orderId.substring(0, 8)} (${order.category})', style: Theme.of(context).textTheme.titleMedium),
                        subtitle: Text('Status: ${order.status}'),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            NavigationService.delivererOrderDetails,
                            arguments: {'orderId': order.orderId},
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error loading orders: $e')),
            ),
            if (assignedOrdersState.value?.length != null && assignedOrdersState.value!.length > 3)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // Navigate to My Orders tab
                    DefaultTabController.of(context)?.animateTo(1);
                  },
                  child: Text('View All My Orders'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DelivererOrdersScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = AppLocalizations.of(context)!;
    final assignedOrdersState = ref.watch(delivererOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Assigned Orders', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: assignedOrdersState.when(
        data: (orders) {
          if (orders.isEmpty) {
            return Center(child: Text('No assigned orders yet!', style: Theme.of(context).textTheme.bodyMedium));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  leading: const Icon(Icons.receipt_long, color: Colors.green),
                  title: Text('Order #${order.orderId.substring(0, 8)} (${order.category})', style: Theme.of(context).textTheme.titleMedium),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status: ${order.status}'),
                      if (order.estimatedDeliveryTime != null)
                        Text('Est. Delivery: ${DateFormat('MMM dd, hh:mm a').format(order.estimatedDeliveryTime!.toLocal())}'),
                      Text('Delivery Address: ${order.deliveryAddress.address}'),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      NavigationService.delivererOrderDetails,
                      arguments: {'orderId': order.orderId},
                    );
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading orders: $e')),
      ),
    );
  }
}

class _DelivererProfileScreenContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final translations = AppLocalizations.of(context)!;
    final delivererProfileState = ref.watch(delivererProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: delivererProfileState.when(
        data: (profile) => SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 60,
                  // You might add an image for deliverers later
                  child: Icon(Icons.person, size: 60),
                ),
              ),
              const SizedBox(height: 24),
              Text('Deliverer Information', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProfileRow('Name:', '${profile.deliverer.firstName} ${profile.deliverer.lastName}'),
                      _buildProfileRow('Email:', profile.deliverer.email),
                      _buildProfileRow('Phone:', profile.deliverer.phoneNumber),
                      _buildProfileRow('Status:', profile.deliverer.status.replaceAll('_', ' ').toTitleCase()),
                      if (profile.deliverer.currentLocation != null)
                        _buildProfileRow('Current Location:', 'Lat: ${profile.deliverer.currentLocation!.lat.toStringAsFixed(4)}, Lon: ${profile.deliverer.currentLocation!.lon.toStringAsFixed(4)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('My Supplier Information', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (profile.supplier != null)
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildProfileRow('Supplier Name:', profile.supplier!.name),
                        _buildProfileRow('Category:', profile.supplier!.category),
                        _buildProfileRow('Contact Phone:', profile.supplier!.contactPhone),
                      ],
                    ),
                  ),
                )
              else
                Center(child: Text('Supplier information not available.', style: Theme.of(context).textTheme.bodyMedium)),
              const SizedBox(height: 24),
              SizedBox( 
                width: double.infinity,
                child: TextButton.icon(
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: Text(translations.logout, style: TextStyle(color: Colors.red)),
                  onPressed: () async {
                    final confirm = await CustomDialogs.showConfirmationDialog(
                      context: context,
                      title: translations.logout,
                      content: translations.confirmLogout,
                    );
                    if (confirm) {
                      await ref.read(delivererAuthProvider.notifier).logout();
                      Navigator.pushReplacementNamed(context, NavigationService.delivererLogin);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error loading profile: $e')),
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120, // Fixed width for labels
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

extension StringExtension on String {
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ').map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '').join(' ');
  }
}