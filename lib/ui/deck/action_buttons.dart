import 'package:flutter/material.dart';

import '../../theme.dart';
import '../widgets/semantics_ids.dart';

class ActionButtons extends StatelessWidget {
  const ActionButtons({
    super.key,
    required this.enabled,
    required this.dragProgress,
    required this.onPass,
    required this.onLike,
  });

  final bool enabled;

  /// Кнопка, к которой тянут карточку, подрастает - как в Tinder.
  final ValueNotifier<double> dragProgress;
  final VoidCallback onPass;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: dragProgress,
      builder: (context, progress, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RoundAction(
            id: SemanticsIds.dislikeButton,
            label: 'Пропустить',
            icon: Icons.close_rounded,
            color: AppColors.pass,
            highlight: progress < 0 ? -progress : 0,
            onPressed: enabled ? onPass : null,
          ),
          const SizedBox(width: 36),
          _RoundAction(
            id: SemanticsIds.likeButton,
            label: 'Лайк',
            icon: Icons.favorite_rounded,
            color: AppColors.like,
            highlight: progress > 0 ? progress : 0,
            onPressed: enabled ? onLike : null,
          ),
        ],
      ),
    );
  }
}

class _RoundAction extends StatefulWidget {
  const _RoundAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.highlight,
    required this.onPressed,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final double highlight;
  final VoidCallback? onPressed;

  @override
  State<_RoundAction> createState() => _RoundActionState();
}

class _RoundActionState extends State<_RoundAction> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final h = widget.highlight;
    final iconColor = enabled
        ? Color.lerp(widget.color, Colors.white, h)
        : AppColors.muted.withValues(alpha: 0.35);
    final fill = Color.lerp(AppColors.surface, widget.color, h);

    return Semantics(
      identifier: widget.id,
      button: true,
      enabled: enabled,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.label,
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1 + 0.12 * h,
          duration: const Duration(milliseconds: 110),
          child: Material(
            key: Key(widget.id),
            color: fill,
            shape: const CircleBorder(),
            elevation: enabled ? 4 : 0,
            shadowColor: const Color(0x3314181F),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onPressed,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              child: SizedBox(
                width: 66,
                height: 66,
                child: Icon(widget.icon, size: 34, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
