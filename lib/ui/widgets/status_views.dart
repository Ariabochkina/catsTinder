import 'package:flutter/material.dart';

import '../../theme.dart';
import 'semantics_ids.dart';

class LoadingView extends StatefulWidget {
  const LoadingView({super.key, required this.text});

  final String text;

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: widget.text,
      excludeSemantics: true,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (MediaQuery.disableAnimationsOf(context))
              const _LoadingPaw()
            else
              FadeTransition(
                opacity: Tween(begin: 0.35, end: 1.0).animate(_pulse),
                child: ScaleTransition(
                  scale: Tween(begin: 0.9, end: 1.05).animate(_pulse),
                  child: const _LoadingPaw(),
                ),
              ),
            const SizedBox(height: 14),
            Text(
              widget.text,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPaw extends StatelessWidget {
  const _LoadingPaw();

  @override
  Widget build(BuildContext context) => const CircleAvatar(
    radius: 34,
    backgroundColor: AppColors.likeSoft,
    child: Icon(Icons.pets_rounded, size: 34, color: AppColors.likeDeep),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.likeSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: AppColors.like,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
            const SizedBox(height: 22),
            Semantics(
              identifier: SemanticsIds.retryButton,
              button: true,
              label: 'Retry',
              onTap: onRetry,
              excludeSemantics: true,
              child: FilledButton.icon(
                key: const Key(SemanticsIds.retryButton),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
