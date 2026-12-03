import 'package:flutter/material.dart';

import '../../theme.dart';

/// Сетевое фото с аккуратными состояниями загрузки и ошибки.
///
/// [WebHtmlElementStrategy.fallback] нужен для Chrome: CDN TheCatAPI не отдаёт
/// CORS-заголовок, и без него браузер не даёт нарисовать картинку.
class CatImage extends StatefulWidget {
  const CatImage({super.key, required this.url, this.compact = false});

  final String url;

  /// Миниатюра в списке: без текста и кнопки в состоянии ошибки.
  final bool compact;

  @override
  State<CatImage> createState() => _CatImageState();
}

class _CatImageState extends State<CatImage> {
  int _attempt = 0;

  Future<void> _reload() async {
    await NetworkImage(widget.url).evict();
    if (!mounted) return;
    setState(() => _attempt += 1);
  }

  @override
  Widget build(BuildContext context) {
    return Image.network(
      widget.url,
      key: ValueKey(_attempt),
      fit: BoxFit.cover,
      cacheWidth: widget.compact ? 180 : null,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 220),
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : ColoredBox(
              color: AppColors.skeleton,
              child: widget.compact
                  ? const SizedBox.expand()
                  : const Center(
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
            ),
      errorBuilder: (context, error, stack) => ColoredBox(
        color: AppColors.skeleton,
        child: widget.compact
            ? const Center(
                child: Icon(Icons.pets_rounded, color: AppColors.muted),
              )
            : Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.hide_image_outlined,
                      size: 44,
                      color: AppColors.muted,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Фото не загрузилось',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Загрузить ещё раз'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
