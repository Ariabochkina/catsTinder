import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme.dart';
import '../breed_details_page.dart';
import '../widgets/cat_image.dart';
import '../widgets/semantics_ids.dart';

enum SwipeDirection { left, right }

/// Даёт кнопкам запустить ту же анимацию вылета, что и жест.
class SwipeController {
  _SwipeableCatCardState? _card;

  void fling(SwipeDirection direction) => _card?._fling(direction);
}

class SwipeableCatCard extends StatefulWidget {
  const SwipeableCatCard({
    super.key,
    required this.photo,
    required this.controller,
    required this.dragProgress,
    required this.onSwiped,
    required this.onOpenDetails,
  });

  final CatPhoto photo;
  final SwipeController controller;

  /// -1 (пропуск) ... 1 (лайк): насколько карточка утянута к решению.
  final ValueNotifier<double> dragProgress;

  /// Вызывается один раз, когда карточка улетела за край.
  final ValueChanged<SwipeDirection> onSwiped;
  final VoidCallback onOpenDetails;

  @override
  State<SwipeableCatCard> createState() => _SwipeableCatCardState();
}

class _SwipeableCatCardState extends State<SwipeableCatCard>
    with SingleTickerProviderStateMixin {
  static const _decisionDistance = 110.0;
  static const _flingVelocity = 900.0;

  late final AnimationController _motion = AnimationController(vsync: this)
    ..addListener(_onTick);

  Offset _offset = Offset.zero;
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  Curve _curve = Curves.easeOut;
  double _width = 360;
  bool _leaving = false;

  double get _progress =>
      (_offset.dx / _decisionDistance).clamp(-1.0, 1.0).toDouble();

  @override
  void initState() {
    super.initState();
    widget.controller._card = this;
  }

  @override
  void didUpdateWidget(SwipeableCatCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller._card == this) oldWidget.controller._card = null;
      widget.controller._card = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller._card == this) widget.controller._card = null;
    _motion.dispose();
    super.dispose();
  }

  void _onTick() {
    setState(() {
      _offset = _from + (_to - _from) * _curve.transform(_motion.value);
    });
    widget.dragProgress.value = _progress;
  }

  void _onPanStart(DragStartDetails details) {
    if (_leaving) return;
    _motion.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_leaving) return;
    setState(() => _offset += details.delta);
    widget.dragProgress.value = _progress;
  }

  void _onPanEnd(DragEndDetails details) {
    if (_leaving) return;
    final dx = _offset.dx;
    final vx = details.velocity.pixelsPerSecond.dx;
    if (dx >= _decisionDistance || (vx > _flingVelocity && dx > 24)) {
      _fling(SwipeDirection.right);
    } else if (dx <= -_decisionDistance || (vx < -_flingVelocity && dx < -24)) {
      _fling(SwipeDirection.left);
    } else {
      _animateTo(Offset.zero, 320, Curves.easeOutBack);
    }
  }

  void _openDetails() {
    if (!_leaving) widget.onOpenDetails();
  }

  Future<void> _fling(SwipeDirection direction) async {
    if (_leaving) return;
    _leaving = true;
    final sign = direction == SwipeDirection.right ? 1.0 : -1.0;
    await _animateTo(
      Offset(sign * _width * 1.5, _offset.dy + 40),
      240,
      Curves.easeIn,
    );
    if (!mounted) return;
    widget.dragProgress.value = 0;
    widget.onSwiped(direction);
  }

  Future<void> _animateTo(Offset target, int millis, Curve curve) {
    _from = _offset;
    _to = target;
    _curve = curve;
    _motion.duration = Duration(milliseconds: millis);
    return _motion.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final photo = widget.photo;

    return LayoutBuilder(
      builder: (context, constraints) {
        _width = constraints.maxWidth;
        return Semantics(
          key: const Key(SemanticsIds.catCard),
          identifier: SemanticsIds.catCard,
          button: true,
          label: '${photo.breed.name} cat. Open details',
          onTap: _openDetails,
          child: GestureDetector(
            excludeFromSemantics: true,
            onTap: _openDetails,
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: Transform.translate(
              offset: _offset,
              child: Transform.rotate(
                angle: _offset.dx / _width * 0.35,
                alignment: Alignment.bottomCenter,
                child: _CardFace(photo: photo, progress: progress),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.photo, required this.progress});

  final CatPhoto photo;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final breed = photo.breed;
    final tags = breed.temperamentTags.take(3);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: appShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: BreedDetailsPage.catHeroTag(photo),
              child: CatImage(url: photo.url),
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC0B0E13)],
                    stops: [0.5, 1],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 16,
              bottom: 20,
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Semantics(
                            identifier: SemanticsIds.catBreedName,
                            child: Text(
                              breed.name,
                              key: const Key(SemanticsIds.catBreedName),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppFonts.display,
                                color: Colors.white,
                                fontSize: 30,
                                fontWeight: FontWeight.w700,
                                height: 1.08,
                                letterSpacing: -0.4,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.info_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ],
                    ),
                    if (breed.origin case final origin?) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              origin,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [for (final tag in tags) _GlassTag(tag)],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Positioned(
              top: 24,
              left: 20,
              child: _Stamp(
                label: 'LIKE',
                color: AppColors.likeDeep,
                angle: -0.22,
                opacity: progress > 0 ? progress : 0,
              ),
            ),
            Positioned(
              top: 24,
              right: 20,
              child: _Stamp(
                label: 'NOPE',
                color: AppColors.ink,
                angle: 0.22,
                opacity: progress < 0 ? -progress : 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassTag extends StatelessWidget {
  const _GlassTag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.label,
    required this.color,
    required this.angle,
    required this.opacity,
  });

  final String label;
  final Color color;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.rotate(
          angle: angle,
          child: SizedBox(
            width: 96,
            height: 83,
            child: CustomPaint(
              painter: _PawPrint(color),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(13, 30, 13, 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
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

class _PawPrint extends CustomPainter {
  const _PawPrint(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final (x, y, angle) in [
      (11.0, 29.0, -0.5),
      (33.0, 14.0, -0.18),
      (63.0, 14.0, 0.18),
      (85.0, 29.0, 0.5),
    ]) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 20, height: 25),
        paint,
      );
      canvas.restore();
    }

    final pad = Path()
      ..moveTo(48, 30)
      ..cubicTo(62, 30, 65, 40, 78, 50)
      ..cubicTo(94, 65, 84, 83, 68, 81)
      ..cubicTo(59, 80, 55, 77, 48, 77)
      ..cubicTo(41, 77, 37, 80, 28, 81)
      ..cubicTo(12, 83, 2, 65, 18, 50)
      ..cubicTo(31, 40, 34, 30, 48, 30)
      ..close();
    canvas.drawPath(pad, paint);
  }

  @override
  bool shouldRepaint(_PawPrint oldDelegate) => oldDelegate.color != color;
}
