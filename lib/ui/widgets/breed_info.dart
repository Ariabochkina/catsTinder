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
          const SizedBox(height: 22),
          _FactGrid(facts: breed.facts),
        ],
        if (tags.isNotEmpty) ...[
          const _Hairline(),
          Text('Temperament', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final tag in tags) _Tag(tag)],
          ),
        ],
        if (breed.description case final description?) ...[
          const _Hairline(),
          const Text(
            'FROM THE CAT API',
            style: TextStyle(
              fontFamily: AppFonts.ui,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.1,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Text('About the breed', style: textTheme.titleMedium),
          const SizedBox(height: 10),
          Text(description, style: textTheme.bodyLarge),
        ],
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: Container(height: 1, color: AppColors.skeleton),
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

/// Soft filled pills like the book-app tags; press darkens them a bit.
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
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _pressed ? AppColors.tagPressed : AppColors.tag,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          widget.text,
          style: TextStyle(
            color: _pressed ? AppColors.surface : AppColors.likeDeep,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
