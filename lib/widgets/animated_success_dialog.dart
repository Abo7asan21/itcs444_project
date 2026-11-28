import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Displays an animated spring-scale check dialog for booking, redemption, and review actions.
Future<void> showAnimatedSuccessDialog(
  BuildContext context, {
  required String title,
  required String message,
  List<Widget> details = const [],
  String buttonText = 'Awesome!',
  bool autoDismiss = false,
  VoidCallback? onConfirmed,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => _AnimatedSuccessDialogContent(
      title: title,
      message: message,
      details: details,
      buttonText: buttonText,
      autoDismiss: autoDismiss,
      onConfirmed: onConfirmed,
    ),
  );
}

class _AnimatedSuccessDialogContent extends StatefulWidget {
  final String title;
  final String message;
  final List<Widget> details;
  final String buttonText;
  final bool autoDismiss;
  final VoidCallback? onConfirmed;

  const _AnimatedSuccessDialogContent({
    required this.title,
    required this.message,
    required this.details,
    required this.buttonText,
    required this.autoDismiss,
    this.onConfirmed,
  });

  @override
  State<_AnimatedSuccessDialogContent> createState() => _AnimatedSuccessDialogContentState();
}

class _AnimatedSuccessDialogContentState extends State<_AnimatedSuccessDialogContent> {
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    if (widget.autoDismiss) {
      _autoDismissTimer = Timer(const Duration(milliseconds: 1400), () {
        if (mounted) {
          Navigator.of(context).pop();
          widget.onConfirmed?.call();
        }
      });
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }

  void _handleDismiss() {
    _autoDismissTimer?.cancel();
    Navigator.of(context).pop();
    widget.onConfirmed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 650),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: child,
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.successGreen,
                size: 52,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
          ),
          if (widget.details.isNotEmpty) ...[
            const Divider(height: 24),
            ...widget.details,
          ],
          const SizedBox(height: 18),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _handleDismiss,
            child: Text(widget.buttonText),
          ),
        ],
      ),
    );
  }
}
