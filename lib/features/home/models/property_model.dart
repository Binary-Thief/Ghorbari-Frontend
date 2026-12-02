import 'package:flutter/material.dart';

class AmenityItem {
  final String title;
  final IconData icon;
  final Color? iconColor;

  const AmenityItem({
    required this.title,
    required this.icon,
    this.iconColor,
  });
}

class NearbyPlaceItem {
  final String name;
  final String type;
  final String distance;
  final String flagOrIcon;
  final String category;

  const NearbyPlaceItem({
    required this.name,
    required this.type,
    required this.distance,
    required this.flagOrIcon,
    required this.category,
  });
}

class PropertyModel {
  final String id;
  final String title;
  final String type;
  final String purpose;
  final double price;
  final String formattedPrice;
  final String location;
  final int beds;
  final int baths;
  final int sqft;
  final String description;
  final String image;
  final List<String> images;
  final List<String> features;
  bool isFavorite;

  // Detailed Property Specifications (Image 1)
  final String developer;
  final String buildingName;
  final String floorLevel;
  final String facingView;
  final String parkingSpots;
  final String completionStatus;
  final String ownershipType;
  final String builtUpArea;
  final String furnishing;
  final String availability;
  final String serviceCharge;
  final String refId;

  // Agent Contact (Image 4)
  final String agentName;
  final String agentRole;
  final String agentBadge;
  final String agentPhone;
  final String agentWhatsApp;

  // Facilities & Amenities (Image 3)
  final List<AmenityItem> amenities;

  // Nearby & Locations (Image 2)
  final List<NearbyPlaceItem> nearbyPlaces;

  PropertyModel({
    required this.id,
    required this.title,
    required this.type,
    required this.purpose,
    required this.price,
    required this.formattedPrice,
    required this.location,
    required this.beds,
    required this.baths,
    required this.sqft,
    required this.description,
    required this.image,
    this.images = const [],
    this.features = const [],
    this.isFavorite = false,
    this.developer = 'Insaf Property Management',
    this.buildingName = 'Luxury Residence',
    this.floorLevel = 'Mid–High Floor',
    this.facingView = 'Panoramic Skyline & Sea View',
    this.parkingSpots = '1 Space',
    this.completionStatus = 'Ready to Move',
    this.ownershipType = 'Freehold Ownership',
    this.builtUpArea = '4,320 Sq-ft',
    this.furnishing = 'Unfurnished',
    this.availability = 'Available Now',
    this.serviceCharge = 'Standard Community Rate',
    this.refId = 'DNB-EXCL-S924',
    this.agentName = 'Insaf Agent',
    this.agentRole = 'SENIOR PROPERTY CONSULTANT',
    this.agentBadge = 'Licensed Real Estate Broker',
    this.agentPhone = '+880 1700-000000',
    this.agentWhatsApp = '+880 1700-000000',
    this.amenities = const [],
    this.nearbyPlaces = const [],
  });

  PropertyModel copyWith({
    bool? isFavorite,
  }) {
    return PropertyModel(
      id: id,
      title: title,
      type: type,
      purpose: purpose,
      price: price,
      formattedPrice: formattedPrice,
      location: location,
      beds: beds,
      baths: baths,
      sqft: sqft,
      description: description,
      image: image,
      images: images,
      features: features,
      isFavorite: isFavorite ?? this.isFavorite,
      developer: developer,
      buildingName: buildingName,
      floorLevel: floorLevel,
      facingView: facingView,
      parkingSpots: parkingSpots,
      completionStatus: completionStatus,
      ownershipType: ownershipType,
      builtUpArea: builtUpArea,
      furnishing: furnishing,
      availability: availability,
      serviceCharge: serviceCharge,
      refId: refId,
      agentName: agentName,
      agentRole: agentRole,
      agentBadge: agentBadge,
      agentPhone: agentPhone,
      agentWhatsApp: agentWhatsApp,
      amenities: amenities,
      nearbyPlaces: nearbyPlaces,
    );
  }

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    final double parsedPrice = _parseDouble(json['price']);
    final String parsedPurpose = _parsePurpose(
      json['purpose'] ?? json['listingType'] ?? json['category'],
    );
    final List<String> parsedImages = _parseStringList(json['images']);
    final String primaryImage =
        (json['image'] ?? json['thumbnail'] ?? json['coverImage'])
            ?.toString()
            .trim() ??
        (parsedImages.isNotEmpty ? parsedImages.first : '');

    return PropertyModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      type: (json['type'] ?? json['propertyType'] ?? 'Apartment').toString(),
      purpose: parsedPurpose,
      price: parsedPrice,
      formattedPrice: (json['formattedPrice'] ?? '').toString().isNotEmpty
          ? json['formattedPrice'].toString()
          : _formatPrice(parsedPrice, parsedPurpose),
      location: (json['location'] ?? json['address'] ?? '').toString(),
      beds: _parseInt(json['beds'] ?? json['bedrooms']),
      baths: _parseInt(json['baths'] ?? json['bathrooms']),
      sqft: _parseInt(json['sqft'] ?? json['area'] ?? json['size']),
      description: (json['description'] ?? '').toString(),
      image: primaryImage,
      images: parsedImages.isNotEmpty
          ? parsedImages
          : (primaryImage.isNotEmpty ? [primaryImage] : const []),
      features: _parseStringList(json['features'] ?? json['amenities']),
      isFavorite: json['isFavorite'] == true || json['is_favorite'] == true,
      developer: (json['developer'] ?? 'Insaf Property Management').toString(),
      buildingName: (json['buildingName'] ?? 'Luxury Residence').toString(),
      floorLevel: (json['floorLevel'] ?? 'Mid–High Floor').toString(),
      facingView:
          (json['facingView'] ?? 'Panoramic Skyline & Sea View').toString(),
      parkingSpots: (json['parkingSpots'] ?? '1 Space').toString(),
      completionStatus:
          (json['completionStatus'] ?? 'Ready to Move').toString(),
      ownershipType:
          (json['ownershipType'] ?? 'Freehold Ownership').toString(),
      builtUpArea: (json['builtUpArea'] ?? '${_parseInt(json['sqft'])} Sq-ft')
          .toString(),
      furnishing: (json['furnishing'] ?? 'Unfurnished').toString(),
      availability: (json['availability'] ?? 'Available Now').toString(),
      serviceCharge:
          (json['serviceCharge'] ?? 'Standard Community Rate').toString(),
      refId: (json['refId'] ?? json['referenceId'] ?? '').toString(),
      agentName: (json['agentName'] ??
              (json['agent'] is Map ? json['agent']['name'] : null) ??
              'Insaf Agent')
          .toString(),
      agentPhone: (json['agentPhone'] ??
              (json['agent'] is Map ? json['agent']['phone'] : null) ??
              '+880 1700-000000')
          .toString(),
      agentWhatsApp: (json['agentWhatsApp'] ??
              (json['agent'] is Map ? json['agent']['whatsapp'] : null) ??
              '+880 1700-000000')
          .toString(),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value
          .map((e) => e?.toString().trim() ?? '')
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return const [];
  }

  static String _parsePurpose(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    if (raw.contains('rent')) return 'For Rent';
    if (raw.contains('sell') || raw.contains('sale') || raw.contains('buy')) {
      return 'For Sale';
    }
    return value?.toString().trim().isNotEmpty == true
        ? value.toString().trim()
        : 'For Sale';
  }

  static String _formatPrice(double amount, String purpose) {
    final int rounded = amount.round();
    final String str = rounded.toString();
    final String formatted = str.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return purpose.toLowerCase().contains('rent')
        ? '৳ $formatted/mo'
        : '৳ $formatted';
  }
}
