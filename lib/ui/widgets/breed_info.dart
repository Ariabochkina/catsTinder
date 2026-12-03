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
          _FactGrid(facts: breed.facts),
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

/// По две плитки в ряд: на 320px четыре в одну строку не помещаются.
class _FactGrid extends StatelessWidget {
  const _FactGrid({required this.facts});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < facts.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _FactTile(fact: facts[i])),
                const SizedBox(width: 8),
                Expanded(
                  child: i + 1 < facts.length
                      ? _FactTile(fact: facts[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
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
