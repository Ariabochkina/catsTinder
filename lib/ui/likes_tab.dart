import 'package:flutter/material.dart';

import '../data/models.dart';
import '../state/cat_session.dart';
import '../theme.dart';
import 'breed_details_page.dart';
import 'widgets/cat_image.dart';

class LikesTab extends StatelessWidget {
  const LikesTab({super.key, required this.session, required this.onBrowse});

  final CatSession session;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) {
        final cats = session.likedCats;
        if (cats.isEmpty) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.pets_rounded,
                    color: AppColors.likeDeep,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No likes yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Liked cats stay here until you close the app.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: onBrowse,
                    child: const Text('Browse cats'),
                  ),
                ],
              ),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: cats.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final photo = cats[index];
                return _LikedCatTile(
                  key: ValueKey(photo.id),
                  photo: photo,
                  onUnlike: () => session.unlike(photo.id),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _LikedCatTile extends StatelessWidget {
  const _LikedCatTile({super.key, required this.photo, required this.onUnlike});

  final CatPhoto photo;
  final VoidCallback onUnlike;

  @override
  Widget build(BuildContext context) {
    final name = photo.breed.name;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.tile),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 52,
            height: 52,
            child: CatImage(url: photo.url, compact: true),
          ),
        ),
        title: Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        trailing: IconButton(
          tooltip: 'Unlike $name',
          onPressed: onUnlike,
          icon: const Icon(Icons.favorite_rounded, color: AppColors.likeDeep),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                BreedDetailsPage(breed: photo.breed, imageUrl: photo.url),
          ),
        ),
      ),
    );
  }
}
