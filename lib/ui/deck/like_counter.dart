import 'package:flutter/material.dart';

import '../../theme.dart';
import '../widgets/semantics_ids.dart';

/// Счётчик лайков в шапке; при каждом новом лайке коротко подпрыгивает.
class LikeCounter extends StatefulWidget {
  const LikeCounter({super.key, required this.likes});

  final int likes;

  @override
  State<LikeCounter> createState() => _LikeCounterState();
}

class _LikeCounterState extends State<LikeCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  @override
  void didUpdateWidget(LikeCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.likes > oldWidget.likes) _bump.forward(from: 0);
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: SemanticsIds.likeCounter,
      label: 'Likes: ${widget.likes}',
      liveRegion: true,
      excludeSemantics: true,
      child: ScaleTransition(
        scale: TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 1),
        ]).animate(CurvedAnimation(parent: _bump, curve: Curves.easeOut)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(99),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1414181F),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: AppColors.like,
                size: 20,
              ),
              const SizedBox(width: 7),
              Text(
                '${widget.likes}',
                key: const Key(SemanticsIds.likeCounter),
                style: const TextStyle(
                  fontFamily: AppFonts.display,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
