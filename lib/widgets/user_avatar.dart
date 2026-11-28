import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Reusable profile avatar supporting network URLs, local picked files,
/// a warm coffee-toned default guest avatar, and an optional camera edit badge.
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final bool isEditable;
  final VoidCallback? onEditTap;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.radius = 28,
    this.isEditable = false,
    this.onEditTap,
  });

  bool get _hasCustomImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;

    Widget avatarContent;
    if (!_hasCustomImage) {
      avatarContent = _buildDefaultGuestAvatar(size);
    } else if (imageUrl!.startsWith('http')) {
      avatarContent = ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stack) => _buildDefaultGuestAvatar(size),
        ),
      );
    } else if (kIsWeb) {
      avatarContent = ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stack) => _buildDefaultGuestAvatar(size),
        ),
      );
    } else {
      avatarContent = ClipOval(
        child: Image.file(
          File(imageUrl!),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, error, stack) => _buildDefaultGuestAvatar(size),
        ),
      );
    }

    return GestureDetector(
      onTap: isEditable ? onEditTap : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.primaryCaramel.withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: avatarContent,
          ),
          if (isEditable)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppTheme.primaryCaramel,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDefaultGuestAvatar(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryCaramel,
            AppTheme.deepEspresso,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: radius * 1.05,
          color: Colors.white,
        ),
      ),
    );
  }
}
