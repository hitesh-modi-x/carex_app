import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/assets.dart';
import '../health_overview_providers.dart';

class OverviewHeader extends ConsumerWidget {
  const OverviewHeader({super.key, this.onAvatarTap});

  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final firstName = ref
        .watch(healthOverviewProvider)
        .value
        ?.fold(
          onSuccess: (overview) => overview.user.firstName,
          onFailure: (_) => null,
        );
    final initial = firstName == null || firstName.isEmpty
        ? 'C'
        : firstName[0].toUpperCase();
    final avatar = CircleAvatar(
      radius: 16,
      backgroundColor: colorScheme.surfaceContainerHigh,
      child: Text(
        initial,
        style: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SizedBox(
        height: 64,
        child: Row(
          children: <Widget>[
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
            const SizedBox(width: 8),
            Text(
              'Carex',
              style: textTheme.titleLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'OVERVIEW',
              style: textTheme.labelSmall?.copyWith(color: colorScheme.outline),
            ),
            const Spacer(),
            if (onAvatarTap != null)
              Semantics(
                label: 'Open profile',
                button: true,
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey<String>('overview-profile-avatar'),
                    customBorder: const CircleBorder(),
                    onTap: onAvatarTap,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: avatar,
                      ),
                    ),
                  ),
                ),
              )
            else
              Semantics(
                label: 'Profile avatar',
                image: true,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Align(alignment: Alignment.centerRight, child: avatar),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
