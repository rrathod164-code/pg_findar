import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:pg_findar/resources/theme.dart';
import '../../services/database_service.dart';
import '../../widgets/user_bottom_nav_bar.dart';
import '../../widgets/dashboard_background.dart';
import '../../widgets/stream_error_view.dart';
import '../../widgets/write_review_dialog.dart';

class UserReview {
  final String id;
  final String? bookingId;
  final String pgId;
  final String pgName;
  final String location;
  final String roomType;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final String userId;
  final String userName;

  UserReview({
    required this.id,
    this.bookingId,
    required this.pgId,
    required this.pgName,
    required this.location,
    this.roomType = 'Double Sharing',
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.userId = '',
    this.userName = 'User',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookingId': bookingId,
      'pgId': pgId,
      'pgName': pgName,
      'location': location,
      'roomType': roomType,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
      'userName': userName,
    };
  }

  factory UserReview.fromMap(Map<String, dynamic> map, String docId) {
    final rawDate = map['createdAt'];
    DateTime parsedDate = DateTime.now();
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    }
    return UserReview(
      id: docId,
      bookingId: map['bookingId'] as String?,
      pgId: (map['pgId'] as String?) ?? '1',
      pgName: (map['pgName'] as String?) ?? 'PG Accommodation',
      location: (map['location'] as String?) ?? '',
      roomType: (map['roomType'] as String?) ?? 'Double Sharing',
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
      comment: (map['comment'] as String?) ?? '',
      createdAt: parsedDate,
      userId: (map['userId'] as String?) ?? '',
      userName: (map['userName'] as String?) ?? 'User',
    );
  }

  String get formattedDate {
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
    return '${createdAt.day.toString().padLeft(2, '0')} ${months[createdAt.month - 1]} ${createdAt.year}';
  }
}

class MyReviewsScreen extends StatefulWidget {
  final bool showBottomNav;

  const MyReviewsScreen({super.key, this.showBottomNav = true});

  static final List<UserReview> sampleReviews = [
    UserReview(
      id: 'rev_1',
      pgId: '1',
      pgName: 'Green Valley PG',
      location: 'Kalawad Road, Rajkot',
      roomType: 'Double Sharing',
      rating: 5.0,
      comment:
          'The rooms are extremely clean and spacious. The high-speed Wi-Fi was amazing for my remote work, and hot delicious food is served on time daily!',
      createdAt: DateTime(2025, 5, 12),
    ),
    UserReview(
      id: 'rev_2',
      pgId: '3',
      pgName: 'Royal PG',
      location: 'University Road, Rajkot',
      roomType: 'Triple Sharing',
      rating: 4.0,
      comment:
          'Overall a great stay. The air conditioning works perfectly, though laundry service was occasionally delayed. Prime location close to transit hubs.',
      createdAt: DateTime(2025, 3, 28),
    ),
  ];

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  Future<void> _confirmDeleteReview(UserReview review) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Review?'),
        content: Text('Delete your review for ${review.pgName}?'),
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
      await DatabaseService.instance.deleteReview(review.id, review.pgId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review deleted.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete review: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget buildReviewCard(UserReview review) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.pgName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF091A2A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        review.formattedDate,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF8C9BA8),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  onPressed: () => WriteReviewDialog.show(
                    context,
                    existingReview: review,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _confirmDeleteReview(review),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: List.generate(5, (starIndex) {
                final bool isFilled = starIndex < review.rating.round();
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: isFilled
                        ? AppColors.primary
                        : const Color(0xFFCBD5E1),
                    size: 22,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF4B5563),
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      body: DashboardBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (Navigator.canPop(context)) {
                              Navigator.pop(context);
                            } else {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const BottomNavScreen(initialIndex: 3),
                                ),
                              );
                            }
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Color(0xFF091A2A),
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Text(
                            'My Reviews',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF091A2A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your feedback helps others in the community find their perfect paying guest accommodation.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF5B6E7D),
                        height: 1.4,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Expanded(
                child: StreamBuilder<List<UserReview>>(
                  stream: DatabaseService.instance.streamUserReviews(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return StreamErrorView(
                        error: snapshot.error,
                        title: 'Could not load reviews',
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
                    final reviews = snapshot.data ?? [];
                    if (reviews.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.rate_review_outlined,
                                size: 48,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Reviews Yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF091A2A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Share your stay experience to help others.',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: Color(0xFF758595),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        10,
                        20,
                        widget.showBottomNav ? 95 : 16,
                      ),
                      itemCount: reviews.length,
                      itemBuilder: (context, index) {
                        return buildReviewCard(reviews[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: widget.showBottomNav
          ? CustomBottomNavBar(
              currentIndex: 3,
              onTap: (index) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => BottomNavScreen(initialIndex: index),
                  ),
                  (route) => false,
                );
              },
            )
          : null,
    );
  }
}
