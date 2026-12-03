import 'package:flutter/material.dart';

import '../../data/models.dart';
import '../../theme.dart';

class BreedDetailPage extends StatelessWidget {
  const BreedDetailPage({super.key, required this.breed});

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    final characteristics = breed.characteristics;

    return Scaffold(
      backgroundColor: AppColors.mist,
      appBar: AppBar(title: Text(breed.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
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
                  ?.copyWith(height: 1.4),
            ),
          ],
          const SizedBox(height: 20),
          for (final item in characteristics) ...[
            _CharacteristicRow(label: item.label, value: item.value),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _CharacteristicRow extends StatelessWidget {
  const _CharacteristicRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.breeds,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 15,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
