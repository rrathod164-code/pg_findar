import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../resources/theme.dart';
import '../../services/database_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/dashboard_background.dart';
import '../../widgets/stream_error_view.dart';
import '../../widgets/write_review_dialog.dart';
import '../booking/book_visit_screen.dart';
import '../user/user_home_screen.dart';
import '../user/user_my_reviews_screen.dart';

class PgDetailScreen extends StatelessWidget {
  final PGAccommodation? pg;

  const PgDetailScreen({super.key, this.pg});

  static Future<T?> open<T>(BuildContext context, {PGAccommodation? pg}) {
    return Navigator.push<T>(
      context,
      MaterialPageRoute(builder: (context) => PgDetailScreen(pg: pg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String pgName = pg?.name ?? 'Green Valley PG';
    final String pgLocation = pg?.location ?? 'Kalawad Road, Rajkot';
    final double pgRating = pg?.rating ?? 4.8;
    final int pgPrice = pg?.price.toInt() ?? 6500;
    final String pgImage = (pg?.imageUrl != null && pg!.imageUrl.isNotEmpty)
        ? pg!.imageUrl
        : AppPlaceholders.defaultPgImage;

    const Color primaryGreenColor = AppColors.primary;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double imageHeight = (screenHeight * 0.28).clamp(200.0, 230.0);

    Widget buildCircleAction({
      required IconData icon,
      required Color color,
      required VoidCallback onTap,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      );
    }

    Widget buildFacilityCard(String title, bool isAvailable) {
      return Expanded(
        child: Container(
          height: 38,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isAvailable ? Colors.white : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 1,
            ),
            boxShadow: isAvailable
                ? [
                    BoxShadow(
                      color: const Color(0xFF091A2A).withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isAvailable) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 12,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 3),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isAvailable ? FontWeight.bold : FontWeight.w500,
                    color: isAvailable ? Colors.black : const Color(0xFF94A3B8),
                    decoration: isAvailable ? null : TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildContactButton({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF091A2A).withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: Colors.black),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DashboardBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  child: AppImage(
                    imageUrl: pgImage,
                    width: double.infinity,
                    height: imageHeight,
                    fit: BoxFit.cover,
                  ),
                ),

                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        buildCircleAction(
                          icon: Icons.arrow_back,
                          color: Colors.black,
                          onTap: () => Navigator.pop(context),
                        ),
                        if (pg != null)
                          StreamBuilder<Set<String>>(
                            stream: DatabaseService.instance.streamSavedPgIds(),
                            initialData: const {},
                            builder: (context, favSnap) {
                              final isFav =
                                  favSnap.data?.contains(pg!.id) ?? false;
                              return buildCircleAction(
                                icon: isFav
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: isFav ? Colors.red : Colors.black87,
                                onTap: () => DatabaseService.instance
                                    .toggleSavedPg(pg!.id),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          pgName,
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 17,
                                              color: Colors.black87,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                pgLocation,
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Colors.black87,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: () => _showPgReviewsBottomSheet(
                                      context,
                                      pgId: pg?.id ?? '1',
                                      pgName: pgName,
                                      location: pgLocation,
                                    ),
                                    child: StreamBuilder<List<UserReview>>(
                                      stream: DatabaseService.instance
                                          .streamPgReviews(pg?.id ?? '1'),
                                      builder: (context, revSnap) {
                                        final reviews = revSnap.data ?? [];
                                        final reviewCountLabel = reviews.isEmpty
                                            ? 'Write Review'
                                            : '${reviews.length} Review${reviews.length == 1 ? '' : 's'}';
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.star_rounded,
                                                  color: AppColors.starAmber,
                                                  size: 21,
                                                ),
                                                const SizedBox(width: 2),
                                                Text(
                                                  pgRating.toString(),
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Text(
                                              reviewCountLabel,
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            '₹$pgPrice',
                                            style: const TextStyle(
                                              fontSize: 25,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const Text(
                                            '/month',
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF7FA8A2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GestureDetector(
                                            onTap: () =>
                                                _showRoomTypesBottomSheet(
                                                  context,
                                                  pg,
                                                ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFE8F8F4),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: const Color(
                                                    0xFFB9EBDD,
                                                  ),
                                                ),
                                              ),
                                              child: const Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.meeting_room_outlined,
                                                    size: 14,
                                                    color: AppColors.primary,
                                                  ),
                                                  SizedBox(width: 4),
                                                  Text(
                                                    'Rooms',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: AppColors.primary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: (pg == null ||
                                                      pg!.status.toLowerCase() ==
                                                          'active' ||
                                                      pg!.status.toLowerCase() ==
                                                          'approved')
                                                  ? AppColors.primaryLight
                                                  : const Color(0xFFFEF3C7),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  (pg == null ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'active' ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'approved')
                                                      ? Icons.check
                                                      : Icons.schedule,
                                                  size: 16,
                                                  color: (pg == null ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'active' ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'approved')
                                                      ? AppColors.primary
                                                      : const Color(0xFFB45309),
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  (pg == null ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'active' ||
                                                          pg!.status
                                                                  .toLowerCase() ==
                                                              'approved')
                                                      ? 'Verified'
                                                      : pg!.status,
                                                  style: const TextStyle(
                                                    fontSize: 13,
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
                                  ),
                                ],
                              ),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Facilities',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      buildFacilityCard(
                                        'Food',
                                        pg?.hasFood ?? true,
                                      ),
                                      buildFacilityCard(
                                        'AC',
                                        pg?.hasAC ?? true,
                                      ),
                                      buildFacilityCard(
                                        'Wifi',
                                        pg?.hasWifi ?? true,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      buildFacilityCard(
                                        'Parking',
                                        pg?.hasParking ?? true,
                                      ),
                                      buildFacilityCard(
                                        'Laundry',
                                        pg?.hasLaundry ?? true,
                                      ),
                                      buildFacilityCard(
                                        'Geyser',
                                        pg?.hasGeyser ?? true,
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              Column(
                                children: [
                                  const Center(
                                    child: Text(
                                      'About PG',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Center(
                                    child: Text(
                                      (pg?.description != null &&
                                              pg!.description.trim().isNotEmpty)
                                          ? pg!.description.trim()
                                          : '$pgName offers comfortable rooms with modern amenities and hygienic surroundings. Located at $pgLocation, perfect for students and working professionals.',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              Row(
                                children: [
                                  Expanded(
                                    child: buildContactButton(
                                      icon: Icons.call_outlined,
                                      label: 'Call',
                                      onTap: () => _showOwnerContactDialog(
                                        context,
                                        channel: 'Call',
                                        ownerName:
                                            pg?.ownerName ?? 'PG Owner',
                                        ownerPhone:
                                            pg?.ownerPhone ?? '+91 98765 43210',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: buildContactButton(
                                      icon: Icons.chat_bubble_outline_rounded,
                                      label: 'WhatsApp',
                                      onTap: () => _showOwnerContactDialog(
                                        context,
                                        channel: 'WhatsApp',
                                        ownerName:
                                            pg?.ownerName ?? 'PG Owner',
                                        ownerPhone:
                                            pg?.ownerPhone ?? '+91 98765 43210',
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () => BookVisitScreen.open(context, pg: pg),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryGreenColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(
                                    'Book a PG',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  void _showOwnerContactDialog(
    BuildContext context, {
    required String channel,
    required String ownerName,
    required String ownerPhone,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('$channel PG Owner'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ownerName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              ownerPhone,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy Number'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: ownerPhone));
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Copied $ownerPhone for $channel.'),
                    backgroundColor: AppColors.primary,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showPgReviewsBottomSheet(
    BuildContext context, {
    required String pgId,
    required String pgName,
    required String location,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.75,
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Reviews • $pgName',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        WriteReviewDialog.show(
                          context,
                          pg: pg,
                          pgId: pgId,
                          pgName: pgName,
                          location: location,
                        );
                      },
                      icon: const Icon(Icons.rate_review_outlined, size: 18),
                      label: const Text('Write'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: StreamBuilder<List<UserReview>>(
                    stream: DatabaseService.instance.streamPgReviews(pgId),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return StreamErrorView(
                          error: snapshot.error,
                          title: 'Could not load reviews',
                        );
                      }
                      final reviews = snapshot.data ?? [];
                      if (reviews.isEmpty) {
                        return const Center(
                          child: Text(
                            'No reviews yet. Be the first to review!',
                            style: TextStyle(color: Color(0xFF6B7280)),
                          ),
                        );
                      }
                      return ListView.separated(
                        itemCount: reviews.length,
                        separatorBuilder: (_, _) => const Divider(height: 16),
                        itemBuilder: (context, index) {
                          final r = reviews[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    r.userName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        color: AppColors.starAmber,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        r.rating.toStringAsFixed(1),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                r.comment,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRoomTypesBottomSheet(BuildContext context, PGAccommodation? pg) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final currentPg = pg ?? HomeScreen.samplePGs.first;
        final rooms = currentPg.roomsList;

        return SafeArea(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Available Rooms & Sharing',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Text(
                  'Select your preferred room to know exact bed, floor & rent',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: rooms.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      final isFull = room.isFull;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isFull
                                ? Colors.grey.shade200
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isFull
                                    ? Colors.grey.shade100
                                    : const Color(0xFFE8F8F4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.meeting_room_rounded,
                                color: isFull ? Colors.grey : AppColors.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        room.roomNumber,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        room.floor,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${room.sharingType} • ${room.amenities.join(', ')}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF4B5563),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isFull
                                        ? 'No beds available'
                                        : '${room.availableBeds} of ${room.totalBeds} beds available',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isFull
                                          ? Colors.red
                                          : const Color(0xFF10B981),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${room.price.toInt()}',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.black,
                                  ),
                                ),
                                const Text(
                                  '/month',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF9CA3AF),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                ElevatedButton(
                                  onPressed: isFull
                                      ? null
                                      : () {
                                          Navigator.pop(context);
                                          BookVisitScreen.open(
                                            context,
                                            pg: pg,
                                            initialRoom: room,
                                          );
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Select',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
