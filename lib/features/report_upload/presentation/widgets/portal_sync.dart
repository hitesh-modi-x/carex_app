import 'package:flutter/material.dart';

class PortalSync extends StatelessWidget {
  const PortalSync({super.key, required this.onPortalTap});

  final ValueChanged<String> onPortalTap;

  static const List<(IconData, String, String)> _portals =
      <(IconData, String, String)>[
        (Icons.local_hospital_outlined, 'Epic MyChart', 'Connected'),
        (Icons.biotech_outlined, 'Quest', 'Link Portal'),
        (Icons.science_outlined, 'Labcorp', 'Link Portal'),
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'DIRECT PORTAL SYNC',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              'Instant Import',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (var index = 0; index < _portals.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: _PortalCard(
                  icon: _portals[index].$1,
                  name: _portals[index].$2,
                  status: _portals[index].$3,
                  onTap: () => onPortalTap(_portals[index].$2),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PortalCard extends StatelessWidget {
  const _PortalCard({
    required this.icon,
    required this.name,
    required this.status,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Column(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
