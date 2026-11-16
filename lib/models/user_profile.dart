/// Role definition for application users.
enum UserRole {
  customer,
  cafeOwner,
}

/// Extension on [UserRole] providing user-friendly display labels.
extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.customer:
        return 'Coffee Explorer';
      case UserRole.cafeOwner:
        return 'Cafe Owner / Barista';
    }
  }
}

/// User profile representing either a customer (Coffee Explorer)
/// or a cafe owner / barista managing a Bahrain branch.
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String profileImageUrl;

  // Customer-specific preferences
  final String preferredRoast; // e.g., 'Light', 'Medium', 'Dark'
  final String preferredBrew;  // e.g., 'V60 Pour-over', 'Espresso', 'Spanish Latte', 'Cold Brew'
  final List<String> favoriteDrinkPhotos;

  // Owner-specific fields
  final String? managedCafeId;
  final String? managedCafeName;
  final String? managedNeighborhood;

  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.profileImageUrl,
    this.preferredRoast = 'Medium',
    this.preferredBrew = 'V60 Pour-over',
    this.favoriteDrinkPhotos = const <String>[],
    this.managedCafeId,
    this.managedCafeName,
    this.managedNeighborhood,
  });

  /// True if the user is a customer / coffee explorer.
  bool get isCustomer => role == UserRole.customer;

  /// True if the user is a cafe owner or barista.
  bool get isOwner => role == UserRole.cafeOwner;

  /// Creates a copy of this [UserProfile] with updated fields.
  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? profileImageUrl,
    String? preferredRoast,
    String? preferredBrew,
    List<String>? favoriteDrinkPhotos,
    String? managedCafeId,
    String? managedCafeName,
    String? managedNeighborhood,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      preferredRoast: preferredRoast ?? this.preferredRoast,
      preferredBrew: preferredBrew ?? this.preferredBrew,
      favoriteDrinkPhotos: favoriteDrinkPhotos ?? this.favoriteDrinkPhotos,
      managedCafeId: managedCafeId ?? this.managedCafeId,
      managedCafeName: managedCafeName ?? this.managedCafeName,
      managedNeighborhood: managedNeighborhood ?? this.managedNeighborhood,
    );
  }

  /// Converts the [UserProfile] to a JSON-compatible map.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'profileImageUrl': profileImageUrl,
      'preferredRoast': preferredRoast,
      'preferredBrew': preferredBrew,
      'favoriteDrinkPhotos': favoriteDrinkPhotos,
      'managedCafeId': managedCafeId,
      'managedCafeName': managedCafeName,
      'managedNeighborhood': managedNeighborhood,
    };
  }

  /// Creates a [UserProfile] instance from a map.
  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      role: (map['role'] as String?) == 'cafeOwner'
          ? UserRole.cafeOwner
          : UserRole.customer,
      profileImageUrl: map['profileImageUrl'] as String? ?? '',
      preferredRoast: map['preferredRoast'] as String? ?? 'Medium',
      preferredBrew: map['preferredBrew'] as String? ?? 'V60 Pour-over',
      favoriteDrinkPhotos: (map['favoriteDrinkPhotos'] as List<dynamic>?)
              ?.map((item) => item.toString())
              .toList() ??
          const <String>[],
      managedCafeId: map['managedCafeId'] as String?,
      managedCafeName: map['managedCafeName'] as String?,
      managedNeighborhood: map['managedNeighborhood'] as String?,
    );
  }

  @override
  String toString() {
    return 'UserProfile(id: $id, name: $name, role: ${role.name}, managedCafe: $managedCafeName)';
  }
}
