import 'package:flutter/material.dart';

import '../../../../shared/widgets/surface_card.dart';
import '../../domain/entities.dart';

class SystemPreferencesCard extends StatefulWidget {
  const SystemPreferencesCard({
    super.key,
    required this.preferences,
    this.onChanged,
  });

  final List<ProfilePreference> preferences;
  final ValueChanged<ProfilePreference>? onChanged;

  @override
  State<SystemPreferencesCard> createState() => _SystemPreferencesCardState();
}

class _SystemPreferencesCardState extends State<SystemPreferencesCard> {
  late Map<String, bool> _enabled;

  @override
  void initState() {
    super.initState();
    _syncFromPreferences();
  }

  @override
  void didUpdateWidget(SystemPreferencesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.preferences, widget.preferences)) {
      _syncFromPreferences();
    }
  }

  void _syncFromPreferences() {
    _enabled = <String, bool>{
      for (final preference in widget.preferences)
        preference.key: preference.enabled,
    };
  }

  void _toggle(ProfilePreference preference, bool value) {
    setState(() => _enabled[preference.key] = value);
    widget.onChanged?.call(preference.copyWith(enabled: value));
  }

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      for (
        var index = 0;
        index < widget.preferences.length;
        index++
      ) ...<Widget>[
        if (index > 0)
          Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: Theme.of(context).colorScheme.surfaceContainer,
          ),
        _PreferenceRow(
          preference: widget.preferences[index],
          enabled:
              _enabled[widget.preferences[index].key] ??
              widget.preferences[index].enabled,
          onToggle: (value) => _toggle(widget.preferences[index], value),
        ),
      ],
    ];

    return SurfaceCard(
      padding: EdgeInsets.zero,
      borderRadius: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(children: rows),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.preference,
    required this.enabled,
    required this.onToggle,
  });

  final ProfilePreference preference;
  final bool enabled;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isToggle = preference.kind == ProfilePreferenceKind.toggle;
    final badgeLabel = preference.badgeLabel;

    return InkWell(
      onTap: isToggle ? () => onToggle(!enabled) : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _iconFor(preference.key),
                size: 18,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    preference.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    preference.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isToggle)
              Semantics(
                label: '${preference.title} toggle',
                toggled: enabled,
                child: Switch(
                  key: ValueKey<String>('preference-${preference.key}'),
                  value: enabled,
                  onChanged: onToggle,
                ),
              )
            else if (badgeLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryFixed,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSecondaryFixed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(String key) {
    return switch (key) {
      'appleHealth' => Icons.favorite_border_rounded,
      'ocrAlerts' => Icons.notifications_active_outlined,
      'biometricLock' => Icons.lock_outline_rounded,
      'vaultEncryption' => Icons.key_outlined,
      _ => Icons.tune_rounded,
    };
  }
}
