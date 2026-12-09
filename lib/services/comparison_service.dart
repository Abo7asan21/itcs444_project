import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/mock_coffee_data.dart';
import '../models/cafe_branch.dart';
import 'auth_service.dart';

/// Represents a user-saved collection of cafes for side-by-side comparison.
class SavedComparisonList {
  final String id;
  final String title;
  final List<String> cafeIds;
  final DateTime createdAt;
  final String? description;

  const SavedComparisonList({
    required this.id,
    required this.title,
    required this.cafeIds,
    required this.createdAt,
    this.description,
  });

  SavedComparisonList copyWith({
    String? id,
    String? title,
    List<String>? cafeIds,
    DateTime? createdAt,
    String? description,
  }) {
    return SavedComparisonList(
      id: id ?? this.id,
      title: title ?? this.title,
      cafeIds: cafeIds ?? this.cafeIds,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'cafeIds': cafeIds,
      'createdAt': createdAt.toIso8601String(),
      'description': description,
    };
  }

  factory SavedComparisonList.fromMap(Map<String, dynamic> map) {
    return SavedComparisonList(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      cafeIds:
          (map['cafeIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      description: map['description'] as String?,
    );
  }
}

/// Filter criteria for the Explore feed.
class FilterCriteria {
  final String searchQuery;
  final String neighborhood;
  final double maxPrice; // In BHD
  final bool mustHavePowerOutlets;
  final bool ultraFastWifiOnly;
  final bool quietOnly;
  final String category;

  const FilterCriteria({
    this.searchQuery = '',
    this.neighborhood = 'All',
    this.maxPrice = 4.000,
    this.mustHavePowerOutlets = false,
    this.ultraFastWifiOnly = false,
    this.quietOnly = false,
    this.category = '',
  });

  FilterCriteria copyWith({
    String? searchQuery,
    String? neighborhood,
    double? maxPrice,
    bool? mustHavePowerOutlets,
    bool? ultraFastWifiOnly,
    bool? quietOnly,
    String? category,
  }) {
    return FilterCriteria(
      searchQuery: searchQuery ?? this.searchQuery,
      neighborhood: neighborhood ?? this.neighborhood,
      maxPrice: maxPrice ?? this.maxPrice,
      mustHavePowerOutlets: mustHavePowerOutlets ?? this.mustHavePowerOutlets,
      ultraFastWifiOnly: ultraFastWifiOnly ?? this.ultraFastWifiOnly,
      quietOnly: quietOnly ?? this.quietOnly,
      category: category ?? this.category,
    );
  }

  /// Number of non-default filter rules currently applied
  int get activeRuleCount {
    int count = 0;

    if (neighborhood != 'All') count++;
    if (maxPrice < 3.99) count++;
    if (mustHavePowerOutlets) count++;
    if (ultraFastWifiOnly) count++;
    if (quietOnly) count++;
    if (category.isNotEmpty) count++;

    return count;
  }

  bool get isDefault => activeRuleCount == 0 && searchQuery.isEmpty;
}

/// Central state manager for multi-cafe comparisons, saved lists,
/// and Explore multi-parameter filtering.
class ComparisonService extends ChangeNotifier {
  // Singleton instance
  static final ComparisonService _instance = ComparisonService._internal();
  factory ComparisonService() => _instance;

  ComparisonService._internal() {
    _initDefaultState();
  }

  // Active comparison IDs (2 to 3 cafes)
  final List<String> _selectedCafeIds = [];
  List<String> get selectedCafeIds => List.unmodifiable(_selectedCafeIds);

  // Saved comparison lists
  final List<SavedComparisonList> _savedLists = [];
  List<SavedComparisonList> get savedLists => List.unmodifiable(_savedLists);

  // Active filter criteria
  FilterCriteria _filterCriteria = const FilterCriteria();
  FilterCriteria get filterCriteria => _filterCriteria;

  // Tab switch navigation request
  int? _requestedTabIndex;
  int? get requestedTabIndex => _requestedTabIndex;

  void consumeRequestedTabIndex() {
    _requestedTabIndex = null;
  }

  void _initDefaultState() {
    // Start cleanly with 0 selected cafes so users pick their own comparison set
    _selectedCafeIds.clear();

    // Pre-seed 2 realistic saved comparison lists for presentation & evaluation
    _savedLists.addAll([
      SavedComparisonList(
        id: 'saved_list_01',
        title: 'Exam Study Spots (Quiet & Outlets)',
        cafeIds: const ['cafe_seef_01', 'cafe_saar_03'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        description:
            'Focus spots with ultra Wi-Fi and power outlets near desks.',
      ),
      SavedComparisonList(
        id: 'saved_list_02',
        title: 'Weekend V60 Hangouts (Block 338 & Zallaq)',
        cafeIds: const ['cafe_adliya_02', 'cafe_zallaq_04'],
        createdAt: DateTime.now().subtract(const Duration(hours: 18)),
        description: 'Outdoor seating and sunset coffee brews across Bahrain.',
      ),
    ]);
  }

  /// Resolved CafeBranch models for currently selected IDs from a live cafe list
  List<CafeBranch> resolveSelectedCafes(List<CafeBranch> allCafes) {
    final list = <CafeBranch>[];
    for (final id in _selectedCafeIds) {
      final match = allCafes.where((c) => c.id == id);
      if (match.isNotEmpty) {
        list.add(match.first);
      }
    }
    return list;
  }

  /// Resolved CafeBranch models for currently selected IDs
  List<CafeBranch> get selectedCafes =>
      resolveSelectedCafes(MockCoffeeData.mockCafes);

  bool isCafeSelected(String cafeId) => _selectedCafeIds.contains(cafeId);

  /// Adds a cafe to comparison if not already selected and under limit (max 3)
  bool addCafeToCompare(String cafeId) {
    if (_selectedCafeIds.contains(cafeId)) return false;
    if (_selectedCafeIds.length >= 3) {
      // Replace last one if at capacity
      _selectedCafeIds.removeLast();
    }
    _selectedCafeIds.add(cafeId);
    notifyListeners();
    return true;
  }

  /// Adds a cafe and triggers navigation to Compare tab (Tab 1)
  void addCafeAndNavigateToCompare(String cafeId) {
    addCafeToCompare(cafeId);
    _requestedTabIndex = 1;
    notifyListeners();
  }

  /// Removes a cafe from comparison (down to 1 or 0 cafes).
  bool removeCafeFromCompare(String cafeId) {
    final removed = _selectedCafeIds.remove(cafeId);
    if (removed) notifyListeners();
    return removed;
  }

  /// Clears all cafes currently selected for comparison.
  void clearComparison() {
    _selectedCafeIds.clear();
    notifyListeners();
  }

  /// Sets a specific preset group of cafes
  void setComparisonPair(List<String> cafeIds) {
    _selectedCafeIds.clear();
    _selectedCafeIds.addAll(cafeIds.take(3));
    notifyListeners();
  }

  /// Saves current active comparison as a named list & syncs to Firestore `users/{uid}`
  SavedComparisonList saveCurrentComparison(
    String title, [
    String? description,
  ]) {
    final newList = SavedComparisonList(
      id: 'saved_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      cafeIds: List.from(_selectedCafeIds),
      createdAt: DateTime.now(),
      description: description?.trim(),
    );
    _savedLists.insert(0, newList);
    notifyListeners();
    _syncSavedListsToFirestore();
    return newList;
  }

  /// Loads a saved list into the active comparison
  void loadSavedList(SavedComparisonList list) {
    setComparisonPair(list.cafeIds);
  }

  /// Deletes a saved list & syncs to Firestore `users/{uid}`
  void deleteSavedList(String id) {
    _savedLists.removeWhere((item) => item.id == id);
    notifyListeners();
    _syncSavedListsToFirestore();
  }

  void _syncSavedListsToFirestore() {
    if (Firebase.apps.isEmpty) return;
    final uid = AuthService().currentUser?.id;
    if (uid == null || uid.isEmpty) return;

    unawaited(
      FirebaseFirestore.instance.collection('users').doc(uid).set({
        'savedComparisonLists': _savedLists.map((l) => l.toMap()).toList(),
      }, SetOptions(merge: true)),
    );
  }

  // ---------------------------------------------------------------------------
  // Explore Filtering Engine
  // ---------------------------------------------------------------------------
  void updateFilterCriteria(FilterCriteria criteria) {
    _filterCriteria = criteria;
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    _filterCriteria = _filterCriteria.copyWith(searchQuery: query);
    notifyListeners();
  }

  void resetFilterCriteria() {
    _filterCriteria = const FilterCriteria();
    notifyListeners();
  }

  /// Applies active multi-parameter filters to a list of cafes
  List<CafeBranch> applyFilters(List<CafeBranch> cafes) {
    return cafes.where((cafe) {
      // 1. Text Search (name, neighborhood, address, category tags)
      if (_filterCriteria.searchQuery.trim().isNotEmpty) {
        final query = _filterCriteria.searchQuery.trim().toLowerCase();
        final matchName = cafe.name.toLowerCase().contains(query);
        final matchNeighborhood = cafe.neighborhood.toLowerCase().contains(
          query,
        );
        final matchAddress = cafe.address.toLowerCase().contains(query);
        final matchTag = cafe.categoryTags.any(
          (t) => t.toLowerCase().contains(query),
        );
        if (!matchName && !matchNeighborhood && !matchAddress && !matchTag) {
          return false;
        }
      }

      // 2. Neighborhood
      if (_filterCriteria.neighborhood != 'All') {
        if (cafe.neighborhood.toLowerCase() !=
            _filterCriteria.neighborhood.toLowerCase()) {
          return false;
        }
      }

      // 3. Price limit (checks Spanish Latte or V60 price)
      final highestMainDrink = cafe.spanishLattePrice > cafe.v60Price
          ? cafe.spanishLattePrice
          : cafe.v60Price;
      if (highestMainDrink > _filterCriteria.maxPrice) {
        return false;
      }

      // 4. Power Outlets
      if (_filterCriteria.mustHavePowerOutlets && !cafe.hasPowerOutlets) {
        return false;
      }

      // 5. Ultra-Fast Wi-Fi only
      if (_filterCriteria.ultraFastWifiOnly &&
          !cafe.wifiSpeedTier.toLowerCase().contains('ultra')) {
        return false;
      }

      // 6. Quiet Environment only
      if (_filterCriteria.quietOnly &&
          cafe.noiseLevel.toLowerCase() != 'quiet') {
        return false;
      }
      
      // 7. Quick Category Filter
      if (_filterCriteria.category.isNotEmpty) {
        if (!cafe.categoryTags.contains(_filterCriteria.category)) {
          return false;
        }
      }
      return true;
    }).toList();
  }
}
