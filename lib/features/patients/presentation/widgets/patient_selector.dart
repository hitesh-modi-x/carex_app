import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../domain/entities.dart';
import '../patient_registration_screen.dart';
import '../patients_providers.dart';

class PatientSelector extends ConsumerStatefulWidget {
  const PatientSelector({
    super.key,
    this.label = 'Patient',
    this.showUploadHeader = false,
    this.showRegister = false,
  });

  final String label;
  final bool showUploadHeader;
  final bool showRegister;

  @override
  ConsumerState<PatientSelector> createState() => _PatientSelectorState();
}

class _PatientSelectorState extends ConsumerState<PatientSelector> {
  String? _selectedId;

  Patient? _resolveSelected(List<Patient> patients) {
    final selectedId = _selectedId;
    if (selectedId != null) {
      for (final patient in patients) {
        if (patient.id == selectedId) {
          return patient;
        }
      }
    }
    for (final patient in patients) {
      if (patient.relationship == PatientRelationship.self) {
        return patient;
      }
    }
    return patients.isEmpty ? null : patients.first;
  }

  void _openRegistration() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PatientRegistrationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(patientsProvider);

    return switch (state) {
      AsyncData(:final value) => value.fold(
        onSuccess: (directory) => _buildData(context, directory),
        onFailure: (failure) => _PatientsStripFailure(
          message: failure.message,
          onRetry: () => ref.invalidate(patientsProvider),
        ),
      ),
      AsyncError(:final error) => _PatientsStripFailure(
        message: _messageForError(error),
        onRetry: () => ref.invalidate(patientsProvider),
      ),
      _ => const _PatientsStripLoading(),
    };
  }

  Widget _buildData(BuildContext context, PatientsDirectory directory) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = _resolveSelected(directory.patients);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.showUploadHeader && selected != null) ...<Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 18,
                backgroundColor: colorScheme.primary,
                child: Text(
                  selected.initials,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Uploading Report For',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                    Text(
                      '${selected.fullName} (${selected.relationshipLabel})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        if (directory.patients.isEmpty)
          Text(
            'No patients registered yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    widget.label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final patient in directory.patients) ...<Widget>[
                  _PatientChip(
                    patient: patient,
                    selected: patient.id == selected?.id,
                    onTap: () => setState(() => _selectedId = patient.id),
                  ),
                  const SizedBox(width: 8),
                ],
                if (widget.showRegister)
                  _RegisterChip(onTap: _openRegistration),
              ],
            ),
          ),
      ],
    );
  }
}

String _messageForError(Object? error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Something went wrong while loading patients.';
}

class _PatientChip extends StatelessWidget {
  const _PatientChip({
    required this.patient,
    required this.selected,
    required this.onTap,
  });

  final Patient patient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: '${patient.fullName}, ${patient.relationshipLabel}',
      child: Material(
        color: selected ? colorScheme.primary : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircleAvatar(
                  radius: 14,
                  backgroundColor: selected
                      ? colorScheme.onPrimary
                      : colorScheme.surfaceContainerHigh,
                  child: Text(
                    patient.initials,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  patient.fullName,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterChip extends StatelessWidget {
  const _RegisterChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: 'Register Patient',
      child: Material(
        color: colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 16,
                  color: colorScheme.onSurface,
                ),
                const SizedBox(width: 6),
                Text(
                  'Register Patient',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PatientsStripLoading extends StatelessWidget {
  const _PatientsStripLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: <Widget>[
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 8),
        Text(
          'Loading patients...',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PatientsStripFailure extends StatelessWidget {
  const _PatientsStripFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: <Widget>[
        Icon(
          Icons.person_off_outlined,
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }
}
