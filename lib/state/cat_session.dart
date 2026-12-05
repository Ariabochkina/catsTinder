import 'package:flutter/foundation.dart';

import '../data/cat_api.dart';
import '../data/models.dart';

enum DeckStatus { loading, ready, error }

/// Текущий кот и лайки за время сессии.
///
/// Замок от двойного действия - сам статус: действовать можно только в
/// [DeckStatus.ready], а загрузка следующего кота сразу переводит в
/// [DeckStatus.loading].
class CatSession extends ChangeNotifier {
  CatSession(this._api);

  final CatApi _api;

  CatPhoto? _current;
  final _likedCats = <String, CatPhoto>{};
  DeckStatus _status = DeckStatus.loading;
  String? _errorMessage;
  bool _disposed = false;

  /// Кот на экране; есть только в [DeckStatus.ready].
  CatPhoto? get current => _current;
  int get likes => _likedCats.length;
  List<CatPhoto> get likedCats => _likedCats.values.toList().reversed.toList();
  DeckStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get canAct => _status == DeckStatus.ready;

  Future<void> start() => _loadNext();

  Future<void> like() async {
    final photo = _current;
    if (!canAct || photo == null) return;
    _likedCats.putIfAbsent(photo.id, () => photo);
    await _loadNext();
  }

  void unlike(String photoId) {
    if (_likedCats.remove(photoId) != null) _notify();
  }

  Future<void> skip() async {
    if (!canAct) return;
    await _loadNext();
  }

  /// Повтор после ошибки: только новый запрос, счётчик не трогает.
  Future<void> retry() async {
    if (_status != DeckStatus.error) return;
    await _loadNext();
  }

  Future<void> _loadNext() async {
    _status = DeckStatus.loading;
    _current = null;
    _errorMessage = null;
    _notify();

    try {
      _current = await _api.fetchRandomCat();
      _status = DeckStatus.ready;
    } on CatApiException catch (e) {
      _status = DeckStatus.error;
      _errorMessage = e.userMessage;
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      _status = DeckStatus.error;
      _errorMessage = 'Something went wrong. Please try again.';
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
