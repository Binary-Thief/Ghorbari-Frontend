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
}
