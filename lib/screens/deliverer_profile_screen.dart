
import 'package:amenities_deliverer/l10n/app_localizations.dart';
import 'package:amenities_deliverer/providers/deliverer_auth_provider.dart';
import 'package:amenities_deliverer/providers/deliverer_profile_provider.dart';
import 'package:amenities_deliverer/utilities/dialogs.dart';
import 'package:amenities_deliverer/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DelivererProfileScreen extends ConsumerStatefulWidget {
  const DelivererProfileScreen({super.key});

  @override
  _DelivererProfileScreenState createState() => _DelivererProfileScreenState();
}

class _DelivererProfileScreenState extends ConsumerState<DelivererProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(delivererProfileProvider.notifier).fetchDelivererProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      SizedBox(height: 16),
                      // Dropdown for status update
                      DropdownButtonFormField<String>(
                        value: profile.deliverer.status,
                        decoration: InputDecoration(
                          labelText: 'Update Status',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: ['available', 'on_delivery', 'offline']
                            .map((status) => DropdownMenuItem(value: status, child: Text(status.replaceAll('_', ' ').toTitleCase())))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            ref.read(delivererProfileProvider.notifier).updateDelivererStatus(value);
                          }
                        },
                      ),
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
                        _buildProfileRow('Supplier Email:', profile.supplier!.email),
                        // You can add more supplier details here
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