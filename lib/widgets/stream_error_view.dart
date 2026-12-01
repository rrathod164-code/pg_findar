import 'package:flutter/material.dart';
import '../resources/theme.dart';

/// Shared error state view for Firestore-backed StreamBuilders.
class StreamErrorView extends StatelessWidget {
  final Object? error;
  final String title;

  const StreamErrorView({
    super.key,
    this.error,
    this.title = 'Unable to load data',
  });

  @override
  Widget build(BuildContext context) {
    final detail = error
            ?.toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('[cloud_firestore/permission-denied] ', '') ??
        'Please check your internet connection or Firestore permissions.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 46,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF091A2A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              detail,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
