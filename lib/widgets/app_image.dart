import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pg_findar/resources/theme.dart';

class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final WidgetBuilder? errorBuilder;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    Widget defaultError(BuildContext context) => Container(
      width: width,
      height: height,
      color: AppColors.primaryLight,
      child: const Center(
        child: Icon(
          Icons.home_work_rounded,
          color: AppColors.primary,
          size: 36,
        ),
      ),
    );

    final cleanUrl = imageUrl.trim();

    if (cleanUrl.isEmpty) {
      return defaultError(context);
    }

    if (cleanUrl.startsWith('data:image/')) {
      try {
        final commaIdx = cleanUrl.indexOf(',');
        if (commaIdx != -1) {
          final bytes = base64Decode(cleanUrl.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) {
              return errorBuilder != null
                  ? errorBuilder!(context)
                  : defaultError(context);
            },
          );
        }
      } catch (e) {
        debugPrint('AppImage base64 decode failed: $e');
        return errorBuilder != null
            ? errorBuilder!(context)
            : defaultError(context);
      }
    }

    final bool isNetwork =
        cleanUrl.startsWith('http://') || cleanUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        cleanUrl,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('AppImage network load failed for "$cleanUrl": $error');
          return errorBuilder != null
              ? errorBuilder!(context)
              : defaultError(context);
        },
      );
    }

    return Image.asset(
      cleanUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('AppImage asset load failed for "$cleanUrl": $error');
        return errorBuilder != null
            ? errorBuilder!(context)
            : defaultError(context);
      },
    );
  }
}
