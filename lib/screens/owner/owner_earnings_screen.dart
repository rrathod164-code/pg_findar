import 'package:flutter/material.dart';
import 'package:pg_findar/models/app_user.dart';
import 'package:pg_findar/resources/owner_theme.dart';
import 'package:pg_findar/screens/user/user_booking_screen.dart';
import 'package:pg_findar/services/auth_service.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';

class OwnerEarningsScreen extends StatelessWidget {
  const OwnerEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Earnings & Payouts',
          style: TextStyle(
            color: OwnerColors.textHeading,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: StreamBuilder<AppUser?>(
          stream: AuthService.instance.streamCurrentUserProfile(),
          builder: (context, userSnap) {
            final bankLabel =
                userSnap.data?.bankAccount.isNotEmpty == true
                    ? userSnap.data!.bankAccount
                    : 'HDFC Bank •••• 4589';

            return StreamBuilder<List<PGBooking>>(
              stream: DatabaseService.instance.streamOwnerBookings(),
              builder: (context, bookSnap) {
                if (bookSnap.hasError) {
                  return StreamErrorView(
                    error: bookSnap.error,
                    title: 'Could not load earnings',
                  );
                }
                final bookings = bookSnap.data ?? [];
                final paidBookings = bookings.where((b) {
                  final s = b.status.toLowerCase();
                  return s == 'confirmed' ||
                      s == 'approved' ||
                      s == 'completed';
                }).toList();

                final netEarnings = paidBookings.fold<double>(
                  0,
                  (acc, b) => acc + b.totalPaid,
                );

                // Group by Month-Year sorted chronologically (newest first)
                final sortedPaid = List<PGBooking>.from(paidBookings)
                  ..sort((a, b) => b.checkInDate.compareTo(a.checkInDate));
                final Map<String, List<PGBooking>> byMonth = {};
                const months = [
                  'January',
                  'February',
                  'March',
                  'April',
                  'May',
                  'June',
                  'July',
                  'August',
                  'September',
                  'October',
                  'November',
                  'December',
                ];
                for (final b in sortedPaid) {
                  final key =
                      '${months[b.checkInDate.month - 1]} ${b.checkInDate.year}';
                  byMonth.putIfAbsent(key, () => []).add(b);
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 95),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              OwnerColors.primary,
                              OwnerColors.primaryDark,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: OwnerColors.primary.withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Net Earnings',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '₹ ${netEarnings.toInt()}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'From ${paidBookings.length} Confirmed & Completed Bookings',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Monthly Breakdown',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: OwnerColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (byMonth.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'No completed or confirmed earnings recorded yet.',
                            style: TextStyle(color: OwnerColors.textGrey),
                          ),
                        )
                      else
                        ...byMonth.entries.map((entry) {
                          final total = entry.value.fold<double>(
                            0,
                            (acc, b) => acc + b.totalPaid,
                          );
                          return _buildMonthlyItem(
                            entry.key,
                            '₹ ${total.toInt()}',
                            '${entry.value.length} Bookings',
                          );
                        }),

                      const SizedBox(height: 24),

                      const Text(
                        'Bank Account Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: OwnerColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE2E8F0),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFF091A2A,
                              ).withValues(alpha: 0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                            BoxShadow(
                              color: const Color(
                                0xFF091A2A,
                              ).withValues(alpha: 0.03),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.account_balance_rounded,
                              color: OwnerColors.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bankLabel,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Text(
                                    'Primary Account for Direct Deposit',
                                    style: TextStyle(
                                      color: OwnerColors.textGrey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: OwnerColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMonthlyItem(String month, String amount, String sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF091A2A).withValues(alpha: 0.07),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: const Color(0xFF091A2A).withValues(alpha: 0.02),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                month,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: const TextStyle(
                  color: OwnerColors.textGrey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: OwnerColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
