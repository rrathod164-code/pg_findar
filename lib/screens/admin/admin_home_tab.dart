import 'package:flutter/material.dart';
import 'package:pg_findar/models/app_user.dart';
import 'package:pg_findar/screens/user/user_booking_screen.dart';
import 'package:pg_findar/screens/user/user_home_screen.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/app_image.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';

/// Admin Home Dashboard Tab
class AdminHomeTab extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const AdminHomeTab({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: DatabaseService.instance.streamAllUsers(),
      builder: (context, userSnap) {
        final usersCount = userSnap.data?.length ?? 0;

        return StreamBuilder<List<PGBooking>>(
          stream: DatabaseService.instance.streamAllBookings(),
          builder: (context, bookSnap) {
            final bookings = bookSnap.data ?? [];
            final bookingsCount = bookings.length;
            final pendingBookingsCount = bookings
                .where((b) => b.status.toLowerCase() == 'pending')
                .length;
            final totalRevenue = bookings
                .where((b) {
                  final s = b.status.toLowerCase();
                  return s == 'confirmed' || s == 'approved' || s == 'completed';
                })
                .fold<double>(0, (acc, b) => acc + b.totalPaid);

            return StreamBuilder<List<PGAccommodation>>(
              stream: DatabaseService.instance.streamAllProperties(),
              builder: (context, pgSnap) {
                if (userSnap.hasError || bookSnap.hasError || pgSnap.hasError) {
                  return StreamErrorView(
                    error: userSnap.error ?? bookSnap.error ?? pgSnap.error,
                    title: 'Could not load admin dashboard',
                  );
                }
                final pgs = pgSnap.data ?? [];
                final pgsCount = pgs.length;
                final pendingPgsCount = pgs
                    .where((p) => p.status.toLowerCase() == 'pending')
                    .length;
                final latestBooking =
                    bookings.isNotEmpty ? bookings.first : null;

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 12.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopAppBar(
                        context,
                        pendingBookings: pendingBookingsCount,
                        pendingPgs: pendingPgsCount,
                      ),
                      const SizedBox(height: 24),
                      _buildWelcomeHeader(),
                      const SizedBox(height: 28),
                      _buildStatsGrid(
                        usersCount: usersCount,
                        bookingsCount: bookingsCount,
                        pgsCount: pgsCount,
                        revenue: totalRevenue.toInt(),
                      ),
                      const SizedBox(height: 28),
                      _buildTodaysBookingSection(latestBooking),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Top App Bar (Hamburger menu on left, notification bell & profile avatar on right)
  Widget _buildTopAppBar(
    BuildContext context, {
    required int pendingBookings,
    required int pendingPgs,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () {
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
                      leading: const Icon(Icons.people_outline_rounded),
                      title: const Text('Manage Users'),
                      onTap: () {
                        Navigator.pop(ctx);
                        onNavigateTab?.call(1);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.book_outlined),
                      title: const Text('Manage Bookings'),
                      onTap: () {
                        Navigator.pop(ctx);
                        onNavigateTab?.call(2);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.other_houses_outlined),
                      title: const Text('Manage Properties'),
                      onTap: () {
                        Navigator.pop(ctx);
                        onNavigateTab?.call(3);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.more_horiz_rounded),
                      title: const Text('Reviews & Settings'),
                      onTap: () {
                        Navigator.pop(ctx);
                        onNavigateTab?.call(4);
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          icon: const Icon(Icons.menu, size: 28, color: Colors.black87),
        ),
        Row(
          children: [
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Pending Approvals'),
                    content: Text(
                      '• $pendingBookings pending booking request(s)\n• $pendingPgs PG propert${pendingPgs == 1 ? 'y' : 'ies'} awaiting approval',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          onNavigateTab?.call(2);
                        },
                        child: const Text('View Bookings'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF13B99D),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          onNavigateTab?.call(3);
                        },
                        child: const Text('View PGs'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 28,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => onNavigateTab?.call(4),
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0xFFDFE2E6),
                child: Icon(
                  Icons.person_outline_rounded,
                  color: Colors.black54,
                  size: 26,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Greetings Header
  Widget _buildWelcomeHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome Back,',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Admin',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            color: Colors.black,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Manage your PG properties efficiently',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF8294A5),
          ),
        ),
      ],
    );
  }

  /// 2x2 Dashboard Stat Grid
  Widget _buildStatsGrid({
    required int usersCount,
    required int bookingsCount,
    required int pgsCount,
    required int revenue,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.person_outline_rounded,
                title: 'Total Users',
                count: '$usersCount',
                onTap: () => onNavigateTab?.call(1),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.book_outlined,
                title: 'Bookings',
                count: '$bookingsCount',
                onTap: () => onNavigateTab?.call(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                icon: Icons.home_outlined,
                title: 'PGs',
                count: '$pgsCount',
                onTap: () => onNavigateTab?.call(3),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.currency_rupee,
                title: 'Revenue',
                count: '$revenue',
                onTap: () => onNavigateTab?.call(2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Stat Card Helper Widget
  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String count,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 15,
            spreadRadius: 1,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, size: 38, color: const Color(0xFF13B99D)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  count,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }

  /// Today's / Latest Booking Section
  Widget _buildTodaysBookingSection(PGBooking? latestBooking) {
    final pgName = latestBooking?.pg.name ?? 'No Recent Bookings';
    final pgLocation = latestBooking?.pg.location ?? 'Waiting for new bookings';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Latest booking',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 15,
                spreadRadius: 1,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: latestBooking != null
                    ? AppImage(
                        imageUrl: latestBooking.pg.imageUrl,
                        width: 95,
                        height: 85,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 95,
                        height: 85,
                        color: const Color(0xFFE8FDF5),
                        child: const Icon(
                          Icons.calendar_today_rounded,
                          color: Color(0xFF13B99D),
                          size: 32,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pgName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pgLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF8EA0B0),
                      ),
                    ),
                    if (latestBooking != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${latestBooking.userName} • ${latestBooking.status}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF13B99D),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
