import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_tabs.dart';
import '../../../shared/widgets/carex_top_bar.dart';
import '../../patients/presentation/widgets/patient_selector.dart';
import '../../report_verification/presentation/report_verification_screen.dart';
import '../domain/entities.dart';
import 'report_upload_providers.dart';
import 'widgets/capture_controls.dart';
import 'widgets/compliance_footer.dart';
import 'widgets/file_drop_zone.dart';
import 'widgets/mode_selector.dart';
import 'widgets/portal_sync.dart';
import 'widgets/processing_queue.dart';
import 'widgets/scanner_viewfinder.dart';

class ReportUploadScreen extends ConsumerWidget {
  const ReportUploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reportUploadControllerProvider);
    final controller = ref.read(reportUploadControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final canPop = Navigator.of(context).canPop();

    void notify(String message) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    void present(ReportImportFeedback feedback) {
      switch (feedback.outcome) {
        case ReportImportOutcome.cancelled:
          return;
        case ReportImportOutcome.saved:
          notify('Report saved to this device.');
        case ReportImportOutcome.failed:
          notify(feedback.message ?? 'The report could not be saved.');
      }
    }

    Future<void> run(Future<ReportImportFeedback> Function() action) async {
      final feedback = await action();
      if (!context.mounted) {
        return;
      }
      present(feedback);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            CarexTopBar(
              title: 'Upload Report',
              onBack: canPop ? () => Navigator.of(context).maybePop() : null,
              onAvatarPressed: () => showUserProfile(context, ref),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: <Widget>[
                  const _IntroSection(),
                  const SizedBox(height: 16),
                  const PatientSelector(
                    showUploadHeader: true,
                    showRegister: true,
                  ),
                  const SizedBox(height: 16),
                  UploadModeSelector(
                    mode: state.mode,
                    onChanged: controller.selectMode,
                  ),
                  const SizedBox(height: 16),
                  if (state.mode == ReportUploadMode.camera) ...<Widget>[
                    const ScannerViewfinder(),
                    const SizedBox(height: 10),
                    CaptureControls(
                      isBusy: state.isBusy,
                      onCapture: () => run(controller.captureFromCamera),
                      onRecent: () => run(controller.pickFromGallery),
                      onBatch: () => notify('Batch scanning is coming soon.'),
                    ),
                  ] else
                    FileDropZone(
                      isBusy: state.isBusy,
                      onBrowse: () => run(controller.pickDocument),
                    ),
                  const SizedBox(height: 20),
                  PortalSync(
                    onPortalTap: (portal) {
                      notify('$portal sync is coming soon.');
                    },
                  ),
                  const SizedBox(height: 20),
                  ProcessingQueue(
                    entries: state.queue,
                    onReview: (_) {
                      Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const ReportVerificationScreen(),
                        ),
                      );
                    },
                    onDismiss: controller.dismissEntry,
                    onHistory: () =>
                        notify('Processing history is coming soon.'),
                  ),
                  const SizedBox(height: 20),
                  const ComplianceFooter(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroSection extends StatelessWidget {
  const _IntroSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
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
                  Text(
                    'AI OCR ACTIVE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(
              'V2.4 TELEMETRY',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Scan & Upload',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Capture clinical pathology reports, blood panels, or diagnostic '
          'summaries with zero latency.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
