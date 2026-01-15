import 'package:uuid/uuid.dart';
import 'package:amenities_deliverer/models/supplier.dart'; // For Coordinates

/// Represents a deliverer linked to a specific supplier.
class Deliverer {
  final String delivererId;
  final String supplierId;
  final String firstName;
  final String lastName;
  final String email;
  final String password; // For mock purposes
  final String phoneNumber;
  final Coordinates? currentLocation; // Optional, for real-time tracking
  final String status; // e.g., 'available', 'on_delivery', 'offline'
  final DateTime createdAt;
  final String? token; // Added token for authentication state management

  Deliverer({
    String? delivererId,
    required this.supplierId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.phoneNumber,
    this.currentLocation,
    this.status = 'available',
    required this.createdAt,
    this.token, // Initialize token
  }) : delivererId = delivererId ?? const Uuid().v4();

  factory Deliverer.fromJson(Map<String, dynamic> json) {
    return Deliverer(
      delivererId: json['deliverer_id'],
      supplierId: json['supplier_id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      password: json['password'],
      token: json['token'], // Parse token from JSON
      phoneNumber: json['phone_number'],
      currentLocation: json['current_location'] != null
          ? Coordinates.fromJson(
              json['current_location'] as Map<String, dynamic>,
            )
          : null,
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deliverer_id': delivererId,
      'supplier_id': supplierId,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'password': password,
      'phone_number': phoneNumber,
      'current_location': currentLocation?.toJson(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'token': token, // Include token in JSON
    };
  }

  Deliverer copyWith({
    String? delivererId,
    String? supplierId,
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? phoneNumber,
    Coordinates? currentLocation,
    String? status,
    DateTime? createdAt,
    String? token,
  }) {
    return Deliverer(
      delivererId: delivererId ?? this.delivererId,
      supplierId: supplierId ?? this.supplierId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      currentLocation: currentLocation ?? this.currentLocation,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      token: token ?? this.token,
    );
  }
}
