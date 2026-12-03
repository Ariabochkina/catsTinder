import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';

class CatDetailPage extends StatelessWidget {
  const CatDetailPage({super.key, required this.photo});

  final CatPhoto photo;

  @override
  Widget build(BuildContext context) {
    final breed = photo.breed;
    final characteristics = breed.characteristics;

    return Scaffold(
      backgroundColor: AppColors.mist,
      appBar: AppBar(title: Text(breed.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: photo.url,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ColoredBox(
                  color: Color(0xFFE4E8ED),
                  child: Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => const ColoredBox(
                  color: Color(0xFFE4E8ED),
                  child: Center(child: Text('Фото не загрузилось')),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            breed.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (breed.description != null && breed.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              breed.description!,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(height: 1.4, color: AppColors.ink),
            ),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final item in characteristics)
                _FactChip(label: item.label, value: item.value),
            ],
          ),
        ],
      ),
    );
  }
}

class _FactChip extends StatelessWidget {
  const _FactChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.breeds.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
