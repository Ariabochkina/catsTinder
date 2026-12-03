import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../state/breed_catalog.dart';
import '../../theme.dart';
import '../breed_details_page.dart';
import '../widgets/cat_image.dart';
import '../widgets/status_views.dart';

class BreedsTab extends StatelessWidget {
  const BreedsTab({super.key, required this.catalog});

  final BreedCatalog catalog;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalog,
      builder: (context, _) {
        final breeds = catalog.breeds;
        if (breeds.isEmpty) {
          return switch (catalog.status) {
            CatalogStatus.error => ErrorView(
              title: 'Породы не загрузились',
              message: catalog.errorMessage ?? 'Не удалось загрузить породы.',
              onRetry: catalog.load,
            ),
            _ => const LoadingView(text: 'Загружаем породы…'),
          };
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: breeds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) => _BreedTile(breed: breeds[index]),
            ),
          ),
        );
      },
    );
  }
}

class _BreedTile extends StatelessWidget {
  const _BreedTile({required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      breed.origin,
      if (breed.lifeSpan case final years?) '$years лет',
    ].nonNulls.join(' · ');

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.tile),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.tile),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => BreedDetailsPage(
              breed: breed,
              imageUrl: breed.imageUrl,
              heroTag: BreedDetailsPage.breedHeroTag(breed),
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              _Thumbnail(breed: breed),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      breed.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final url = breed.imageUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: 56,
        child: url == null
            ? ColoredBox(
                color: AppColors.likeSoft,
                child: Center(
                  child: Text(
                    breed.name.characters.first.toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.likeDeep,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
            : Hero(
                tag: BreedDetailsPage.breedHeroTag(breed),
                child: CatImage(url: url, compact: true),
              ),
      ),
    );
  }
}
