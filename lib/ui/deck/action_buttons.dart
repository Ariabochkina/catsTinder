import 'package:flutter/material.dart';

import '../../theme.dart';
import '../widgets/semantics_ids.dart';

class ActionButtons extends StatelessWidget {
  const ActionButtons({
    super.key,
    required this.enabled,
    required this.onPass,
    required this.onLike,
  });

  final bool enabled;
  final VoidCallback onPass;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _RoundAction(
          semanticsId: SemanticsIds.dislikeButton,
          tooltip: 'Пропуск',
          color: AppColors.pass,
          icon: Icons.close_rounded,
          onPressed: enabled ? onPass : null,
        ),
        const SizedBox(width: 40),
        _RoundAction(
          semanticsId: SemanticsIds.likeButton,
          tooltip: 'Лайк',
          color: AppColors.like,
          icon: Icons.favorite_rounded,
          onPressed: enabled ? onLike : null,
        ),
      ],
    );
  }
}

class _RoundAction extends StatefulWidget {
  const _RoundAction({
    required this.semanticsId,
    required this.tooltip,
    required this.color,
    required this.icon,
    required this.onPressed,
  });

  final String semanticsId;
  final String tooltip;
  final Color color;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  State<_RoundAction> createState() => _RoundActionState();
}

class _RoundActionState extends State<_RoundAction> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      identifier: widget.semanticsId,
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _scale = 0.92) : null,
          onTapUp: enabled
              ? (_) {
                  setState(() => _scale = 1);
                  widget.onPressed?.call();
                }
              : null,
          onTapCancel: enabled ? () => setState(() => _scale = 1) : null,
          child: AnimatedScale(
            scale: _scale,
            duration: const Duration(milliseconds: 90),
            child: Container(
              key: Key(widget.semanticsId),
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(
                  color: enabled
                      ? widget.color.withValues(alpha: 0.35)
                      : AppColors.muted.withValues(alpha: 0.2),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                size: 32,
                color: enabled
                    ? widget.color
                    : AppColors.muted.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
