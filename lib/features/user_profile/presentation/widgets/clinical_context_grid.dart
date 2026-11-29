import 'package:flutter/material.dart';

import '../../../../shared/widgets/section_header.dart';
import '../../../../shared/widgets/surface_card.dart';
import '../../domain/entities.dart';

class ClinicalContextGrid extends StatelessWidget {
  const ClinicalContextGrid({super.key, required this.contextDetails});

  final ClinicalContext contextDetails;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionHeader(
          title: 'Core Clinical Context',
          trailing: 'EMR Synced',
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _ClinicalCard(
                  label: 'Blood Type',
                  icon: Icons.bloodtype_outlined,
                  value: contextDetails.bloodType,
                  detail: contextDetails.rhLabel,
                  emphasizeValue: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ClinicalCard(
                  label: 'Care Lead',
                  icon: Icons.medical_services_outlined,
                  value: contextDetails.careLeadName,
                  detail: contextDetails.careLeadPractice,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _ClinicalCard(
                  label: 'Emergency',
                  icon: Icons.contact_emergency_outlined,
                  value: contextDetails.emergencyName,
                  detail: contextDetails.emergencyContactLabel,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ClinicalCard(
                  label: 'Portals',
                  icon: Icons.sync_rounded,
                  value: contextDetails.portals,
                  detail: contextDetails.portalIntegration,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClinicalCard extends StatelessWidget {
  const _ClinicalCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.detail,
    this.emphasizeValue = false,
  });

  final String label;
  final IconData icon;
  final String value;
  final String detail;
  final bool emphasizeValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Icon(icon, size: 16, color: colorScheme.secondary),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: emphasizeValue
                ? textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  )
                : textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
