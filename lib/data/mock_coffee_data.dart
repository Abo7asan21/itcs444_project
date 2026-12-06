import '../models/cafe_branch.dart';
import '../models/cafe_menu_item.dart';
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
      seatingComfort: 'Plush Armchairs & Sofas',
      availableSeatingZones: [
        'Quiet Study Booth (Outlets)',
        'Outdoor Patio',
        'Main Lounge',
      ],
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
      menu: [
        CafeMenuItem(
          id: 'rc_01',
          name: 'Ethiopian Guji V60',
          category: 'Pour-Over (V60)',
          priceBHD: 2.600,
          description: 'Clean, aromatic hand-brewed pour-over highlighting floral sweetness.',
          beanOrigin: 'Ethiopia Guji (Natural)',
          tastingNotes: ['Jasmine', 'Bergamot', 'Peach'],
          imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'rc_02',
          name: 'Double Espresso Reserve',
          category: 'Espresso Bar',
          priceBHD: 1.400,
          description: 'Syrupy, balanced double shot pulled on La Marzocco Linea PB.',
          beanOrigin: 'Colombia Huila',
          tastingNotes: ['Dark Chocolate', 'Caramel', 'Hazelnut'],
          imageUrl: 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'rc_03',
          name: 'Signature Iced Spanish Latte',
          category: 'Signature Drinks',
          priceBHD: 2.300,
          description: 'Velvety espresso layered over chilled Jersey milk and condensed milk.',
          beanOrigin: 'Brazil Cerrado',
          tastingNotes: ['Sweet Cream', 'Toffee', 'Cocoa'],
          imageUrl: 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'rc_04',
          name: 'Cardamom Honey Croissant',
          category: 'Pastries',
          priceBHD: 1.850,
          description: 'Flaky French butter laminated pastry glazed with Bahraini wildflower honey.',
          beanOrigin: 'In-House Artisan Bakery',
          tastingNotes: ['Cardamom', 'Cultured Butter', 'Honey'],
          imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=500&q=80',
        ),
      ],
    ),
    const CafeBranch(
      id: 'cafe_adliya_02',
      name: 'The Dot Specialty Lab',
      neighborhood: 'Adliya',
      address: 'Block 338, Osama Bin Zaid Ave, Adliya Art District',
      openingHours: '08:00 AM - 12:00 AM',
      seatingCapacity: 50,
      seatingComfort: 'Ergonomic Study Benches',
      availableSeatingZones: [
        'Art Courtyard Patio',
        'Main Espresso Bar',
        'Quiet Corner',
      ],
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
      menu: [
        CafeMenuItem(
          id: 'td_01',
          name: 'Colombia Pink Bourbon V60',
          category: 'Pour-Over (V60)',
          priceBHD: 2.800,
          description: 'Vibrant acidity with sparkling red berry finish brewed at 92°C.',
          beanOrigin: 'Colombia Huila',
          tastingNotes: ['Hibiscus', 'Blood Orange', 'Red Currant'],
          imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'td_02',
          name: 'Cortado Lab Edition',
          category: 'Espresso Bar',
          priceBHD: 1.800,
          description: 'Equal parts ristretto and micro-foamed oat or dairy milk.',
          beanOrigin: 'Guatemala Antigua',
          tastingNotes: ['Roasted Almond', 'Milk Chocolate'],
          imageUrl: 'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'td_03',
          name: 'Cascara Nitro Tonic',
          category: 'Signature Drinks',
          priceBHD: 2.500,
          description: 'Chilled coffee cherry tea infused with nitrogen and citrus peel.',
          beanOrigin: 'Panama Boquete',
          tastingNotes: ['Tamarind', 'Yuzu', 'Honey'],
          imageUrl: 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'td_04',
          name: 'Pistachio Rosewater Babka',
          category: 'Pastries',
          priceBHD: 2.100,
          description: 'Swirled brioche loaf topped with crushed roasted pistachios.',
          beanOrigin: 'Block 338 Bakehouse',
          tastingNotes: ['Pistachio', 'Rosewater', 'Vanilla'],
          imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=500&q=80',
        ),
      ],
    ),
    const CafeBranch(
      id: 'cafe_saar_03',
      name: 'Black 22 Specialty Cafe',
      neighborhood: 'Saar',
      address: 'Saar Mall Complex, Avenue 25, Saar',
      openingHours: '06:30 AM - 11:00 PM',
      seatingCapacity: 42,
      seatingComfort: 'Cozy Leather Booths',
      availableSeatingZones: [
        'Quiet Study Booth (Outlets)',
        'Main Lounge',
      ],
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
      menu: [
        CafeMenuItem(
          id: 'b22_01',
          name: 'Kenya AA Pour-Over',
          category: 'Pour-Over (V60)',
          priceBHD: 2.400,
          description: 'Juicy, crisp filter coffee with lingering tropical fruit notes.',
          beanOrigin: 'Kenya Nyeri',
          tastingNotes: ['Blackcurrant', 'Grapefruit', 'Brown Sugar'],
          imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'b22_02',
          name: 'Black 22 Spanish Latte',
          category: 'Signature Drinks',
          priceBHD: 2.200,
          description: 'Saar’s favorite creamy Spanish latte crafted with house-made syrup.',
          beanOrigin: 'Brazil Santos',
          tastingNotes: ['Caramel', 'Condensed Milk', 'Nutty'],
          imageUrl: 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'b22_03',
          name: 'Single Origin Flat White',
          category: 'Espresso Bar',
          priceBHD: 1.900,
          description: 'Silky microfoam poured over a 18g double espresso.',
          beanOrigin: 'Costa Rica Tarrazu',
          tastingNotes: ['Toasted Almond', 'Cocoa'],
          imageUrl: 'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'b22_04',
          name: 'San Sebastian Cheesecake',
          category: 'Pastries',
          priceBHD: 2.500,
          description: 'Caramelized Basque burnt cheesecake served with warm dark chocolate.',
          beanOrigin: 'In-House Kitchen',
          tastingNotes: ['Vanilla Bean', 'Caramelized Crust'],
          imageUrl: 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?auto=format&fit=crop&w=500&q=80',
        ),
      ],
    ),
    const CafeBranch(
      id: 'cafe_zallaq_04',
      name: 'Dose Roasters & Retreat',
      neighborhood: 'Zallaq',
      address: 'Zallaq Springs Lakeside Walk, Zallaq',
      openingHours: '07:00 AM - 01:00 AM',
      seatingCapacity: 85,
      seatingComfort: 'Outdoor Lounge Seating',
      availableSeatingZones: [
        'Lakeside Outdoor Patio',
        'Sunset Lounge',
        'Main Hall',
      ],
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
      menu: [
        CafeMenuItem(
          id: 'dr_01',
          name: 'Geisha Reserve V60',
          category: 'Pour-Over (V60)',
          priceBHD: 2.600,
          description: 'Delicate, tea-like pour-over ideal for sunset lakeside sipping.',
          beanOrigin: 'Guatemala Antigua',
          tastingNotes: ['Orange Blossom', 'White Peach', 'Honey'],
          imageUrl: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'dr_02',
          name: 'Dose Sunset Saffron Latte',
          category: 'Signature Drinks',
          priceBHD: 2.400,
          description: 'Espresso infused with Gulf saffron threads and steamed milk.',
          beanOrigin: 'Ethiopia Sidamo',
          tastingNotes: ['Saffron', 'Vanilla', 'Velvet Cream'],
          imageUrl: 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'dr_03',
          name: 'Classic Americano',
          category: 'Espresso Bar',
          priceBHD: 1.500,
          description: 'Hot or iced double shot over filtered spring water.',
          beanOrigin: 'Colombia Supremo',
          tastingNotes: ['Dark Cocoa', 'Crisp Finish'],
          imageUrl: 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?auto=format&fit=crop&w=500&q=80',
        ),
        CafeMenuItem(
          id: 'dr_04',
          name: 'Salted Caramel Kouign-Amann',
          category: 'Pastries',
          priceBHD: 1.950,
          description: 'Crisp caramelized Breton pastry with sea salt flakes.',
          beanOrigin: 'Zallaq Bakery',
          tastingNotes: ['Salted Caramel', 'Butter'],
          imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=500&q=80',
        ),
      ],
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

  // ---------------------------------------------------------------------------
  // Cafe Lookup & Update Helpers
  // ---------------------------------------------------------------------------
  static CafeBranch? getCafeById(String id) {
    try {
      return mockCafes.firstWhere((c) => c.id == id);
    } catch (_) {
      return mockCafes.isNotEmpty ? mockCafes.first : null;
    }
  }

  static void updateCafe(CafeBranch updated) {
    final index = mockCafes.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      mockCafes[index] = updated;
    } else {
      mockCafes.add(updated);
    }
  }

  // ---------------------------------------------------------------------------
  // Mock Active Coffee Passes & Table Bookings (for Owner Tab 2)
  // ---------------------------------------------------------------------------
  static final List<Map<String, dynamic>> mockTableBookings = [
    {
      'id': 'book_01',
      'customerName': 'Salem Al-Haddad',
      'partySize': 2,
      'timeSlot': '10:30 AM - Today',
      'tableArea': 'Booth near Power Outlets (Quiet Zone)',
      'status': 'Confirmed',
    },
    {
      'id': 'book_02',
      'customerName': 'Fatima Al-Doseri',
      'partySize': 4,
      'timeSlot': '01:00 PM - Today',
      'tableArea': 'Outdoor Patio (Block 338 Garden View)',
      'status': 'Confirmed',
    },
    {
      'id': 'book_03',
      'customerName': 'Zaid Ebrahim',
      'partySize': 1,
      'timeSlot': '04:00 PM - Today',
      'tableArea': 'High-top Bar Bench (Ultra Wi-Fi)',
      'status': 'Seated',
    },
    {
      'id': 'book_04',
      'customerName': 'Reem Bu-Khammas',
      'partySize': 3,
      'timeSlot': '07:30 PM - Today',
      'tableArea': 'Main Lounge',
      'status': 'Pending',
    },
  ];

  static final List<Map<String, dynamic>> mockCoffeePasses = [
    {
      'passId': 'PASS-2026-BH-01',
      'customerName': 'Salem Al-Haddad',
      'tier': 'Specialty V60 Explorer Pass',
      'remainingCups': 8,
      'totalCups': 10,
      'expiryDate': 'Dec 15, 2026',
      'badge': 'Active',
    },
    {
      'passId': 'PASS-2026-BH-02',
      'customerName': 'Dana Al-Ghatam',
      'tier': 'Unlimited Morning Espresso Pass',
      'remainingCups': 19,
      'totalCups': 30,
      'expiryDate': 'Nov 30, 2026',
      'badge': 'Active',
    },
    {
      'passId': 'PASS-2026-BH-03',
      'customerName': 'Hasan Radhi',
      'tier': 'Spanish Latte Connoisseur Card',
      'remainingCups': 3,
      'totalCups': 5,
      'expiryDate': 'Dec 05, 2026',
      'badge': 'Low Balance',
    },
  ];
}