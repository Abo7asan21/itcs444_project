import '../models/cafe_branch.dart';
import '../models/user_profile.dart';

/// Pre-seeded mock repository containing authentic Bahrain specialty cafes
/// and sample user profiles (both Explorer and Owner roles).
class MockCoffeeData {
  MockCoffeeData._();

  // ---------------------------------------------------------------------------
  // Mock Bahrain Specialty Cafe Branches
  // ---------------------------------------------------------------------------
  static final List<CafeBranch> mockCafes = [
    const CafeBranch(
      id: 'cafe_seef_01',
      name: 'Roast Craft Coffee Roasters',
      neighborhood: 'Seef',
      address: 'Road 2827, Block 428, Seef District (Near Almoayyed Tower)',
      openingHours: '07:00 AM - 11:30 PM',
      seatingCapacity: 65,
      spanishLattePrice: 2.300,
      espressoPrice: 1.400,
      v60Price: 2.600,
      wifiSpeedTier: 'Ultra (150+ Mbps)',
      hasPowerOutlets: true,
      noiseLevel: 'Quiet',
      hasOutdoorSeating: true,
      hasParking: true,
      rating: 4.9,
      imageUrls: [
        'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1442512595331-e89e73853f31?auto=format&fit=crop&w=800&q=80',
      ],
      categoryTags: ['Best for Study', 'Ultra Fast Wi-Fi', 'Power Outlets', 'Specialty V60'],
    ),
    const CafeBranch(
      id: 'cafe_adliya_02',
      name: 'The Dot Specialty Lab',
      neighborhood: 'Adliya',
      address: 'Block 338, Osama Bin Zaid Ave, Adliya Art District',
      openingHours: '08:00 AM - 12:00 AM',
      seatingCapacity: 50,
      spanishLattePrice: 2.500,
      espressoPrice: 1.600,
      v60Price: 2.800,
      wifiSpeedTier: 'Fast (80 Mbps)',
      hasPowerOutlets: true,
      noiseLevel: 'Lively',
      hasOutdoorSeating: true,
      hasParking: false,
      rating: 4.8,
      imageUrls: [
        'https://images.unsplash.com/photo-1554118811-1e0d58224f24?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80',
        'https://images.unsplash.com/photo-1521017432531-fbd92d768814?auto=format&fit=crop&w=800&q=80',
      ],
      categoryTags: ['Specialty V60', 'Art District Vibe', 'Outdoor Garden', 'Lively Social'],
    ),
    const CafeBranch(
      id: 'cafe_saar_03',
      name: 'Black 22 Specialty Cafe',
      neighborhood: 'Saar',
      address: 'Saar Mall Complex, Avenue 25, Saar',
      openingHours: '06:30 AM - 11:00 PM',
      seatingCapacity: 42,
      spanishLattePrice: 2.200,
      espressoPrice: 1.500,
      v60Price: 2.400,
      wifiSpeedTier: 'Fast (80 Mbps)',
      hasPowerOutlets: true,
      noiseLevel: 'Moderate',
      hasOutdoorSeating: false,
      hasParking: true,
      rating: 4.7,
      imageUrls: [
        'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=800&q=80',
      ],
      categoryTags: ['Signature Spanish Latte', 'Cozy Aesthetic', 'Artisan Bakery', 'Remote Work'],
    ),
    const CafeBranch(
      id: 'cafe_zallaq_04',
      name: 'Dose Roasters & Retreat',
      neighborhood: 'Zallaq',
      address: 'Zallaq Springs Lakeside Walk, Zallaq',
      openingHours: '07:00 AM - 01:00 AM',
      seatingCapacity: 85,
      spanishLattePrice: 2.400,
      espressoPrice: 1.500,
      v60Price: 2.600,
      wifiSpeedTier: 'Moderate (30 Mbps)',
      hasPowerOutlets: false,
      noiseLevel: 'Moderate',
      hasOutdoorSeating: true,
      hasParking: true,
      rating: 4.85,
      imageUrls: [
        'https://images.unsplash.com/photo-1447933601403-0c6688de566e?auto=format&fit=crop&w=1200&q=80',
        'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=800&q=80',
      ],
      categoryTags: ['Open Late', 'Scenic Springs', 'Ample Parking', 'Sunset View'],
    ),
  ];

  // ---------------------------------------------------------------------------
  // Mock User Profiles
  // ---------------------------------------------------------------------------
  static final UserProfile sampleCustomer = UserProfile(
    id: 'user_cust_01',
    name: 'Salem Al-Haddad',
    email: 'salem@roastradar.bh',
    phone: '39123456',
    role: UserRole.customer,
    profileImageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80',
    preferredRoast: 'Light',
    preferredBrew: 'V60 Pour-over',
    favoriteDrinkPhotos: const [
      'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
      'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=500&q=80',
    ],
  );

  static final UserProfile sampleOwner = UserProfile(
    id: 'user_owner_01',
    name: 'Noor Al-Khalifa',
    email: 'owner@roastcraft.bh',
    phone: '38887766',
    role: UserRole.cafeOwner,
    profileImageUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80',
    preferredRoast: 'Medium',
    preferredBrew: 'Espresso',
    managedCafeId: 'cafe_seef_01',
    managedCafeName: 'Roast Craft Coffee Roasters',
    managedNeighborhood: 'Seef',
  );
}
