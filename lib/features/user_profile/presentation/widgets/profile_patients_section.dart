import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/result.dart';
import '../../../../shared/widgets/empty_message.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../patients/domain/entities.dart';
import '../../../patients/presentation/patient_registration_screen.dart';
import '../../../patients/presentation/patients_providers.dart';
import '../../../patients/presentation/widgets/patient_list_tile.dart';

class ProfilePatientsSection extends ConsumerWidget {
  const ProfilePatientsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(patientsProvider);

    void registerPatient() {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const PatientRegistrationScreen(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionHeader(title: 'Associated Patients')),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: registerPatient,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.onSurface,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: Text(
                'Register Patient',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        switch (state) {
          AsyncData(:final value) => value.fold(
            onSuccess: (directory) => _PatientsList(
              directory: directory,
              onRegister: registerPatient,
            ),
            onFailure: (failure) => _PatientsFailure(
              message: failure.message,
              onRetry: () => ref.invalidate(patientsProvider),
            ),
          ),
          AsyncError(:final error) => _PatientsFailure(
            message: _messageForError(error),
            onRetry: () => ref.invalidate(patientsProvider),
          ),
          _ => const _PatientsLoading(),
        },
      ],
    );
  }
}

String _messageForError(Object? error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Something went wrong while loading registered patients.';
}

class _PatientsList extends StatelessWidget {
  const _PatientsList({required this.directory, required this.onRegister});

  final PatientsDirectory directory;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (directory.patients.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const EmptyMessage(
            message:
                'No patients registered yet. Register a patient to '
                'link reports to their clinical profile.',
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onRegister,
            style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
            icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
            label: const Text('Register a patient'),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            directory.totalLinkedLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.outline,
            ),
          ),
        ),
        for (var index = 0; index < directory.patients.length; index++)
          Padding(
            padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
            child: PatientListTile(
              key: ValueKey<String>(directory.patients[index].id),
              patient: directory.patients[index],
              onTap: () {
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text(
                        "Opening ${directory.patients[index].fullName}'s "
                        'records is coming soon.',
                      ),
                    ),
                  );
              },
            ),
          ),
      ],
    );
  }
}

class _PatientsLoading extends StatelessWidget {
  const _PatientsLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.2),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'Loading registered patients...',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatientsFailure extends StatelessWidget {
  const _PatientsFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Unable to load registered patients',
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: colorScheme.onSurface),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
