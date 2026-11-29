import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';

class CarexTopBar extends StatelessWidget {
  const CarexTopBar({
    super.key,
    required this.title,
    this.avatarInitial,
    this.onNotificationsPressed,
    this.onBack,
    this.showNotifications = true,
    this.showBrandLabel = true,
  });

  final String title;
  final String? avatarInitial;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onBack;
  final bool showNotifications;
  final bool showBrandLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    void showNoNotifications() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('You have no new notifications.')),
        );
    }

    final initial = avatarInitial;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.92),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: <Widget>[
              if (onBack != null)
                Semantics(
                  label: 'Back',
                  button: true,
                  child: IconButton(
                    onPressed: onBack,
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                    ),
                  ),
                ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  AppAssets.carexIcon,
                  width: 32,
                  height: 32,
                  fit: BoxFit.cover,
                  cacheWidth: 96,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (showBrandLabel)
                      Text(
                        'CAREX',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          letterSpacing: 1.4,
                        ),
                      ),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (showNotifications)
                Semantics(
                  label: 'Notifications',
                  button: true,
                  child: IconButton(
                    onPressed: onNotificationsPressed ?? showNoNotifications,
                    icon: const Icon(
                      Icons.notifications_none_rounded,
                      size: 22,
                    ),
                    style: IconButton.styleFrom(
                      foregroundColor: colorScheme.onSurface,
                    ),
                  ),
                ),
              const SizedBox(width: 4),
              Semantics(
                label: 'Profile avatar',
                image: true,
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme.surfaceContainerHigh,
                  child: initial == null || initial.isEmpty
                      ? Icon(
                          Icons.person_outline_rounded,
                          size: 18,
                          color: colorScheme.onSurfaceVariant,
                        )
                      : Text(
                          initial,
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
