import 'dart:convert';

import 'package:uuid/uuid.dart';



/// Represents a geographic coordinate (latitude and longitude).
class Coordinates {
  final double lat;
  final double lon;

  Coordinates({required this.lat, required this.lon});

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lat': lat,
      'lon': lon,
    };
  }
}

/// Represents the pricing structure for a supplier's services.
/// This is a flexible model to accommodate different amenity types.
/// This pricing object can now live within a ProductCatalogItem if needed,
/// or at the supplier level for general pricing information.
class Pricing {
  final double? pricePerLiter;
  final double? deliveryFeePerKm;
  final List<CylinderPricing>? cylinders;
  final List<AccessoryPricing>? accessories;
  final List<BottlePricing>? bottles;
  final CollectionPricing? collection;
  final double? pricePerBag;
  final double? pricePerTrip;

  Pricing({
    this.pricePerLiter,
    this.deliveryFeePerKm,
    this.cylinders,
    this.accessories,
    this.bottles,
    this.collection,
    this.pricePerBag,
    this.pricePerTrip,
  });

  factory Pricing.fromJson(Map<String, dynamic> json) {
    return Pricing(
      pricePerLiter: (json['price_per_liter'] as num?)?.toDouble(),
      deliveryFeePerKm: (json['delivery_fee_per_km'] as num?)?.toDouble(),
      cylinders: (json['cylinders'] as List<dynamic>?)
          ?.map((e) => CylinderPricing.fromJson(e as Map<String, dynamic>))
          .toList(),
      accessories: (json['accessories'] as List<dynamic>?)
          ?.map((e) => AccessoryPricing.fromJson(e as Map<String, dynamic>))
          .toList(),
      bottles: (json['bottles'] as List<dynamic>?)
          ?.map((e) => BottlePricing.fromJson(e as Map<String, dynamic>))
          .toList(),
      collection: json['collection'] != null
          ? CollectionPricing.fromJson(json['collection'] as Map<String, dynamic>)
          : null,
      pricePerBag: (json['price_per_bag'] as num?)?.toDouble(),
      pricePerTrip: (json['price_per_trip'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price_per_liter': pricePerLiter,
      'delivery_fee_per_km': deliveryFeePerKm,
      'cylinders': cylinders?.map((e) => e.toJson()).toList(),
      'accessories': accessories?.map((e) => e.toJson()).toList(),
      'bottles': bottles?.map((e) => e.toJson()).toList(),
      'collection': collection?.toJson(),
      'price_per_bag': pricePerBag,
      'price_per_trip': pricePerTrip,
    };
  }
}

/// Represents pricing for gas cylinders.
class CylinderPricing {
  final String brand;
  final String size;
  final double newPrice;
  final double refillPrice;

  CylinderPricing({
    required this.brand,
    required this.size,
    required this.newPrice,
    required this.refillPrice,
  });

  factory CylinderPricing.fromJson(Map<String, dynamic> json) {
    return CylinderPricing(
      brand: json['brand'],
      size: json['size'],
      newPrice: (json['new_price'] as num).toDouble(),
      refillPrice: (json['refill_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brand': brand,
      'size': size,
      'new_price': newPrice,
      'refill_price': refillPrice,
    };
  }
}

/// Represents pricing for accessories.
class AccessoryPricing {
  final String name;
  final double price;

  AccessoryPricing({required this.name, required this.price});

  factory AccessoryPricing.fromJson(Map<String, dynamic> json) {
    return AccessoryPricing(
      name: json['name'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
    };
  }
}

/// Represents pricing for water bottles.
class BottlePricing {
  final String size;
  final double newPrice;
  final double refillPrice;

  BottlePricing({
    required this.size,
    required this.newPrice,
    required this.refillPrice,
  });

  factory BottlePricing.fromJson(Map<String, dynamic> json) {
    return BottlePricing(
      size: json['size'],
      newPrice: (json['new_price'] as num).toDouble(),
      refillPrice: (json['refill_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'size': size,
      'new_price': newPrice,
      'refill_price': refillPrice,
    };
  }
}

/// Represents pricing for garbage collection services.
class CollectionPricing {
  final double basePrice;
  final int bagsIncluded;
  final double additionalBagPrice;

  CollectionPricing({
    required this.basePrice,
    required this.bagsIncluded,
    required this.additionalBagPrice,
  });

  factory CollectionPricing.fromJson(Map<String, dynamic> json) {
    return CollectionPricing(
      basePrice: (json['base_price'] as num).toDouble(),
      bagsIncluded: json['bags_included'] as int,
      additionalBagPrice: (json['additional_bag_price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base_price': basePrice,
      'bags_included': bagsIncluded,
      'additional_bag_price': additionalBagPrice,
    };
  }
}

/// Represents a promotion offered by a supplier.
class Promotion {
  final String description;
  final String validUntil; // ISO 8601 string

  Promotion({required this.description, required this.validUntil});

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      description: json['description'],
      validUntil: json['valid_until'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'valid_until': validUntil,
    };
  }
}

/// Represents an item in a supplier's product catalog.
/// The structure varies based on the amenity type.
class ProductCatalogItem {
  final String itemId;
  final String type; // e.g., 'cylinder', 'bottle', 'bulk_water', 'collection', 'emptying_trip', 'accessory'
  final String? name; // For accessories or general items
  final String? brand; // For gas cylinders, etc.
  final String? size; // For gas cylinders, water bottles
  final double? price; // Base price for the item/service
  final double? newPrice; // For new cylinders/bottles
  final double? refillPrice; // For refills of cylinders/bottles
  final double? pricePerLiter; // For clean water services
  final double? pricePerTrip; // For septic tank emptying
  final double? basePrice; // For garbage collection (e.g., for a fixed number of bags)
  final int? bagsIncluded; // For garbage collection
  final double? additionalBagPrice; // For garbage collection beyond included bags
  final double? pricePerBag; // For garbage disposal (bags only)
  final double? emptyBottlePrice; // For drinking water (empty bottle)
  final double? emptyCylinderPrice; // For gas supply (empty cylinder)


  ProductCatalogItem({
    String? itemId,
    required this.type,
    this.name,
    this.brand,
    this.size,
    this.price,
    this.newPrice,
    this.refillPrice,
    this.pricePerLiter,
    this.pricePerTrip,
    this.basePrice,
    this.bagsIncluded,
    this.additionalBagPrice,
    this.pricePerBag,
    this.emptyBottlePrice,
    this.emptyCylinderPrice,
  }) : itemId = itemId ?? const Uuid().v4();

  factory ProductCatalogItem.fromJson(Map<String, dynamic> json) {
    // Determine the type and parse accordingly
    final type = json['type'] as String;
    switch (type) {
      case 'cylinder':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          brand: json['brand'],
          size: json['size'],
          newPrice: (json['new_price'] as num?)?.toDouble(),
          refillPrice: (json['refill_price'] as num?)?.toDouble(),
          emptyCylinderPrice: (json['empty_cylinder_price'] as num?)?.toDouble(),
        );
      case 'bottle':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          size: json['size'],
          newPrice: (json['new_price'] as num?)?.toDouble(),
          refillPrice: (json['refill_price'] as num?)?.toDouble(),
          emptyBottlePrice: (json['empty_bottle_price'] as num?)?.toDouble(),
        );
      case 'bulk_water':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          name: json['name'],
          pricePerLiter: (json['price_per_liter'] as num?)?.toDouble(),
        );
      case 'emptying_trip':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          pricePerTrip: (json['price_per_trip'] as num?)?.toDouble(),
        );
      case 'collection':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          basePrice: (json['base_price'] as num?)?.toDouble(),
          bagsIncluded: json['bags_included'] as int?,
          additionalBagPrice: (json['additional_bag_price'] as num?)?.toDouble(),
        );
      case 'bags_only':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          pricePerBag: (json['price_per_bag'] as num?)?.toDouble(),
        );
      case 'accessory':
        return ProductCatalogItem(
          itemId: json['item_id'],
          type: type,
          name: json['name'],
          price: (json['price'] as num?)?.toDouble(),
        );
      default:
        throw ArgumentError('Unknown product catalog item type: $type');
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {'type': type, 'item_id': itemId};
    switch (type) {
      case 'cylinder':
        json['brand'] = brand;
        json['size'] = size;
        json['new_price'] = newPrice;
        json['refill_price'] = refillPrice;
        json['empty_cylinder_price'] = emptyCylinderPrice;
        break;
      case 'bottle':
        json['size'] = size;
        json['new_price'] = newPrice;
        json['refill_price'] = refillPrice;
        json['empty_bottle_price'] = emptyBottlePrice;
        break;
      case 'bulk_water':
        json['name'] = name;
        json['price_per_liter'] = pricePerLiter;
        break;
      case 'emptying_trip':
        json['price_per_trip'] = pricePerTrip;
        break;
      case 'collection':
        json['base_price'] = basePrice;
        json['bags_included'] = bagsIncluded;
        json['additional_bag_price'] = additionalBagPrice;
        break;
      case 'bags_only':
        json['price_per_bag'] = pricePerBag;
        break;
      case 'accessory':
        json['name'] = name;
        json['price'] = price;
        break;
    }
    return json;
  }

  ProductCatalogItem copyWith({
    String? itemId,
    String? type,
    String? name,
    String? brand,
    String? size,
    double? price,
    double? newPrice,
    double? refillPrice,
    double? pricePerLiter,
    double? pricePerTrip,
    double? basePrice,
    int? bagsIncluded,
    double? additionalBagPrice,
    double? pricePerBag,
    double? emptyBottlePrice,
    double? emptyCylinderPrice,
  }) {
    return ProductCatalogItem(
      itemId: itemId ?? this.itemId,
      type: type ?? this.type,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      size: size ?? this.size,
      price: price ?? this.price,
      newPrice: newPrice ?? this.newPrice,
      refillPrice: refillPrice ?? this.refillPrice,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      pricePerTrip: pricePerTrip ?? this.pricePerTrip,
      basePrice: basePrice ?? this.basePrice,
      bagsIncluded: bagsIncluded ?? this.bagsIncluded,
      additionalBagPrice: additionalBagPrice ?? this.additionalBagPrice,
      pricePerBag: pricePerBag ?? this.pricePerBag,
      emptyBottlePrice: emptyBottlePrice ?? this.emptyBottlePrice,
      emptyCylinderPrice: emptyCylinderPrice ?? this.emptyCylinderPrice,
    );
  }
}

/// Represents a specific location/branch for a supplier.
class SupplierLocation {
  final String locationId;
  final String address;
  final Coordinates coordinates;
  final String locationName; // e.g., "Syokimau Branch"
  final List<ProductCatalogItem> productCatalog;
 final List<Review>? reviews; // NEW FIELD
  final double? averageRating; // NEW FIELD
  final int? reviewCount; // NEW FIELD
  final bool? isDeleted; // NEW FIELD

  SupplierLocation({
    required this.locationId,
    required this.address,
    required this.coordinates,
    required this.locationName,
    required this.productCatalog,
    this.reviews,
    this.averageRating,
    this.reviewCount,
    this.isDeleted,
  });

  factory SupplierLocation.fromJson(Map<String, dynamic> json) {
    return SupplierLocation(
      locationId: json['location_id'],
      address: json['address'],
      coordinates: Coordinates.fromJson(json['coordinates'] as Map<String, dynamic>),
      locationName: json['location_name'],
      productCatalog: (json['product_catalog'] as List<dynamic>?)
              ?.map((e) => ProductCatalogItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],

       reviews: (json['reviews'] as List<dynamic>?) // Safely cast to List<dynamic>?
          ?.map((review) => Review.fromJson(review as Map<String, dynamic>)) // Map to Review objects
          .toList() ??
          [],
   averageRating: (json['average_rating'] as num?)?.toDouble() ?? 0.0,
reviewCount: (json['review_count'] as int?) ?? 0,
      isDeleted: json['is_deleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location_id': locationId,
      'address': address,
      'coordinates': coordinates.toJson(),
      'location_name': locationName,
      'product_catalog': productCatalog.map((e) => e.toJson()).toList(),
      'reviews': reviews?.map((review) => review.toJson()).toList(), // Use ?. to handle null list
      'average_rating': averageRating,
      'review_count': reviewCount,
      'is_deleted': isDeleted,
    };
  }

  SupplierLocation copyWith({
    String? locationId,
    String? address,
    Coordinates? coordinates,
    String? locationName,
    List<ProductCatalogItem>? productCatalog,
  }) {
    return SupplierLocation(
      locationId: locationId ?? this.locationId,
      address: address ?? this.address,
      coordinates: coordinates ?? this.coordinates,
      locationName: locationName ?? this.locationName,
      productCatalog: productCatalog ?? this.productCatalog,
    );
  }
}

/// Main Supplier model.
// amenities_supplier/models/supplier.dart

// ... (other classes)

/// Main Supplier model.
class Supplier {
  final String supplierId;
  final String name;
  final String category;
  final String contactPhone;
  final String imageUrl;
  final double? averageRating; // Made nullable
  final int? reviewCount; // Made nullable
  final Pricing pricing; // General pricing, could be overridden by location-specific pricing
  final List<Promotion> promotions;
  final Availability availability;
  final String createdAt;
  final String email; // Added email for login
  final String password; // Added password for login (for mock purposes)
  final String? token; // Added token for authentication state management
  final List<SupplierLocation> locations; // New: List of supplier locations

  Supplier({
    String? supplierId,
    required this.name,
    required this.category,
    required this.contactPhone,
    required this.imageUrl,
    this.averageRating, // Changed to nullable
    this.reviewCount, // Changed to nullable
    required this.pricing,
    required this.promotions,
    required this.availability,
    required this.createdAt,
    required this.email,
    required this.password,
    this.token, // Initialize token
    required this.locations, // Initialize locations
  }) : supplierId = supplierId ?? const Uuid().v4();

  factory Supplier.fromJson(Map<String, dynamic> json) {
    // Corrected logic for 'locations' parsing
    List<dynamic> parsedLocations = [];
    final dynamic locationsData = json['locations']; // Get the raw data

    if (locationsData is String) {
      // If it's a string, try to decode it
      try {
        parsedLocations = jsonDecode(locationsData) as List<dynamic>;
      } catch (e) {
        print('Error decoding locations string: $e');
        // If decoding fails, parsedLocations remains an empty list
      }
    } else if (locationsData is List) {
      // If it's already a List, use it directly
      parsedLocations = locationsData;
    }
    // If locationsData is null or any other unexpected type, parsedLocations remains empty.


    return Supplier(
      supplierId: json['supplier_id'],
      name: json['name'],
      category: json['category'],
      contactPhone: json['contact_phone'],
      imageUrl: json['image_url'],
      averageRating: (json['average_rating'] as num?)?.toDouble(), // Safely cast and handle null
      reviewCount: json['review_count'] as int?, // Safely cast and handle null
      pricing: Pricing.fromJson(json['pricing'] as Map<String, dynamic>),
      promotions: (json['promotions'] as List<dynamic>?)
            ?.map((e) => Promotion.fromJson(e as Map<String, dynamic>))
            .toList() ??
          [],
      availability: Availability.fromJson(json['availability'] as Map<String, dynamic>),
      createdAt: json['created_at'],
      email: json['email'],
      password: json['password'],
      token: json['token'], // Parse token from JSON
      // Use the processed parsedLocations here
      locations: parsedLocations
          .map((loc) => SupplierLocation.fromJson(loc as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplier_id': supplierId,
      'name': name,
      'category': category,
      'contact_phone': contactPhone,
      'image_url': imageUrl,
      'average_rating': averageRating,
      'review_count': reviewCount,
      'pricing': pricing.toJson(),
      'promotions': promotions.map((e) => e.toJson()).toList(),
      'availability': availability.toJson(),
      'created_at': createdAt,
      'email': email,
      'password': password,
      'token': token, // Include token in JSON
      'locations': locations.map((e) => e.toJson()).toList(), // Include locations
    };
  }

  Supplier copyWith({
    String? supplierId,
    String? name,
    String? category,
    String? contactPhone,
    String? imageUrl,
    double? averageRating,
    int? reviewCount,
    Pricing? pricing,
    List<Promotion>? promotions,
    Availability? availability,
    String? createdAt,
    String? email,
    String? password,
    String? token,
    List<SupplierLocation>? locations,
  }) {
    return Supplier(
      supplierId: supplierId ?? this.supplierId,
      name: name ?? this.name,
      category: category ?? this.category,
      contactPhone: contactPhone ?? this.contactPhone,
      imageUrl: imageUrl ?? this.imageUrl,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      pricing: pricing ?? this.pricing,
      promotions: promotions ?? this.promotions,
      availability: availability ?? this.availability,
      createdAt: createdAt ?? this.createdAt,
      email: email ?? this.email,
      password: password ?? this.password,
      token: token ?? this.token,
      locations: locations ?? this.locations,
    );
  }
}

// ... (rest of supplier.dart)/// Represents the availability schedule of a supplier.
class Availability {
  final List<String> days;
  final String hours;

  Availability({required this.days, required this.hours});

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      days: List<String>.from(json['days'] as List<dynamic>),
      hours: json['hours'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'days': days,
      'hours': hours,
    };
  }
}


class Review {
  final String reviewId;
  final String userId;
  final String content;
  final DateTime timestamp;
  final bool isDeleted;

  Review({
    required this.reviewId,
    required this.userId,
    required this.content,
    required this.timestamp,
    required this.isDeleted,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      reviewId: json['review_id'],
      userId: json['user_id'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
      isDeleted: json['is_deleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'review_id': reviewId,
      'user_id': userId,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }
}