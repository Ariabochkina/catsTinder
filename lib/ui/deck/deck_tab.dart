import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models.dart';
import '../../state/cat_session.dart';
import '../../theme.dart';
import '../breed_details_page.dart';
import '../widgets/status_views.dart';
import 'action_buttons.dart';
import 'swipeable_cat_card.dart';

class DeckTab extends StatefulWidget {
  const DeckTab({super.key, required this.session});

  final CatSession session;

  @override
  State<DeckTab> createState() => _DeckTabState();
}

class _DeckTabState extends State<DeckTab> {
  final _swipe = SwipeController();
  final _dragProgress = ValueNotifier<double>(0);
  bool _showHint = true;

  @override
  void dispose() {
    _dragProgress.dispose();
    super.dispose();
  }

  void _onSwiped(SwipeDirection direction) {
    HapticFeedback.selectionClick();
    if (_showHint) setState(() => _showHint = false);
    switch (direction) {
      case SwipeDirection.right:
        widget.session.like();
      case SwipeDirection.left:
        widget.session.skip();
    }
  }

  void _openDetails(CatPhoto photo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BreedDetailsPage.ofCat(photo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final session = widget.session;
        final photo = session.current;

        final Widget card = switch (session.status) {
          DeckStatus.ready when photo != null => SwipeableCatCard(
            photo: photo,
            controller: _swipe,
            dragProgress: _dragProgress,
            onSwiped: _onSwiped,
            onOpenDetails: () => _openDetails(photo),
          ),
          DeckStatus.error => _CardFrame(
            child: ErrorView(
              title: 'Cat got away',
              message: session.errorMessage ?? 'Could not load a cat.',
              onRetry: session.retry,
            ),
          ),
          _ => const _CardFrame(child: LoadingView(text: 'Looking for a cat…')),
        };

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: _BackCard(dragProgress: _dragProgress),
                        ),
                        Positioned.fill(
                          child: _Appear(
                            key: ValueKey((session.status, photo?.id)),
                            child: card,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ActionButtons(
                  enabled: session.canAct,
                  dragProgress: _dragProgress,
                  onPass: () => _swipe.fling(SwipeDirection.left),
                  onLike: () => _swipe.fling(SwipeDirection.right),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  child: _showHint
                      ? const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Swipe right to like, left to pass',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        boxShadow: appShadow,
      ),
      child: child,
    );
  }
}

/// Карточка "следующего" кота под текущей - даёт ощущение колоды.
class _BackCard extends StatelessWidget {
  const _BackCard({required this.dragProgress});

  final ValueNotifier<double> dragProgress;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: dragProgress,
      builder: (context, progress, child) {
        final t = progress.abs();
        return Transform.translate(
          offset: Offset(0, 12 * (1 - t)),
          child: Transform.scale(
            scale: 0.94 + 0.06 * t,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
    );
  }
}

/// Мягкое появление новой карточки или нового состояния.
class _Appear extends StatelessWidget {
  const _Appear({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
      ),
      child: child,
    );
  }
}
