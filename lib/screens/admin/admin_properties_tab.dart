import 'package:flutter/material.dart';
import 'package:pg_findar/resources/theme.dart';
import 'package:pg_findar/screens/user/user_home_screen.dart';
import 'package:pg_findar/services/auth_service.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/app_image.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';

/// Admin Properties / Pgs Tab
class AdminPropertiesTab extends StatefulWidget {
  const AdminPropertiesTab({super.key});

  @override
  State<AdminPropertiesTab> createState() => _AdminPropertiesTabState();
}

class _AdminPropertiesTabState extends State<AdminPropertiesTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase().trim();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Properties',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD6F5E8),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      icon: Icon(Icons.search, color: Colors.black87, size: 22),
                      hintText: 'Search properties..',
                      hintStyle: TextStyle(
                        color: Color(0xFF7CA397),
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _showAddPropertyBottomSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5DF0A6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    '+ Add Property',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Expanded(
            child: StreamBuilder<List<PGAccommodation>>(
              stream: DatabaseService.instance.streamAllProperties(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return StreamErrorView(
                    error: snapshot.error,
                    title: 'Could not load properties',
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF13B99D),
                    ),
                  );
                }

                final allProps = snapshot.data ?? [];
                final filteredProperties = allProps.where((prop) {
                  return query.isEmpty ||
                      prop.name.toLowerCase().contains(query) ||
                      prop.location.toLowerCase().contains(query) ||
                      prop.city.toLowerCase().contains(query);
                }).toList();

                if (filteredProperties.isEmpty) {
                  return const Center(
                    child: Text(
                      'No properties found',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredProperties.length,
                  itemBuilder: (context, index) {
                    final pg = filteredProperties[index];
                    final isActive =
                        pg.status.toLowerCase() == 'active' ||
                        pg.status.toLowerCase() == 'approved';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x06000000),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: AppImage(
                              imageUrl: pg.imageUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pg.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pg.location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                pg.category,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '₹ ${pg.price.toInt()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GestureDetector(
                                    onTap: () => _showPropertyStatusSheet(pg),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? const Color(0xFFC3F3D8)
                                            : (pg.status.toLowerCase() ==
                                                    'inactive'
                                                ? const Color(0xFFFCDADA)
                                                : const Color(0xFFFEE6A8)),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        pg.status,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: isActive
                                              ? const Color(0xFF2E7D32)
                                              : (pg.status.toLowerCase() ==
                                                      'inactive'
                                                  ? const Color(0xFFD32F2F)
                                                  : const Color(0xFFB45309)),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 18,
                                      color: Color(0xFF13B99D),
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () =>
                                        _showAddPropertyBottomSheet(pg),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: Colors.redAccent,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _confirmDeleteProperty(pg),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showPropertyStatusSheet(PGAccommodation pg) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                'Set Status: ${pg.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            for (final status in ['Active', 'Pending', 'Inactive'])
              ListTile(
                leading: Icon(
                  status == 'Active'
                      ? Icons.check_circle_outline
                      : (status == 'Pending'
                          ? Icons.schedule
                          : Icons.block_outlined),
                ),
                title: Text(status),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    await DatabaseService.instance.updatePropertyStatus(
                      pg.id,
                      status,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${pg.name} marked as $status')),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to update status: $e'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteProperty(PGAccommodation pg) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Property?'),
        content: Text('Remove "${pg.name}" permanently from listings?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await DatabaseService.instance.deleteProperty(pg.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${pg.name} deleted.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete property: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// Add or Edit Property Bottom Sheet Dialog
  void _showAddPropertyBottomSheet([PGAccommodation? pgToEdit]) {
    final isEditing = pgToEdit != null;
    final nameController = TextEditingController(text: pgToEdit?.name ?? '');
    final locationController =
        TextEditingController(text: pgToEdit?.location ?? '');
    final cityController =
        TextEditingController(text: pgToEdit?.city ?? 'Rajkot');
    final priceController = TextEditingController(
      text: pgToEdit != null ? pgToEdit.price.toInt().toString() : '',
    );
    final imageController = TextEditingController(
      text: pgToEdit?.imageUrl ?? AppPlaceholders.defaultPgImage,
    );
    final descriptionController =
        TextEditingController(text: pgToEdit?.description ?? '');
    const allowedCategories = ['Boys PG', 'Girls PG', 'Hostels', 'Flats'];
    String selectedCategory =
        allowedCategories.contains(pgToEdit?.category)
            ? pgToEdit!.category
            : 'Boys PG';
    bool hasWifi = pgToEdit?.hasWifi ?? true;
    bool hasAC = pgToEdit?.hasAC ?? false;
    bool hasFood = pgToEdit?.hasFood ?? true;
    bool hasParking = pgToEdit?.hasParking ?? false;
    bool hasLaundry = pgToEdit?.hasLaundry ?? false;
    bool hasGeyser = pgToEdit?.hasGeyser ?? true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? 'Edit Property' : 'Add New Property',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Property Name',
                        hintText: 'e.g. Sunrise PG',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: locationController,
                            decoration: const InputDecoration(
                              labelText: 'Location',
                              hintText: 'e.g. Kalawad Road, Rajkot',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: cityController,
                            decoration: const InputDecoration(
                              labelText: 'City',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Price (Monthly)',
                              hintText: 'e.g. 7000',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        DropdownButton<String>(
                          value: selectedCategory,
                          items: ['Boys PG', 'Girls PG', 'Hostels', 'Flats']
                              .map((t) {
                            return DropdownMenuItem(
                              value: t,
                              child: Text(t),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setSheetState(() {
                                selectedCategory = val;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(
                        labelText: 'Image URL / Asset Path',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final entry in <(String, bool, ValueChanged<bool>)>[
                          ('Wifi', hasWifi, (v) => hasWifi = v),
                          ('AC', hasAC, (v) => hasAC = v),
                          ('Food', hasFood, (v) => hasFood = v),
                          ('Parking', hasParking, (v) => hasParking = v),
                          ('Laundry', hasLaundry, (v) => hasLaundry = v),
                          ('Geyser', hasGeyser, (v) => hasGeyser = v),
                        ])
                          FilterChip(
                            label: Text(entry.$1),
                            selected: entry.$2,
                            onSelected: (v) => setSheetState(() => entry.$3(v)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF13B99D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () async {
                          if (nameController.text.trim().isEmpty) return;
                          final price =
                              double.tryParse(priceController.text.trim()) ??
                              6500;
                          final pgObj = PGAccommodation(
                            id: pgToEdit?.id ??
                                'pg_${DateTime.now().millisecondsSinceEpoch}',
                            name: nameController.text.trim(),
                            location: locationController.text.trim().isEmpty
                                ? 'Kalawad Road, Rajkot'
                                : locationController.text.trim(),
                            city: cityController.text.trim().isEmpty
                                ? 'Rajkot'
                                : cityController.text.trim(),
                            price: price,
                            rating: pgToEdit?.rating ?? 4.8,
                            category: selectedCategory,
                            gender: selectedCategory.contains('Girl')
                                ? 'Girls'
                                : (selectedCategory.contains('Boy')
                                      ? 'Boys'
                                      : 'Both'),
                            imageUrl: imageController.text.trim().isEmpty
                                ? AppPlaceholders.defaultPgImage
                                : imageController.text.trim(),
                            hasWifi: hasWifi,
                            hasAC: hasAC,
                            hasFood: hasFood,
                            hasParking: hasParking,
                            hasLaundry: hasLaundry,
                            hasTV: pgToEdit?.hasTV ?? false,
                            hasFridge: pgToEdit?.hasFridge ?? false,
                            hasGeyser: hasGeyser,
                            isPopular: pgToEdit?.isPopular ?? true,
                            isNearby: pgToEdit?.isNearby ?? false,
                            organizerId: pgToEdit?.organizerId ??
                                (AuthService.instance.currentUid.isNotEmpty
                                    ? AuthService.instance.currentUid
                                    : 'organizer13'),
                            ownerName: pgToEdit?.ownerName ?? 'Renisha Patel',
                            ownerPhone:
                                pgToEdit?.ownerPhone ?? '+91 98765 43210',
                            status: pgToEdit?.status ?? 'Active',
                            description: descriptionController.text.trim(),
                            rooms: pgToEdit?.rooms,
                          );

                          try {
                            if (isEditing) {
                              await DatabaseService.instance
                                  .updateProperty(pgObj);
                            } else {
                              await DatabaseService.instance.addProperty(pgObj);
                            }
                            if (!context.mounted) return;
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEditing
                                      ? 'Property updated!'
                                      : 'Property published to database!',
                                ),
                                backgroundColor: const Color(0xFF13B99D),
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save property: $e'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                        child: Text(
                          isEditing ? 'Update Property' : 'Add Property',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      nameController.dispose();
      locationController.dispose();
      cityController.dispose();
      priceController.dispose();
      imageController.dispose();
      descriptionController.dispose();
    });
  }
}
