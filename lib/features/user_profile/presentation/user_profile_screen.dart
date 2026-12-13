import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/result.dart';
import '../../../shared/widgets/carex_top_bar.dart';
import '../../../shared/widgets/section_header.dart';
import '../domain/entities.dart';
import 'user_profile_providers.dart';
import 'widgets/clinical_context_grid.dart';
import 'widgets/membership_card.dart';
import 'widgets/profile_actions.dart';
import 'widgets/profile_footer.dart';
import 'widgets/profile_identity_card.dart';
import 'widgets/profile_patients_section.dart';
import 'widgets/repository_telemetry_card.dart';
import 'widgets/system_preferences_card.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(userProfileProvider);
    final initials = state.value?.fold<String?>(
      onSuccess: (profile) => profile.identity.initials,
      onFailure: (_) => null,
    );

    return Column(
      children: <Widget>[
        CarexTopBar(title: 'User Profile', avatarInitial: initials),
        Expanded(
          child: switch (state) {
            AsyncData(:final value) => value.fold(
              onSuccess: (profile) => _ProfileContent(profile: profile),
              onFailure: (failure) => _ProfileFailure(
                message: failure.message,
                onRetry: () => ref.invalidate(userProfileProvider),
              ),
            ),
            AsyncError(:final error) => _ProfileFailure(
              message: _messageForError(error),
              onRetry: () => ref.invalidate(userProfileProvider),
            ),
            _ => const _ProfileLoading(),
          },
        ),
      ],
    );
  }
}

String _messageForError(Object? error) {
  if (error is AppFailure) {
    return error.message;
  }
  return 'Something went wrong while loading your profile.';
}

class _ProfileContent extends ConsumerWidget {
  const _ProfileContent({required this.profile});

  final UserProfileDetails profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final messenger = ScaffoldMessenger.of(context);

    void notify(String message) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> refresh() async {
      ref.invalidate(userProfileProvider);
      await ref.read(userProfileProvider.future);
    }

    Future<void> confirmSignOut() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Sign out of this device?'),
            content: const Text(
              'Your encrypted health vault stays on this device until you '
              'sign back in.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.error,
                  foregroundColor: colorScheme.onError,
                ),
                child: const Text('Sign out'),
              ),
            ],
          );
        },
      );

      if (confirmed == true && context.mounted) {
        notify('Signed out of this device.');
      }
    }

    return RefreshIndicator(
      onRefresh: refresh,
      color: colorScheme.primary,
      backgroundColor: colorScheme.surfaceContainerLowest,
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _TelemetryStatusRow(
              id: profile.id,
              label: profile.telemetryLabel,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ProfileIdentityCard(
              identity: profile.identity,
              onEditProfile: () => notify('Profile editing is coming soon.'),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: ProfilePatientsSection(),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClinicalContextGrid(contextDetails: profile.clinicalContext),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: RepositoryTelemetryCard(
              telemetry: profile.repository,
              onManage: () =>
                  notify('Health records management is coming soon.'),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: MembershipCard(
              membership: profile.membership,
              onInvoices: () => notify('Invoices are coming soon.'),
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: SectionHeader(title: 'System & Diagnostics Controls'),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SystemPreferencesCard(
              preferences: profile.preferences,
              onChanged: (preference) {
                notify(
                  '${preference.title} '
                  '${preference.enabled ? 'enabled' : 'disabled'}.',
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ProfileActions(
              onExport: () => notify('Preparing your FHIR / PDF export…'),
              onSignOut: confirmSignOut,
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ProfileFooter(
              versionLabel: profile.versionLabel,
              ledgerLabel: profile.ledgerLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryStatusRow extends StatelessWidget {
  const _TelemetryStatusRow({required this.id, required this.label});

  final String id;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'ID #$id',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _ProfileLoading extends StatelessWidget {
  const _ProfileLoading();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading your profile...',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileFailure extends StatelessWidget {
  const _ProfileFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.person_off_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load your profile',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
