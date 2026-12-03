import 'package:flutter/foundation.dart';

import '../data/cat_api.dart';
import '../data/models.dart';

enum CatalogStatus { idle, loading, ready, error }

/// Список пород. Загружается один раз; ошибки колоды его не трогают.
class BreedCatalog extends ChangeNotifier {
  BreedCatalog(this._api);

  final CatApi _api;

  List<Breed> _breeds = const [];
  CatalogStatus _status = CatalogStatus.idle;
  String? _errorMessage;
  bool _disposed = false;

  List<Breed> get breeds => _breeds;
  CatalogStatus get status => _status;
  String? get errorMessage => _errorMessage;

  /// Первая загрузка при открытии вкладки.
  void ensureLoaded() {
    if (_status == CatalogStatus.idle) load();
  }

  /// Загрузка или повтор после ошибки; готовый список не перезапрашивается.
  Future<void> load() async {
    if (_status == CatalogStatus.loading || _status == CatalogStatus.ready) {
      return;
    }
    _status = CatalogStatus.loading;
    _errorMessage = null;
    _notify();

    try {
      _breeds = await _api.fetchBreeds();
      _status = CatalogStatus.ready;
    } on CatApiException catch (e) {
      _status = CatalogStatus.error;
      _errorMessage = e.userMessage;
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      _status = CatalogStatus.error;
      _errorMessage = 'Не удалось загрузить породы. Попробуйте ещё раз.';
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
