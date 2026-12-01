import 'package:flutter/material.dart';
import 'package:pg_findar/models/app_user.dart';
import 'package:pg_findar/resources/theme.dart';
import 'package:pg_findar/services/auth_service.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/dashboard_background.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';
import '../../widgets/pg_card.dart';
import '../pg_details/pg_list_page.dart';

class PGRoom {
  final String id;
  final String roomNumber;
  final String floor;
  final String sharingType;
  final int totalBeds;
  final int occupiedBeds;
  final double price;
  final List<String> amenities;

  const PGRoom({
    required this.id,
    required this.roomNumber,
    required this.floor,
    required this.sharingType,
    required this.totalBeds,
    this.occupiedBeds = 0,
    required this.price,
    this.amenities = const ['Attached Bath', 'Wi-Fi'],
  });

  int get availableBeds => totalBeds - occupiedBeds;
  bool get isAvailable => availableBeds > 0;
  bool get isFull => occupiedBeds >= totalBeds;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomNumber': roomNumber,
      'floor': floor,
      'sharingType': sharingType,
      'totalBeds': totalBeds,
      'occupiedBeds': occupiedBeds,
      'price': price,
      'amenities': amenities,
    };
  }

  factory PGRoom.fromMap(Map<String, dynamic> map) {
    return PGRoom(
      id: (map['id'] as String?) ?? '',
      roomNumber: (map['roomNumber'] as String?) ?? 'Room 101',
      floor: (map['floor'] as String?) ?? '1st Floor',
      sharingType: (map['sharingType'] as String?) ?? 'Double Sharing',
      totalBeds: (map['totalBeds'] as num?)?.toInt() ?? 2,
      occupiedBeds: (map['occupiedBeds'] as num?)?.toInt() ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 6500,
      amenities: List<String>.from(
        map['amenities'] ?? const ['Attached Bath', 'Wi-Fi'],
      ),
    );
  }
}

class PGAccommodation {
  final String id;
  final String name;
  final String location;
  final String city;
  final double price;
  final double rating;
  final String category;
  final String gender;
  final String imageUrl;
  final bool hasWifi;
  final bool hasAC;
  final bool hasFood;
  final bool hasParking;
  final bool hasLaundry;
  final bool hasTV;
  final bool hasFridge;
  final bool hasGeyser;
  final bool isPopular;
  final bool isNearby;
  final String organizerId;
  String get ownerId => organizerId;
  final String ownerName;
  final String ownerPhone;
  final String status;
  final String description;
  final List<PGRoom>? rooms;

  List<PGRoom> get roomsList {
    if (rooms != null) return rooms!;
    return [
      PGRoom(
        id: '${id}_r101',
        roomNumber: 'Room 101',
        floor: '1st Floor',
        sharingType: 'Single Sharing',
        totalBeds: 1,
        occupiedBeds: 0,
        price: price + 2000,
        amenities: const ['Attached Bath', 'AC', 'Balcony'],
      ),
      PGRoom(
        id: '${id}_r102',
        roomNumber: 'Room 102',
        floor: '1st Floor',
        sharingType: 'Double Sharing',
        totalBeds: 2,
        occupiedBeds: 1,
        price: price,
        amenities: const ['Attached Bath', 'Wi-Fi', 'Study Desk'],
      ),
      PGRoom(
        id: '${id}_r201',
        roomNumber: 'Room 201',
        floor: '2nd Floor',
        sharingType: 'Triple Sharing',
        totalBeds: 3,
        occupiedBeds: 1,
        price: price > 2000 ? price - 1500 : price,
        amenities: const ['Spacious Balcony', 'Wardrobe', 'Wi-Fi'],
      ),
      PGRoom(
        id: '${id}_r202',
        roomNumber: 'Room 202',
        floor: '2nd Floor',
        sharingType: 'Double Sharing',
        totalBeds: 2,
        occupiedBeds: 2,
        price: price,
        amenities: const ['Attached Bath', 'AC'],
      ),
    ];
  }

  PGAccommodation({
    required this.id,
    required this.name,
    required this.location,
    required this.city,
    required this.price,
    required this.rating,
    required this.category,
    required this.imageUrl,
    this.gender = 'Both',
    this.hasWifi = false,
    this.hasAC = false,
    this.hasFood = false,
    this.hasParking = false,
    this.hasLaundry = false,
    this.hasTV = false,
    this.hasFridge = false,
    this.hasGeyser = false,
    this.isPopular = false,
    this.isNearby = false,
    this.organizerId = 'organizer13',
    this.ownerName = 'Renisha Patel',
    this.ownerPhone = '+91 98765 43210',
    this.status = 'Active',
    this.description = '',
    this.rooms,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'city': city,
      'price': price,
      'rating': rating,
      'category': category,
      'gender': gender,
      'imageUrl': imageUrl,
      'hasWifi': hasWifi,
      'hasAC': hasAC,
      'hasFood': hasFood,
      'hasParking': hasParking,
      'hasLaundry': hasLaundry,
      'hasTV': hasTV,
      'hasFridge': hasFridge,
      'hasGeyser': hasGeyser,
      'isPopular': isPopular,
      'isNearby': isNearby,
      'organizerId': organizerId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'status': status,
      'description': description,
      'rooms': (rooms ?? roomsList).map((r) => r.toMap()).toList(),
    };
  }

  factory PGAccommodation.fromMap(Map<String, dynamic> map, String docId) {
    final rawRooms = map['rooms'] as List<dynamic>?;
    return PGAccommodation(
      id: docId,
      name: (map['name'] as String?) ?? 'PG Accommodation',
      location: (map['location'] as String?) ?? '',
      city: (map['city'] as String?) ?? 'Rajkot',
      price: (map['price'] as num?)?.toDouble() ?? 6500,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.5,
      category: (map['category'] as String?) ?? 'Boys PG',
      gender: (map['gender'] as String?) ?? 'Both',
      imageUrl: (map['imageUrl'] as String?) ?? AppPlaceholders.defaultPgImage,
      hasWifi: (map['hasWifi'] as bool?) ?? false,
      hasAC: (map['hasAC'] as bool?) ?? false,
      hasFood: (map['hasFood'] as bool?) ?? false,
      hasParking: (map['hasParking'] as bool?) ?? false,
      hasLaundry: (map['hasLaundry'] as bool?) ?? false,
      hasTV: (map['hasTV'] as bool?) ?? false,
      hasFridge: (map['hasFridge'] as bool?) ?? false,
      hasGeyser: (map['hasGeyser'] as bool?) ?? false,
      isPopular: (map['isPopular'] as bool?) ?? false,
      isNearby: (map['isNearby'] as bool?) ?? false,
      organizerId: (map['organizerId'] as String?) ?? 'organizer13',
      ownerName: (map['ownerName'] as String?) ?? 'Renisha Patel',
      ownerPhone: (map['ownerPhone'] as String?) ?? '+91 98765 43210',
      status: (map['status'] as String?) ?? 'Active',
      description: (map['description'] as String?) ?? '',
      rooms: rawRooms
          ?.map((r) => PGRoom.fromMap(Map<String, dynamic>.from(r as Map)))
          .toList(),
    );
  }

  List<String> get facilities {
    final List<String> list = [];
    if (hasWifi) list.add('Wifi');
    if (hasAC) list.add('AC');
    if (hasFood) list.add('Food');
    if (hasParking) list.add('Parking');
    if (hasLaundry) list.add('Laundry');
    if (hasTV) list.add('TV');
    if (hasFridge) list.add('Fridge');
    if (hasGeyser) list.add('Geyser');
    return list;
  }

  bool hasFacility(String facility) {
    switch (facility.toLowerCase()) {
      case 'wifi':
        return hasWifi;
      case 'ac':
        return hasAC;
      case 'food':
        return hasFood;
      case 'parking':
        return hasParking;
      case 'laundry':
        return hasLaundry;
      case 'tv':
        return hasTV;
      case 'fridge':
        return hasFridge;
      case 'geyser':
      case 'gyser':
        return hasGeyser;
      default:
        return false;
    }
  }

  int matchingFacilitiesCount(List<String> selectedFacilities) {
    if (selectedFacilities.isEmpty) return 0;
    int count = 0;
    for (final facility in selectedFacilities) {
      if (hasFacility(facility)) {
        count++;
      }
    }
    return count;
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static final List<PGAccommodation> samplePGs = [
    PGAccommodation(
      id: '1',
      name: 'Green Valley PG',
      location: 'Kalawad Road, Rajkot',
      city: 'Rajkot',
      price: 6500,
      rating: 4.8,
      category: 'Boys PG',
      gender: 'Boys',
      imageUrl: AppPlaceholders.defaultPgImage,
      hasWifi: true,
      hasAC: true,
      hasFood: true,
      hasParking: true,
      hasLaundry: true,
      hasTV: true,
      hasFridge: true,
      hasGeyser: true,
      isPopular: true,
      isNearby: false,
    ),
    PGAccommodation(
      id: '2',
      name: 'Sunshine Residency',
      location: '150 Feet Ring Road, Rajkot',
      city: 'Rajkot',
      price: 7500,
      rating: 4.9,
      category: 'Girls PG',
      gender: 'Girls',
      imageUrl: 'assets/images/Sunshine.png',
      hasWifi: true,
      hasAC: true,
      hasFood: true,
      hasParking: false,
      hasLaundry: true,
      hasTV: true,
      hasFridge: true,
      hasGeyser: true,
      isPopular: true,
      isNearby: false,
    ),
    PGAccommodation(
      id: '3',
      name: 'Comfort Stay PG',
      location: 'University Road, Rajkot',
      city: 'Rajkot',
      price: 5500,
      rating: 4.5,
      category: 'Hostels',
      gender: 'Both',
      imageUrl: 'assets/images/Comfert.png',
      hasWifi: true,
      hasAC: false,
      hasFood: true,
      hasParking: true,
      hasLaundry: true,
      hasTV: true,
      hasFridge: true,
      hasGeyser: true,
      isPopular: true,
      isNearby: true,
    ),
    PGAccommodation(
      id: '4',
      name: 'Royal PG',
      location: 'Rajkot , Gujarat',
      city: 'Rajkot',
      price: 6500,
      rating: 4.7,
      category: 'Boys PG',
      gender: 'Boys',
      imageUrl: 'assets/images/royal.png',
      hasWifi: true,
      hasAC: true,
      hasFood: true,
      hasParking: true,
      hasLaundry: false,
      hasTV: false,
      hasFridge: false,
      hasGeyser: true,
      isPopular: false,
      isNearby: true,
    ),
    PGAccommodation(
      id: '5',
      name: 'Shanti Girls PG',
      location: 'Astron Chowk, Rajkot',
      city: 'Rajkot',
      price: 7000,
      rating: 4.6,
      category: 'Girls PG',
      gender: 'Girls',
      imageUrl: 'assets/images/Shanti.png',
      hasWifi: true,
      hasAC: false,
      hasFood: true,
      hasParking: false,
      hasLaundry: true,
      hasTV: true,
      hasFridge: true,
      hasGeyser: true,
      isPopular: false,
      isNearby: true,
    ),
    PGAccommodation(
      id: '6',
      name: 'Metro Heights Luxury Flat',
      location: 'Mavdi, Rajkot',
      city: 'Rajkot',
      price: 8500,
      rating: 4.5,
      category: 'Flats',
      gender: 'Both',
      imageUrl: 'assets/images/metro.png',
      hasWifi: true,
      hasAC: true,
      hasFood: false,
      hasParking: true,
      hasLaundry: true,
      hasTV: true,
      hasFridge: true,
      hasGeyser: true,
      isPopular: false,
      isNearby: false,
    ),
  ];

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCity = 'Rajkot';
  final List<String> _cities = const [
    'Rajkot',
    'Ahmedabad',
    'Surat',
    'Vadodara',
    'Gandhinagar',
    'All Cities',
  ];

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select City',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF091A2A),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _cities.map((city) {
                    final selected = _selectedCity == city;
                    return ChoiceChip(
                      label: Text(city),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      backgroundColor: const Color(0xFFF1F5F9),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : const Color(0xFF091A2A),
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedCity = city);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    const double horizontalPadding = 16.0;

    void openCategory(String category) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PGListPage(
            title: category,
            listType: PGListType.category,
            categoryFilter: category,
            selectedCity: _selectedCity,
          ),
        ),
      );
    }

    Widget buildCategoryItem({
      required String title,
      required IconData icon,
      required Color color,
      VoidCallback? onTap,
    }) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF091A2A).withValues(alpha: 0.07),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: const Color(0xFF091A2A).withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Icon(icon, color: const Color(0xFF091A2A), size: 19),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF091A2A),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildPGCard(PGAccommodation pg, Set<String> favoriteIds) {
      return PGCard(
        pg: pg,
        isFavorited: favoriteIds.contains(pg.id),
        onFavoriteToggle: () {
          DatabaseService.instance.toggleSavedPg(pg.id);
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DashboardBackground(
        child: SafeArea(
          child: StreamBuilder<AppUser?>(
            stream: AuthService.instance.streamCurrentUserProfile(),
            builder: (context, userSnap) {
              final rawName = userSnap.data?.name ?? 'User';
              final firstName = rawName.trim().split(' ').first;

              return StreamBuilder<Set<String>>(
                stream: DatabaseService.instance.streamSavedPgIds(),
                initialData: const {},
                builder: (context, favSnap) {
                  final favoriteIds = favSnap.data ?? const {};

                  return StreamBuilder<List<PGAccommodation>>(
                    stream: DatabaseService.instance.streamApprovedProperties(),
                    builder: (context, pgSnap) {
                      if (pgSnap.hasError) {
                        return StreamErrorView(
                          error: pgSnap.error,
                          title: 'Could not load PGs',
                        );
                      }
                      final allPgs = pgSnap.data ?? const <PGAccommodation>[];

                      final cityFiltered = _selectedCity == 'All Cities'
                          ? allPgs
                          : allPgs
                              .where(
                                (p) =>
                                    p.city.toLowerCase() ==
                                    _selectedCity.toLowerCase(),
                              )
                              .toList();

                      final displayList = cityFiltered;

                      final popularList = displayList
                          .where((pg) => pg.isPopular || pg.rating >= 4.5)
                          .toList();
                      final rawNearby = displayList
                          .where((pg) => pg.isNearby || !pg.isPopular)
                          .toList();
                      final nearbyList =
                          rawNearby.isNotEmpty ? rawNearby : displayList;

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                left: horizontalPadding,
                                right: horizontalPadding,
                                top: screenHeight * 0.02,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Hello, $firstName',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF091A2A),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Find your perfect PG',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Color(0xFF758595),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: _showCityPicker,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.8,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            color: Color(0xFFE53935),
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            _selectedCity == 'All Cities'
                                                ? 'All Cities'
                                                : '$_selectedCity, Gujarat',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF091A2A),
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 16,
                                            color: Color(0xFF091A2A),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 16,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  readOnly: true,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => PGListPage(
                                          title: 'Search PGs',
                                          listType: PGListType.all,
                                          selectedCity: _selectedCity,
                                          autoFocusSearch: true,
                                        ),
                                      ),
                                    );
                                  },
                                  decoration: const InputDecoration(
                                    hintText: AppPlaceholders.searchHint,
                                    hintStyle: TextStyle(
                                      color: Color(0xFFB0BAC5),
                                      fontSize: 14,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: Color(0xFF758595),
                                      size: 22,
                                    ),
                                    suffixIcon: Padding(
                                      padding: EdgeInsets.only(right: 6),
                                      child: Icon(
                                        Icons.tune_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    errorBorder: InputBorder.none,
                                    disabledBorder: InputBorder.none,
                                    filled: false,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Browse by Category',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF091A2A),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PGListPage(
                                            title: 'All PGs',
                                            listType: PGListType.all,
                                            selectedCity: _selectedCity,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'See All',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: buildCategoryItem(
                                      title: 'Boys PG',
                                      icon: Icons.person_rounded,
                                      color: AppColors.primaryLight,
                                      onTap: () => openCategory('Boys PG'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: buildCategoryItem(
                                      title: 'Girls PG',
                                      icon: Icons.person_3_rounded,
                                      color: const Color(0xFFFFF0F5),
                                      onTap: () => openCategory('Girls PG'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: buildCategoryItem(
                                      title: 'Hostels',
                                      icon: Icons.domain_rounded,
                                      color: const Color(0xFFF0FDF4),
                                      onTap: () => openCategory('Hostels'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: buildCategoryItem(
                                      title: 'Flats',
                                      icon: Icons.apartment_rounded,
                                      color: const Color(0xFFFFF8EE),
                                      onTap: () => openCategory('Flats'),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 18),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Popular PGs',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF091A2A),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PGListPage(
                                            title: 'Popular PGs',
                                            listType: PGListType.popular,
                                            selectedCity: _selectedCity,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'See All',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(
                              height: 242,
                              child: popularList.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'No PGs found in $_selectedCity yet.',
                                            style: const TextStyle(
                                              color: Color(0xFF758595),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                _selectedCity = 'All Cities';
                                              });
                                            },
                                            child: const Text('Show All Cities'),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      padding: const EdgeInsets.only(
                                        left: horizontalPadding - 8,
                                        right: horizontalPadding - 8,
                                      ),
                                      itemCount: popularList.length,
                                      itemBuilder: (context, index) {
                                        return buildPGCard(
                                          popularList[index],
                                          favoriteIds,
                                        );
                                      },
                                    ),
                            ),

                            const SizedBox(height: 18),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Nearby You',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF091A2A),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => PGListPage(
                                            title: 'Nearby PGs',
                                            listType: PGListType.nearby,
                                            selectedCity: _selectedCity,
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'See All',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(
                              height: 242,
                              child: nearbyList.isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'No nearby PGs in $_selectedCity yet.',
                                            style: const TextStyle(
                                              color: Color(0xFF758595),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                _selectedCity = 'All Cities';
                                              });
                                            },
                                            child: const Text('Show All Cities'),
                                          ),
                                        ],
                                      ),
                                    )
                                  : ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      padding: const EdgeInsets.only(
                                        left: horizontalPadding - 8,
                                        right: horizontalPadding - 8,
                                      ),
                                      itemCount: nearbyList.length,
                                      itemBuilder: (context, index) {
                                        return buildPGCard(
                                          nearbyList[index],
                                          favoriteIds,
                                        );
                                      },
                                    ),
                            ),

                            const SizedBox(height: 95),
                          ],
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
