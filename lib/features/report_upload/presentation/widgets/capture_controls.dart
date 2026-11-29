import 'package:flutter/material.dart';

class CaptureControls extends StatelessWidget {
  const CaptureControls({
    super.key,
    required this.isBusy,
    required this.onCapture,
    required this.onRecent,
    required this.onBatch,
  });

  final bool isBusy;
  final VoidCallback onCapture;
  final VoidCallback onRecent;
  final VoidCallback onBatch;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        _SquareAction(
          icon: Icons.image_outlined,
          label: 'Recent',
          onTap: onRecent,
        ),
        _ShutterButton(isBusy: isBusy, onCapture: onCapture),
        _SquareAction(
          label: 'Batch',
          onTap: onBatch,
          content: Text(
            '2p',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _SquareAction extends StatelessWidget {
  const _SquareAction({
    this.icon,
    this.content,
    required this.label,
    required this.onTap,
  });

  final IconData? icon;
  final Widget? content;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: icon != null
                    ? Icon(icon, size: 22, color: colorScheme.onSurface)
                    : content,
              ),
              const SizedBox(height: 4),
              Text(
                label,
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

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.isBusy, required this.onCapture});

  final bool isBusy;
  final VoidCallback onCapture;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      enabled: !isBusy,
      label: isBusy ? 'Saving report' : 'Capture report page',
      child: Material(
        color: colorScheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: InkWell(
          key: const ValueKey<String>('capture-report'),
          customBorder: const CircleBorder(),
          onTap: isBusy ? null : onCapture,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              width: 58,
              height: 58,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Container(
                width: 50,
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.onPrimary.withValues(alpha: 0.3),
                  ),
                ),
                child: isBusy
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : Icon(
                        Icons.document_scanner_outlined,
                        size: 26,
                        color: colorScheme.onPrimary,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
