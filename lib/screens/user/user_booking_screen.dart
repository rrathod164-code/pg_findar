import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pg_findar/resources/theme.dart';
import '../../services/database_service.dart';
import 'user_home_screen.dart';
import '../../widgets/app_image.dart';
import '../../widgets/dashboard_background.dart';
import '../../widgets/stream_error_view.dart';
import '../booking/book_visit_screen.dart';
import '../pg_details/pg_detail_screen.dart';
import '../../widgets/write_review_dialog.dart';

class PGBooking {
  final String id;
  final PGAccommodation pg;
  final DateTime checkInDate;
  final DateTime? checkOutDate;
  final String status;
  final String roomType;
  final double totalPaid;
  final String? customDateRange;
  final String userName;
  final String userPhone;
  final String roomNumber;
  final String floor;
  final String userId;
  final String ownerId;
  final String duration;
  final int members;
  final String paymentMode;
  final String visitTime;

  PGBooking({
    required this.id,
    required this.pg,
    required this.checkInDate,
    this.checkOutDate,
    required this.status,
    this.roomType = 'Double Sharing',
    this.totalPaid = 0,
    this.customDateRange,
    this.userName = 'Guest Tenant',
    this.userPhone = '+91 98765 43210',
    this.roomNumber = 'Room 102',
    this.floor = '1st Floor',
    this.userId = '',
    this.ownerId = 'organizer13',
    this.duration = '6 Months',
    this.members = 1,
    this.paymentMode = 'Cash on Delivery',
    this.visitTime = 'Anytime',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pgId': pg.id,
      'pg': pg.toMap(),
      'checkInDate': Timestamp.fromDate(checkInDate),
      'checkOutDate':
          checkOutDate != null ? Timestamp.fromDate(checkOutDate!) : null,
      'status': status,
      'roomType': roomType,
      'totalPaid': totalPaid,
      'customDateRange': customDateRange,
      'userName': userName,
      'userPhone': userPhone,
      'roomNumber': roomNumber,
      'floor': floor,
      'userId': userId,
      'ownerId': ownerId.isEmpty ? pg.ownerId : ownerId,
      'duration': duration,
      'members': members,
      'paymentMode': paymentMode,
      'visitTime': visitTime,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory PGBooking.fromMap(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic val, DateTime fallback) {
      if (val is Timestamp) return val.toDate();
      if (val is String) return DateTime.tryParse(val) ?? fallback;
      return fallback;
    }

    final rawPg = map['pg'] as Map<String, dynamic>?;
    final pgId = (map['pgId'] as String?) ?? (rawPg?['id'] as String?) ?? '1';
    final pgObj = rawPg != null
        ? PGAccommodation.fromMap(rawPg, pgId)
        : HomeScreen.samplePGs.firstWhere(
            (p) => p.id == pgId,
            orElse: () => HomeScreen.samplePGs.first,
          );

    return PGBooking(
      id: docId,
      pg: pgObj,
      checkInDate: parseDate(map['checkInDate'], DateTime.now()),
      checkOutDate: map['checkOutDate'] != null
          ? parseDate(map['checkOutDate'], DateTime.now())
          : null,
      status: (map['status'] as String?) ?? 'pending',
      roomType: (map['roomType'] as String?) ?? 'Double Sharing',
      totalPaid: (map['totalPaid'] as num?)?.toDouble() ?? 0,
      customDateRange: map['customDateRange'] as String?,
      userName: (map['userName'] as String?) ?? 'Guest Tenant',
      userPhone: (map['userPhone'] as String?) ?? '+91 98765 43210',
      roomNumber: (map['roomNumber'] as String?) ?? 'Room 102',
      floor: (map['floor'] as String?) ?? '1st Floor',
      userId: (map['userId'] as String?) ?? '',
      ownerId: (map['ownerId'] as String?) ?? pgObj.ownerId,
      duration: (map['duration'] as String?) ?? '6 Months',
      members: (map['members'] as num?)?.toInt() ?? 1,
      paymentMode: (map['paymentMode'] as String?) ?? 'Cash on Delivery',
      visitTime: (map['visitTime'] as String?) ?? 'Anytime',
    );
  }

  String get dateRangeFormatted {
    if (customDateRange != null && customDateRange!.isNotEmpty) {
      return customDateRange!;
    }
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final inStr =
        '${checkInDate.day} ${months[checkInDate.month - 1]} ${checkInDate.year}';
    if (checkOutDate != null) {
      final outStr =
          '${checkOutDate!.day} ${months[checkOutDate!.month - 1]} ${checkOutDate!.year}';
      return '$inStr - $outStr';
    }
    return inStr;
  }
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  static List<PGBooking> get sampleBookings => staticBookings;

  static final List<PGBooking> staticBookings = [
    PGBooking(
      id: 'b1',
      pg: PGAccommodation(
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
      checkInDate: DateTime(2025, 5, 10),
      checkOutDate: DateTime(2025, 6, 10),
      status: 'completed',
      roomType: 'Double Sharing',
      totalPaid: 13000,
      customDateRange: '10 May 2025 - 10 Jun 2025',
    ),
    PGBooking(
      id: 'b2',
      pg: PGAccommodation(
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
      checkInDate: DateTime(2024, 12, 1),
      checkOutDate: DateTime(2025, 3, 1),
      status: 'completed',
      roomType: 'Double Sharing',
      totalPaid: 19500,
      customDateRange: '1 Dec 2024 - 1 Mar 2025',
    ),
    PGBooking(
      id: 'b3',
      pg: PGAccommodation(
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
        hasLaundry: true,
        hasTV: true,
        hasFridge: true,
        hasGeyser: true,
        isPopular: true,
        isNearby: true,
      ),
      checkInDate: DateTime(2025, 3, 5),
      checkOutDate: DateTime(2025, 5, 5),
      status: 'Cancelled',
      roomType: 'Single Sharing',
      totalPaid: 0,
      customDateRange: '5 Mar 2025 - 5 May 2025',
    ),
  ];

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = const [
    'All',
    'Active',
    'Pending',
    'Completed',
    'Cancelled',
  ];

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFFE2E8F0),
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF4B5563),
          ),
        ),
      ),
    );
  }

  Widget _buildAmenitiesChips(PGAccommodation pg) {
    final List<String> tags = [];
    if (pg.hasAC) tags.add('AC');
    if (pg.hasWifi) tags.add('Wi-Fi');
    if (pg.hasFood) tags.add('Food');
    if (pg.hasLaundry) tags.add('Laundry');

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final tag in tags.take(4))
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              tag,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ),
        if (tags.length > 3)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              '+1 more',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBookingCard(BuildContext context, PGBooking booking) {
    final pg = booking.pg;
    final String statusLower = booking.status.toLowerCase();
    final bool isCancelled = statusLower == 'cancelled';
    final bool isPending = statusLower == 'pending';
    final bool isConfirmed =
        statusLower == 'confirmed' || statusLower == 'approved';

    final Color badgeBg;
    final Color badgeText;
    final String badgeLabel;

    if (isPending) {
      badgeBg = const Color(0xFFFFF6E0);
      badgeText = const Color(0xFFE67E22);
      badgeLabel = 'Pending Approval';
    } else if (isConfirmed) {
      badgeBg = AppColors.successLight;
      badgeText = AppColors.success;
      badgeLabel = 'Confirmed';
    } else if (isCancelled) {
      badgeBg = AppColors.errorLight;
      badgeText = AppColors.error;
      badgeLabel = 'Cancelled';
    } else {
      badgeBg = AppColors.successLight;
      badgeText = AppColors.success;
      badgeLabel = 'Completed';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF091A2A).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFF091A2A).withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppImage(
                  imageUrl: pg.imageUrl,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            pg.name,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF091A2A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            badgeLabel,
                            style: TextStyle(
                              color: badgeText,
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            pg.location.contains(',')
                                ? pg.location
                                : '${pg.location} , Gujarat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF4B5563),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        const Icon(
                          Icons.meeting_room_outlined,
                          size: 13,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${booking.roomNumber} (${booking.floor}) • ${booking.roomType}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Color(0xFF6B7280),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            booking.customDateRange ??
                                '${booking.checkInDate.day}/${booking.checkInDate.month}/${booking.checkInDate.year}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF4B5563),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 3),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹ ${pg.price.toInt()} / month',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF111827),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Total Paid',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                            Text(
                              '₹${booking.totalPaid.toInt()}',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    _buildAmenitiesChips(pg),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(
            height: 1,
            thickness: 1,
            color: Color.fromARGB(255, 134, 142, 158),
          ),
          const SizedBox(height: 10),

          if (isCancelled)
            SizedBox(
              width: double.infinity,
              height: 36,
              child: OutlinedButton(
                onPressed: () => PgDetailScreen.open(context, pg: pg),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: const Text(
                  'View Details',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else if (isPending)
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => PgDetailScreen.open(context, pg: pg),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => _confirmCancelBooking(context, booking),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(
                          color: AppColors.error,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'Cancel Request',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () => PgDetailScreen.open(context, pg: pg),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () => BookVisitScreen.open(context, pg: pg),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'Book Again',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () {
                        WriteReviewDialog.show(
                          context,
                          pg: pg,
                          bookingId: booking.id,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF97316),
                        side: const BorderSide(
                          color: Color(0xFFF97316),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text(
                        'Review',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _confirmCancelBooking(
    BuildContext context,
    PGBooking booking,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: Text(
          'Cancel your pending request for ${booking.pg.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await DatabaseService.instance.updateBookingStatus(
        booking.id,
        'Cancelled',
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking request cancelled.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to cancel booking: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DashboardBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (canPop) ...[
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 40,
                              height: 40,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Color(0xFF091A2A),
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                        const Text(
                          'My Bookings',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF091A2A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'View and manage your past bookings',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF5B6E7D),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: _filters.map(_buildFilterChip).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: StreamBuilder<List<PGBooking>>(
                  stream: DatabaseService.instance.streamUserBookings(),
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
                          color: AppColors.primary,
                        ),
                      );
                    }

                    final allBookings = snapshot.data ?? [];
                    final filtered = allBookings.where((b) {
                      if (_selectedFilter == 'All') return true;
                      final st = b.status.toLowerCase();
                      if (_selectedFilter == 'Active') {
                        return st == 'confirmed' ||
                            st == 'active' ||
                            st == 'approved';
                      }
                      if (_selectedFilter == 'Pending') return st == 'pending';
                      if (_selectedFilter == 'Completed') {
                        return st == 'completed';
                      }
                      if (_selectedFilter == 'Cancelled') {
                        return st == 'cancelled';
                      }
                      return true;
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.calendar_today_rounded,
                                size: 48,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No $_selectedFilter Bookings',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF091A2A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'You have no bookings under this status.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF758595),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 95),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        return _buildBookingCard(context, filtered[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
