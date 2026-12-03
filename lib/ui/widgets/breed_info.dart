import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme.dart';

/// Описание и характеристики породы - общие для деталей кота и экрана породы.
class BreedInfo extends StatelessWidget {
  const BreedInfo({super.key, required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tags = breed.temperamentTags;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(breed.name, style: textTheme.headlineMedium),
        if (breed.altNames case final altNames?) ...[
          const SizedBox(height: 6),
          Text(
            'Также: $altNames',
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
        if (breed.facts.isNotEmpty) ...[
          const SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, fact) in breed.facts.indexed) ...[
                  if (index > 0) const SizedBox(width: 8),
                  Expanded(child: _FactTile(fact: fact)),
                ],
              ],
            ),
          ),
        ],
        if (tags.isNotEmpty) ...[
          const _SectionTitle('Характер'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in tags) _Tag(tag)],
          ),
        ],
        if (breed.description case final description?) ...[
          const _SectionTitle('О породе'),
          Text(description, style: textTheme.bodyLarge),
        ],
        if (breed.ratings.isNotEmpty) ...[
          const _SectionTitle('Черты'),
          for (final rating in breed.ratings) _RatingRow(rating: rating),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.fact});

  final Fact fact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            fact.label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fact.value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.likeSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.likeDeep,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating});

  final Rating rating;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${rating.label}: ${rating.value} из 5',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                rating.label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            for (var i = 1; i <= 5; i++)
              Container(
                width: 22,
                height: 8,
                margin: const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: i <= rating.value
                      ? AppColors.like
                      : AppColors.skeleton,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
