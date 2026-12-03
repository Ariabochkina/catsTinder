import 'package:flutter/foundation.dart';

import '../data/cat_api.dart';
import '../data/models.dart';

enum BreedCatalogStatus { initial, loading, ready, error }

class BreedCatalog extends ChangeNotifier {
  BreedCatalog({CatApi? api}) : _api = api ?? CatApi();

  final CatApi _api;

  List<Breed> breeds = const [];
  BreedCatalogStatus status = BreedCatalogStatus.initial;
  String? errorMessage;
  bool _busy = false;

  Future<void> ensureLoaded() async {
    if (status == BreedCatalogStatus.ready || _busy) return;
    await reload();
  }

  Future<void> reload() async {
    if (_busy) return;
    _busy = true;
    status = BreedCatalogStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      breeds = await _api.fetchBreeds();
      status = BreedCatalogStatus.ready;
      errorMessage = null;
    } on CatApiException catch (e) {
      status = BreedCatalogStatus.error;
      errorMessage = e.userMessage;
    } catch (_) {
      status = BreedCatalogStatus.error;
      errorMessage = 'Не удалось загрузить породы. Попробуйте ещё раз.';
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
