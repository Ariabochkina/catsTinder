import 'package:flutter/material.dart';

import '../../state/breed_catalog.dart';
import '../../theme.dart';
import '../widgets/error_panel.dart';
import 'breed_detail_page.dart';

class BreedsTab extends StatefulWidget {
  const BreedsTab({super.key, required this.catalog});

  final BreedCatalog catalog;

  @override
  State<BreedsTab> createState() => _BreedsTabState();
}

class _BreedsTabState extends State<BreedsTab> {
  @override
  void initState() {
    super.initState();
    widget.catalog.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.catalog,
      builder: (context, _) {
        final catalog = widget.catalog;
        switch (catalog.status) {
          case BreedCatalogStatus.initial:
          case BreedCatalogStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case BreedCatalogStatus.error:
            return ErrorPanel(
              message: catalog.errorMessage ?? 'Не удалось загрузить породы.',
              onRetry: catalog.reload,
            );
          case BreedCatalogStatus.ready:
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: catalog.breeds.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final breed = catalog.breeds[index];
                return Material(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BreedDetailPage(breed: breed),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  breed.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                if (breed.origin != null &&
                                    breed.origin!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    breed.origin!,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
        }
      },
    );
  }
}
