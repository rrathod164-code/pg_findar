import 'package:flutter/material.dart';
import 'package:pg_findar/screens/user/user_booking_screen.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/app_image.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';

/// Admin Booking Tab
class AdminBookingTab extends StatefulWidget {
  const AdminBookingTab({super.key});

  @override
  State<AdminBookingTab> createState() => _AdminBookingTabState();
}

class _AdminBookingTabState extends State<AdminBookingTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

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
            'Booking',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 18),

          // Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFD6F5E8),
              borderRadius: BorderRadius.circular(30),
            ),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: Colors.black87, size: 24),
                hintText: 'Search bookings..',
                hintStyle: TextStyle(
                  color: Color(0xFF7CA397),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Filter Pills Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Confirmed', 'Completed', 'Cancelled'].map((
                filter,
              ) {
                final isSelected = _selectedFilter == filter;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF5DF0A6)
                          : const Color(0xFFC7EADB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      filter,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 18),

          // Bookings Cards List
          Expanded(
            child: StreamBuilder<List<PGBooking>>(
              stream: DatabaseService.instance.streamAllBookings(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return StreamErrorView(
                    error: snapshot.error,
                    title: 'Could not load bookings',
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

                final allBookings = snapshot.data ?? [];
                final filteredBookings = allBookings.where((booking) {
                  final st = booking.status.toLowerCase();
                  final matchesFilter = _selectedFilter == 'All' ||
                      (_selectedFilter == 'Confirmed' &&
                          (st == 'confirmed' || st == 'approved')) ||
                      (_selectedFilter == 'Completed' && st == 'completed') ||
                      (_selectedFilter == 'Pending' && st == 'pending') ||
                      (_selectedFilter == 'Cancelled' && st == 'cancelled');
                  final matchesQuery = query.isEmpty ||
                      booking.pg.name.toLowerCase().contains(query) ||
                      booking.pg.location.toLowerCase().contains(query) ||
                      booking.userName.toLowerCase().contains(query);
                  return matchesFilter && matchesQuery;
                }).toList();

                if (filteredBookings.isEmpty) {
                  return const Center(
                    child: Text(
                      'No bookings found',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredBookings.length,
                  itemBuilder: (context, index) {
                    final booking = filteredBookings[index];
                    final statusLower = booking.status.toLowerCase();

                    Color badgeBgColor;
                    Color badgeTextColor;
                    String displayStatus;
                    if (statusLower == 'confirmed' ||
                        statusLower == 'approved' ||
                        statusLower == 'completed') {
                      badgeBgColor = const Color(0xFFC3F3D8);
                      badgeTextColor = const Color(0xFF2E7D32);
                      displayStatus = statusLower == 'completed'
                          ? 'Completed'
                          : 'Confirmed';
                    } else if (statusLower == 'cancelled') {
                      badgeBgColor = const Color(0xFFFCDADA);
                      badgeTextColor = const Color(0xFFD32F2F);
                      displayStatus = 'Cancelled';
                    } else {
                      badgeBgColor = const Color(0xFFFEE6A8);
                      badgeTextColor = const Color(0xFFB45309);
                      displayStatus = 'Pending';
                    }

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
                              imageUrl: booking.pg.imageUrl,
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
                                  booking.pg.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${booking.userName} • ${booking.pg.location}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () => _showBookingManageSheet(booking),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: badgeBgColor,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      displayStatus,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: badgeTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '₹ ${booking.totalPaid.toInt()}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${booking.checkInDate.day}/${booking.checkInDate.month}/${booking.checkInDate.year}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF94A3B8),
                                ),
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

  void _showBookingManageSheet(PGBooking booking) {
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
                'Update Booking • ${booking.pg.name}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('Applicant: ${booking.userName}'),
            ),
            for (final status in ['Pending', 'Confirmed', 'Completed', 'Cancelled'])
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text('Mark as $status'),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    await DatabaseService.instance.updateBookingStatus(
                      booking.id,
                      status,
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Booking updated to $status')),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Update failed: $e'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
              title: const Text(
                'Delete Booking',
                style: TextStyle(color: Colors.redAccent),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                try {
                  await DatabaseService.instance.deleteBooking(booking.id);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Booking deleted.')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Delete failed: $e'),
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
}
