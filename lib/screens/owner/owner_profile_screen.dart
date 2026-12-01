import 'package:flutter/material.dart';
import 'package:pg_findar/models/app_user.dart';
import 'package:pg_findar/resources/owner_theme.dart';
import 'package:pg_findar/services/auth_service.dart';
import '../../widgets/logout_dialog.dart';

class OwnerProfileScreen extends StatelessWidget {
  final VoidCallback? onLogout;

  const OwnerProfileScreen({super.key, this.onLogout});

  void _showEditFieldDialog({
    required BuildContext context,
    required String title,
    required String label,
    required String initialValue,
    bool obscureText = false,
    required Future<void> Function(String value) onSave,
  }) {
    final controller = TextEditingController(text: initialValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: OwnerColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final val = controller.text.trim();
              if (val.isEmpty) return;
              try {
                await onSave(val);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$title updated successfully!'),
                      backgroundColor: OwnerColors.primary,
                    ),
                  );
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString().replaceFirst('Exception: ', '')),
                    backgroundColor: OwnerColors.error,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    const Color headerMint = OwnerColors.primaryTint;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StreamBuilder<AppUser?>(
        stream: AuthService.instance.streamCurrentUserProfile(),
        builder: (context, snapshot) {
          final profile = snapshot.data;
          final ownerName = profile?.name ?? 'Renisha Patel';
          final ownerEmail = profile?.email.isNotEmpty == true
              ? profile!.email
              : 'owner@pgfindar.com';
          final ownerPhone = profile?.phone.isNotEmpty == true
              ? profile!.phone
              : '+91 98765 43210';
          final businessName = profile?.businessName.isNotEmpty == true
              ? profile!.businessName
              : 'Renisha Stays & Residences';
          final bankAccount = profile?.bankAccount.isNotEmpty == true
              ? profile!.bankAccount
              : 'HDFC Bank ****4920';

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 26),
                decoration: const BoxDecoration(
                  color: headerMint,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(36),
                    bottomRight: Radius.circular(36),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Owner Profile',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: OwnerColors.textHeading,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.9),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              AppPlaceholders.defaultUserAvatar,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: OwnerColors.primary,
                                  child: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 38,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        const SizedBox(width: 18),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ownerName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: OwnerColors.textHeading,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ownerEmail,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: OwnerColors.textProfileMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: OwnerColors.primary.withValues(
                                      alpha: 0.3,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 13,
                                      color: OwnerColors.primary,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Verified PG Owner',
                                      style: TextStyle(
                                        color: OwnerColors.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 95),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        context: context,
                        icon: Icons.edit_outlined,
                        title: 'Edit Personal Details',
                        subtitle: ownerName,
                        onTap: () => _showEditFieldDialog(
                          context: context,
                          title: 'Edit Personal Details',
                          label: 'Full Name',
                          initialValue: ownerName,
                          onSave: (val) =>
                              AuthService.instance.updateProfile(name: val),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.phone_outlined,
                        title: 'Phone Number',
                        subtitle: ownerPhone,
                        onTap: () => _showEditFieldDialog(
                          context: context,
                          title: 'Phone Number',
                          label: 'Contact Number',
                          initialValue: ownerPhone,
                          onSave: (val) => AuthService.instance.updateProfile(
                            name: ownerName,
                            phone: val,
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.lock_outline_rounded,
                        title: 'Change Password',
                        subtitle: 'Minimum 8 characters',
                        onTap: () => _showEditFieldDialog(
                          context: context,
                          title: 'Change Password',
                          label: 'New Password',
                          initialValue: '',
                          obscureText: true,
                          onSave: (val) async {
                            if (val.length < 8) {
                              throw Exception(
                                'Password must be at least 8 characters.',
                              );
                            }
                            await AuthService.instance.updateProfile(
                              name: ownerName,
                              newPassword: val,
                            );
                          },
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.storefront_outlined,
                        title: 'Business Information',
                        subtitle: businessName,
                        onTap: () => _showEditFieldDialog(
                          context: context,
                          title: 'Business Information',
                          label: 'Business / Residency Name',
                          initialValue: businessName,
                          onSave: (val) => AuthService.instance.updateProfile(
                            name: ownerName,
                            businessName: val,
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.account_balance_outlined,
                        title: 'Payout Bank Accounts',
                        subtitle: bankAccount,
                        onTap: () => _showEditFieldDialog(
                          context: context,
                          title: 'Payout Bank Account',
                          label: 'Bank Name & Account Last Digits',
                          initialValue: bankAccount,
                          onSave: (val) => AuthService.instance.updateProfile(
                            name: ownerName,
                            bankAccount: val,
                          ),
                        ),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.help_outline_rounded,
                        title: 'Help & Support for Owners',
                        onTap: () => _showOwnerHelpSupportModal(context),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),

                      _buildMenuItem(
                        context: context,
                        icon: Icons.logout_rounded,
                        title: 'Logout',
                        titleColor: OwnerColors.errorAlt,
                        iconColor: OwnerColors.errorAlt,
                        onTap: () => _handleLogout(context),
                      ),
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: OwnerColors.mintDivider,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color titleColor = Colors.black,
    Color iconColor = Colors.black,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: OwnerColors.textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
  }

  void _showOwnerHelpSupportModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Owner Partner Support',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: OwnerColors.textHeading,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Need assistance managing your listings, guest bookings, or monthly earnings payout? We are here to help.',
                style: TextStyle(fontSize: 13, color: OwnerColors.textGrey),
              ),
              const SizedBox(height: 18),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: OwnerColors.primaryTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.email_outlined,
                    color: OwnerColors.primary,
                  ),
                ),
                title: const Text(
                  'Email Support',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('owners@pgfindar.com'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: OwnerColors.primaryTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.phone_in_talk_outlined,
                    color: OwnerColors.primary,
                  ),
                ),
                title: const Text(
                  'Owner Toll-Free Helpline',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('1800-419-PG-OWNER'),
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void _handleLogout(BuildContext context) {
    LogoutDialog.show(context, onLogout: onLogout);
  }
}
