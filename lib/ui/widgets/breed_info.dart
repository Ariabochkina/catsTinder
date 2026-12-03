import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme.dart';

/// Breed description and facts - shared by cat details and breed details.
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
            'Also: $altNames',
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
        if (breed.facts.isNotEmpty) ...[
          const SizedBox(height: 18),
          _FactGrid(facts: breed.facts),
        ],
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 28),
          _TemperamentBlock(tags: tags),
        ],
        if (breed.description case final description?) ...[
          const SizedBox(height: 20),
          _AboutNote(text: description),
        ],
      ],
    );
  }
}

/// Soft rose panel so temperament reads as its own block, not loose chips.
class _TemperamentBlock extends StatelessWidget {
  const _TemperamentBlock({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.likeSoft,
        borderRadius: BorderRadius.circular(AppRadii.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Temperament', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in tags) _Tag(tag)],
          ),
        ],
      ),
    );
  }
}

/// Looks like a short dossier note, separate from the fact tiles above.
class _AboutNote extends StatelessWidget {
  const _AboutNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.note,
        borderRadius: BorderRadius.circular(AppRadii.tile),
        border: Border.all(color: AppColors.noteLine),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                color: AppColors.like,
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About the breed',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(text, style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two tiles per row - four in one row do not fit at 320 px.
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
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 4),
          Text(
            fact.value,
            style: const TextStyle(
              fontFamily: AppFonts.ui,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tap fills the chip - mobile-friendly feedback instead of hover.
class _Tag extends StatefulWidget {
  const _Tag(this.text);

  final String text;

  @override
  State<_Tag> createState() => _TagState();
}

class _TagState extends State<_Tag> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final filled = _pressed;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: filled ? AppColors.like : AppColors.surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: filled
                ? AppColors.like
                : AppColors.like.withValues(alpha: 0.45),
          ),
          boxShadow: filled
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x1AE4576B),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Text(
          widget.text,
          style: TextStyle(
            color: filled ? AppColors.surface : AppColors.likeDeep,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
