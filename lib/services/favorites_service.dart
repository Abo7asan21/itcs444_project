import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../data/mock_coffee_data.dart';
import '../models/cafe_branch.dart';
import '../models/cafe_menu_item.dart';

/// A specialty drink saved by the customer: the menu item plus the cafe
/// that serves it, kept in sync with the "Favorite Specialty Drinks"
/// gallery on the customer profile screen.
class FavoriteDrink {
  final String itemId; // CafeMenuItem.id
  final String cafeId;
  final String name;
  final String cafeName;
  final String neighborhood;
  final String notes; // short tasting-notes summary for the gallery card
  final String imageUrl;

  const FavoriteDrink({
    required this.itemId,
    required this.cafeId,
    required this.name,
    required this.cafeName,
    required this.neighborhood,
    required this.notes,
    required this.imageUrl,
  });

  /// Display label for the gallery card, e.g. 'Roast Craft • Seef'.
  String get cafeLabel => '$cafeName • $neighborhood';

  /// Stable Firestore doc id for this favorite (per cafe + item).
  String get docId => '${cafeId}_$itemId';

  factory FavoriteDrink.fromMenuItem(CafeBranch cafe, CafeMenuItem item) {
    final notes = item.tastingNotes.take(2).join(' & ');
    return FavoriteDrink(
      itemId: item.id,
      cafeId: cafe.id,
      name: item.name,
      cafeName: cafe.name,
      neighborhood: cafe.neighborhood,
      notes: notes.isNotEmpty ? '$notes notes' : item.category,
      imageUrl: item.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'itemId': itemId,
      'cafeId': cafeId,
      'name': name,
      'cafeName': cafeName,
      'neighborhood': neighborhood,
      'notes': notes,
      'imageUrl': imageUrl,
      'savedAt': FieldValue.serverTimestamp(),
    };
  }

  factory FavoriteDrink.fromMap(Map<String, dynamic> map, {String docId = ''}) {
    return FavoriteDrink(
      itemId: map['itemId']?.toString() ?? docId,
      cafeId: map['cafeId']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      cafeName: map['cafeName']?.toString() ?? '',
      neighborhood: map['neighborhood']?.toString() ?? '',
      notes: map['notes']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
    );
  }
}

/// Reactive singleton managing the customer's favorite specialty drinks.
/// Seeded with the demo explorer's curated picks so the profile gallery
/// starts populated; the customer can then add/remove drinks via the heart
/// icon on the item details screen or directly on a gallery card.
class FavoritesService extends ChangeNotifier {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;

  FavoritesService._internal() {
    _seedDemoFavorites();
  }

  bool get _useFirebase => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>> get _favoritesCol =>
      FirebaseFirestore.instance.collection('favorites');

  final List<FavoriteDrink> _favorites = [];

  /// Seed picks (item ids in MockCoffeeData): a pour-over, a Spanish latte,
  /// a cortado and a Geisha V60 across four different cafes.
  static const List<String> _seedItemIds = ['rc_01', 'b22_02', 'td_02', 'dr_01'];

  void _seedDemoFavorites() {
    for (final seedId in _seedItemIds) {
      for (final cafe in MockCoffeeData.mockCafes) {
        for (final item in cafe.menu) {
          if (item.id == seedId) {
            _favorites.add(FavoriteDrink.fromMenuItem(cafe, item));
          }
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  List<FavoriteDrink> get allFavorites => List.unmodifiable(_favorites);
  int get count => _favorites.length;

  bool isFavorite(String itemId, {String? cafeId}) {
    return _favorites.any((f) =>
        f.itemId == itemId && (cafeId == null || f.cafeId == cafeId));
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Toggles an item's favorite state. Returns `true` when the drink was
  /// added, `false` when it was removed.
  bool toggleFavorite({required CafeBranch cafe, required CafeMenuItem item}) {
    if (isFavorite(item.id, cafeId: cafe.id)) {
      _remove(cafeId: cafe.id, itemId: item.id);
      return false;
    }
    final drink = FavoriteDrink.fromMenuItem(cafe, item);
    _favorites.insert(0, drink);
    if (_useFirebase) {
      unawaited(_favoritesCol.doc(drink.docId).set(drink.toMap()));
    }
    notifyListeners();
    return true;
  }

  /// Removes a favorite by item id (used by the profile gallery cards).
  /// Returns `true` when a matching favorite was found and removed.
  bool removeByItemId(String itemId) {
    return _remove(itemId: itemId);
  }

  bool _remove({String? itemId, String? cafeId}) {
    final index = _favorites.indexWhere((f) =>
        (itemId == null || f.itemId == itemId) &&
        (cafeId == null || f.cafeId == cafeId));
    if (index == -1) return false;
    final removed = _favorites.removeAt(index);
    if (_useFirebase) {
      unawaited(_favoritesCol.doc(removed.docId).delete());
    }
    notifyListeners();
    return true;
  }
}
