import 'cafe_menu_item.dart';

/// Represents a specialty coffee shop branch located in Bahrain.
class CafeBranch {
  final String id;
  final String name;
  final String neighborhood; // e.g., 'Seef', 'Adliya', 'Saar', 'Zallaq'
  final String address;
  final String openingHours;
  final int seatingCapacity;
  final String seatingComfort;
  final List<String> availableSeatingZones;

  // Drink prices in Bahraini Dinar (BHD)
  final double spanishLattePrice;
  final double espressoPrice;
  final double v60Price;

  // Workspace & Study Vibe Metrics
  final String wifiSpeedTier; // 'Ultra (150+ Mbps)', 'Fast (80 Mbps)', 'Moderate (30 Mbps)'
  final bool hasPowerOutlets;
  final String noiseLevel;    // 'Quiet', 'Moderate', 'Lively'
  final bool hasOutdoorSeating;
  final bool hasParking;
  final double rating;        // e.g., 4.8

  // Visuals and classification
  final List<String> imageUrls;
  final List<String> categoryTags; // e.g., ['Best for Study', 'Specialty V60', 'Open Late']
  final List<CafeMenuItem> menu;

  const CafeBranch({
    required this.id,
    required this.name,
    required this.neighborhood,
    required this.address,
    required this.openingHours,
    required this.seatingCapacity,
    this.seatingComfort = 'Not rated',
    this.availableSeatingZones = const [
      'Quiet Study Booth (Outlets)',
      'Main Lounge',
    ],
    required this.spanishLattePrice,
    required this.espressoPrice,
    required this.v60Price,
    required this.wifiSpeedTier,
    required this.hasPowerOutlets,
    required this.noiseLevel,
    required this.hasOutdoorSeating,
    required this.hasParking,
    required this.rating,
    required this.imageUrls,
    required this.categoryTags,
    this.menu = const [],
  });

  /// Primary banner or preview image
  String get primaryImageUrl => imageUrls.isNotEmpty ? imageUrls.first : '';

  /// Formatted drink prices in BHD
  String get formattedSpanishLatte => '${spanishLattePrice.toStringAsFixed(3)} BHD';
  String get formattedEspresso => '${espressoPrice.toStringAsFixed(3)} BHD';
  String get formattedV60 => '${v60Price.toStringAsFixed(3)} BHD';

  /// Creates a copy of this [CafeBranch] with updated fields.
  CafeBranch copyWith({
    String? id,
    String? name,
    String? neighborhood,
    String? address,
    String? openingHours,
    int? seatingCapacity,
    String? seatingComfort,
    List<String>? availableSeatingZones,
    double? spanishLattePrice,
    double? espressoPrice,
    double? v60Price,
    String? wifiSpeedTier,
    bool? hasPowerOutlets,
    String? noiseLevel,
    bool? hasOutdoorSeating,
    bool? hasParking,
    double? rating,
    List<String>? imageUrls,
    List<String>? categoryTags,
    List<CafeMenuItem>? menu,
  }) {
    return CafeBranch(
      id: id ?? this.id,
      name: name ?? this.name,
      neighborhood: neighborhood ?? this.neighborhood,
      address: address ?? this.address,
      openingHours: openingHours ?? this.openingHours,
      seatingCapacity: seatingCapacity ?? this.seatingCapacity,
      seatingComfort: seatingComfort ?? this.seatingComfort,
      availableSeatingZones:
          availableSeatingZones ?? this.availableSeatingZones,
      spanishLattePrice: spanishLattePrice ?? this.spanishLattePrice,
      espressoPrice: espressoPrice ?? this.espressoPrice,
      v60Price: v60Price ?? this.v60Price,
      wifiSpeedTier: wifiSpeedTier ?? this.wifiSpeedTier,
      hasPowerOutlets: hasPowerOutlets ?? this.hasPowerOutlets,
      noiseLevel: noiseLevel ?? this.noiseLevel,
      hasOutdoorSeating: hasOutdoorSeating ?? this.hasOutdoorSeating,
      hasParking: hasParking ?? this.hasParking,
      rating: rating ?? this.rating,
      imageUrls: imageUrls ?? this.imageUrls,
      categoryTags: categoryTags ?? this.categoryTags,
      menu: menu ?? this.menu,
    );
  }

  /// Converts the [CafeBranch] to a JSON-compatible map.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'neighborhood': neighborhood,
      'address': address,
      'openingHours': openingHours,
      'seatingCapacity': seatingCapacity,
      'seatingComfort': seatingComfort,
      'availableSeatingZones': availableSeatingZones,
      'spanishLattePrice': spanishLattePrice,
      'espressoPrice': espressoPrice,
      'v60Price': v60Price,
      'wifiSpeedTier': wifiSpeedTier,
      'hasPowerOutlets': hasPowerOutlets,
      'noiseLevel': noiseLevel,
      'hasOutdoorSeating': hasOutdoorSeating,
      'hasParking': hasParking,
      'rating': rating,
      'imageUrls': imageUrls,
      'categoryTags': categoryTags,
      'menu': menu.map((item) => item.toMap()).toList(),
    };
  }

  /// Creates a [CafeBranch] instance from a map.
  factory CafeBranch.fromMap(Map<String, Object?> map, {String? docId}) {
    return CafeBranch(
      id: (docId != null && docId.isNotEmpty) ? docId : (map['id'] as String? ?? ''),
      name: map['name'] as String? ?? '',
      neighborhood: map['neighborhood'] as String? ?? '',
      address: map['address'] as String? ?? '',
      openingHours: map['openingHours'] as String? ?? '',
      seatingCapacity: (map['seatingCapacity'] as num?)?.toInt() ?? 0,
      seatingComfort: map['seatingComfort'] as String? ?? 'Not rated',
      availableSeatingZones: (map['availableSeatingZones'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>['Quiet Study Booth (Outlets)', 'Main Lounge'],
      spanishLattePrice: (map['spanishLattePrice'] as num?)?.toDouble() ?? 0.0,
      espressoPrice: (map['espressoPrice'] as num?)?.toDouble() ?? 0.0,
      v60Price: (map['v60Price'] as num?)?.toDouble() ?? 0.0,
      wifiSpeedTier: map['wifiSpeedTier'] as String? ?? 'Moderate (30 Mbps)',
      hasPowerOutlets: map['hasPowerOutlets'] as bool? ?? false,
      noiseLevel: map['noiseLevel'] as String? ?? 'Moderate',
      hasOutdoorSeating: map['hasOutdoorSeating'] as bool? ?? false,
      hasParking: map['hasParking'] as bool? ?? false,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      imageUrls: (map['imageUrls'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      categoryTags: (map['categoryTags'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      menu: (map['menu'] as List<dynamic>?)
              ?.whereType<Map<dynamic, dynamic>>()
              .map((item) => CafeMenuItem.fromMap(Map<String, dynamic>.from(item)))
              .toList() ??
          const <CafeMenuItem>[],
    );
  }

  @override
  String toString() {
    return 'CafeBranch(id: $id, name: $name, neighborhood: $neighborhood, rating: $rating)';
  }
}
