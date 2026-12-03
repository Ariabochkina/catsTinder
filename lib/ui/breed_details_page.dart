import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../theme.dart';
import 'widgets/breed_info.dart';
import 'widgets/cat_image.dart';

/// Детали породы. Для кота с главного экрана получает его же фото и Hero-тег,
/// поэтому ничего не загружает заново.
class BreedDetailsPage extends StatelessWidget {
  const BreedDetailsPage({
    super.key,
    required this.breed,
    this.imageUrl,
    this.heroTag,
  });

  BreedDetailsPage.ofCat(CatPhoto photo, {Key? key})
    : this(
        key: key,
        breed: photo.breed,
        imageUrl: photo.url,
        heroTag: catHeroTag(photo),
      );

  final Breed breed;
  final String? imageUrl;
  final Object? heroTag;

  static Object catHeroTag(CatPhoto photo) => 'cat-${photo.id}';
  static Object breedHeroTag(Breed breed) => 'breed-${breed.id}';

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            // stretch: true + колёсико мыши даёт редкий перерастяг фото и текста.
            stretch: false,
            expandedHeight: url == null
                ? null
                : math.min(size.width, size.height * 0.55),
            leading: const Padding(
              padding: EdgeInsets.all(8),
              child: _RoundBackButton(),
            ),
            flexibleSpace: url == null
                ? null
                : FlexibleSpaceBar(
                    collapseMode: CollapseMode.parallax,
                    background: _HeroImage(url: url, tag: heroTag),
                  ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: BreedInfo(breed: breed),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.url, required this.tag});

  final String url;
  final Object? tag;

  @override
  Widget build(BuildContext context) {
    final image = CatImage(url: url);
    return switch (tag) {
      final tag? => Hero(tag: tag, child: image),
      null => image,
    };
  }
}

class _RoundBackButton extends StatelessWidget {
  const _RoundBackButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      elevation: 2,
      child: const BackButton(color: AppColors.ink),
    );
  }
}
