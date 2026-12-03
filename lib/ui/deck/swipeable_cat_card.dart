import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme.dart';
import '../widgets/semantics_ids.dart';

typedef CatSwipeAction = void Function();

class SwipeableCatCard extends StatefulWidget {
  const SwipeableCatCard({
    super.key,
    required this.photo,
    required this.enabled,
    required this.onLike,
    required this.onPass,
    required this.onOpenDetails,
  });

  final CatPhoto photo;
  final bool enabled;
  final CatSwipeAction onLike;
  final CatSwipeAction onPass;
  final VoidCallback onOpenDetails;

  @override
  State<SwipeableCatCard> createState() => _SwipeableCatCardState();
}

class _SwipeableCatCardState extends State<SwipeableCatCard>
    with SingleTickerProviderStateMixin {
  Offset _offset = Offset.zero;
  late final AnimationController _resetController;
  Animation<Offset>? _resetAnimation;

  static const _threshold = 110.0;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void didUpdateWidget(covariant SwipeableCatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo.id != widget.photo.id) {
      _offset = Offset.zero;
    }
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    setState(() {
      _offset += details.delta;
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!widget.enabled) return;
    if (_offset.dx >= _threshold) {
      widget.onLike();
      setState(() => _offset = Offset.zero);
      return;
    }
    if (_offset.dx <= -_threshold) {
      widget.onPass();
      setState(() => _offset = Offset.zero);
      return;
    }
    _resetAnimation = Tween<Offset>(
      begin: _offset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _resetController, curve: Curves.easeOut));
    _resetController.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _offset = Offset.zero);
    });
    _resetAnimation!.addListener(() {
      if (mounted) setState(() => _offset = _resetAnimation!.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_offset.dx / _threshold).clamp(-1.0, 1.0);
    final angle = progress * 0.12;
    final likeOpacity = progress > 0 ? progress : 0.0;
    final passOpacity = progress < 0 ? -progress : 0.0;

    return GestureDetector(
      onTap: widget.enabled ? widget.onOpenDetails : null,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      child: Transform.translate(
        offset: _offset,
        child: Transform.rotate(
          angle: angle,
          child: Semantics(
            identifier: SemanticsIds.catCard,
            button: true,
            label: 'Карточка кота, ${widget.photo.breed.name}',
            child: KeyedSubtree(
              key: const Key(SemanticsIds.catCard),
              child: AspectRatio(
                aspectRatio: 3 / 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: widget.photo.url,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const ColoredBox(
                            color: Color(0xFFE4E8ED),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => ColoredBox(
                            color: const Color(0xFFE4E8ED),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Фото не загрузилось',
                                  style: TextStyle(color: AppColors.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                Color(0x99000000),
                              ],
                              stops: [0, 0.55, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 18,
                          child: Semantics(
                            identifier: SemanticsIds.catBreedName,
                            child: Text(
                              widget.photo.breed.name,
                              key: const Key(SemanticsIds.catBreedName),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 20,
                          left: 18,
                          child: Opacity(
                            opacity: passOpacity,
                            child: _Stamp(
                              label: 'ПРОПУСК',
                              color: AppColors.stampPass,
                              rotate: -0.2,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 20,
                          right: 18,
                          child: Opacity(
                            opacity: likeOpacity,
                            child: _Stamp(
                              label: 'ЛАЙК',
                              color: AppColors.stampLike,
                              rotate: 0.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.color,
    required this.rotate,
  });

  final String label;
  final Color color;
  final double rotate;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}
