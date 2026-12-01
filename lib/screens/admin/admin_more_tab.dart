import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pg_findar/screens/user/user_my_reviews_screen.dart';
import 'package:pg_findar/services/auth_service.dart';
import 'package:pg_findar/services/database_service.dart';
import 'package:pg_findar/widgets/logout_dialog.dart';
import 'package:pg_findar/widgets/stream_error_view.dart';

/// Admin More Tab (Screenshot 2)
class AdminMoreTab extends StatefulWidget {
  const AdminMoreTab({super.key});

  @override
  State<AdminMoreTab> createState() => _AdminMoreTabState();
}

class _AdminMoreTabState extends State<AdminMoreTab> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'More',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 28),

          _buildMoreMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Admin Profile & Password',
            onTap: _showEditAdminProfileDialog,
          ),
          _buildMoreMenuItem(
            icon: Icons.star_border_rounded,
            title: 'Reviews',
            onTap: _showReviewsDialog,
          ),
          _buildMoreMenuItem(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            onTap: () => _showInfoDialog(
              'Help & Support',
              'Admin Support Email: admin-support@pgfindar.com\nHelpline: +91 98765 43210\n\nUse Users, Booking, and PGs tabs to moderate accounts, approve properties, and manage bookings.',
            ),
          ),
          _buildMoreMenuItem(
            icon: Icons.lock_outline_rounded,
            title: 'Privacy Policy',
            onTap: () => _showInfoDialog(
              'Privacy Policy',
              'PG Finder collects only required account, booking, and property details to connect tenants with verified PG owners. Admin actions are logged for platform safety.',
            ),
          ),
          _buildMoreMenuItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            isLogout: true,
            onTap: () => LogoutDialog.show(context),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditAdminProfileDialog() async {
    final profile = await AuthService.instance.getCurrentUserProfile();
    if (!mounted) return;
    final nameController =
        TextEditingController(text: profile?.name ?? 'Admin');
    final phoneController =
        TextEditingController(text: profile?.phone ?? '+91 98765 43210');
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Admin Profile & Password'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Admin Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password (optional, 8+ chars)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF13B99D),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              final pass = passwordController.text;
              if (name.isEmpty) return;
              if (pass.isNotEmpty && pass.length < 8) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password must be at least 8 characters.'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                return;
              }
              try {
                await AuthService.instance.updateProfile(
                  name: name,
                  phone: phone,
                  newPassword: pass.isNotEmpty ? pass : null,
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Admin profile updated!'),
                      backgroundColor: Color(0xFF13B99D),
                    ),
                  );
                }
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(() {
      nameController.dispose();
      phoneController.dispose();
      passwordController.dispose();
    });
  }

  void _showInfoDialog(String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showReviewsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Property Reviews'),
          content: SizedBox(
            width: double.maxFinite,
            child: StreamBuilder<List<UserReview>>(
              stream: DatabaseService.instance.streamAllReviews(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return StreamErrorView(
                    error: snapshot.error,
                    title: 'Could not load reviews',
                  );
                }
                final reviews = snapshot.data ?? [];
                if (reviews.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No reviews submitted yet.'),
                  );
                }
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: reviews.length,
                    itemBuilder: (ctx, i) {
                      final r = reviews[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.star, color: Colors.amber),
                        title: Text(r.pgName),
                        subtitle: Text(
                          '${r.rating} ★ • ${r.comment}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            try {
                              await DatabaseService.instance.deleteReview(
                                r.id,
                                r.pgId,
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Delete failed: $e')),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  /// Helper for More Menu items
  Widget _buildMoreMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x33455A64), width: 1),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 24,
                color: isLogout ? Colors.red : Colors.black87,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isLogout ? Colors.red : Colors.black,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward,
                size: 22,
                color: isLogout ? Colors.red : Colors.black87,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
