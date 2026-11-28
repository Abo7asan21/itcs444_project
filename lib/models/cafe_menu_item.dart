/// Represents a specialty drink or pastry item on a cafe's curated menu.
class CafeMenuItem {
  final String id;
  final String name;
  final String category; // e.g., 'Pour-Over (V60)', 'Espresso Bar', 'Signature Drinks', 'Pastries'
  final double priceBHD;
  final String description;
  final String beanOrigin; // e.g., 'Ethiopia Yirgacheffe', 'Colombia Huila', 'Artisan Bakery'
  final List<String> tastingNotes; // e.g., ['Jasmine', 'Bergamot', 'Peach']
  final String imageUrl;

  const CafeMenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.priceBHD,
    required this.description,
    required this.beanOrigin,
    required this.tastingNotes,
    required this.imageUrl,
  });

  String get formattedPrice => '${priceBHD.toStringAsFixed(3)} BHD';

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'priceBHD': priceBHD,
      'description': description,
      'beanOrigin': beanOrigin,
      'tastingNotes': tastingNotes,
      'imageUrl': imageUrl,
    };
  }

  factory CafeMenuItem.fromMap(Map<String, Object?> map) {
    return CafeMenuItem(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      category: map['category'] as String? ?? 'Signature Drinks',
      priceBHD: (map['priceBHD'] as num?)?.toDouble() ?? 0.0,
      description: map['description'] as String? ?? '',
      beanOrigin: map['beanOrigin'] as String? ?? '',
      tastingNotes: (map['tastingNotes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      imageUrl: map['imageUrl'] as String? ?? '',
    );
  }
}
