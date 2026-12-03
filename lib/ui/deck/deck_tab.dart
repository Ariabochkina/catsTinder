import 'package:flutter/material.dart';

import '../../state/cat_session.dart';
import '../../theme.dart';
import '../cat_detail_page.dart';
import '../widgets/error_panel.dart';
import 'action_buttons.dart';
import 'swipeable_cat_card.dart';

class DeckTab extends StatelessWidget {
  const DeckTab({super.key, required this.session});

  final CatSession session;

  void _openDetails(BuildContext context) {
    final photo = session.current;
    if (photo == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => CatDetailPage(photo: photo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final enabled =
            session.status == CatSessionStatus.ready && !session.isBusy;
        final photo = session.current;

        Widget body;
        if (session.status == CatSessionStatus.loading && photo == null) {
          body = const Center(child: CircularProgressIndicator());
        } else if (session.status == CatSessionStatus.error && photo == null) {
          body = ErrorPanel(
            message: session.errorMessage ?? 'Не удалось загрузить кота.',
            onRetry: session.retry,
          );
        } else if (photo != null) {
          body = Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: session.status == CatSessionStatus.loading
                            ? 0.55
                            : 1,
                        duration: const Duration(milliseconds: 180),
                        child: SwipeableCatCard(
                          photo: photo,
                          enabled: enabled,
                          onLike: session.like,
                          onPass: session.skip,
                          onOpenDetails: () => _openDetails(context),
                        ),
                      ),
                      if (session.status == CatSessionStatus.error)
                        Positioned.fill(
                          child: Material(
                            color: AppColors.mist.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                            child: ErrorPanel(
                              message:
                                  session.errorMessage ??
                                  'Не удалось загрузить следующего кота.',
                              onRetry: session.retry,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ActionButtons(
                  enabled: enabled,
                  onPass: session.skip,
                  onLike: session.like,
                ),
              ),
            ],
          );
        } else {
          body = const Center(child: CircularProgressIndicator());
        }

        return body;
      },
    );
  }
}
