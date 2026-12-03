import 'package:flutter/foundation.dart';

import '../data/cat_api.dart';
import '../data/models.dart';

enum CatSessionStatus { initial, loading, ready, error }

class CatSession extends ChangeNotifier {
  CatSession({CatApi? api}) : _api = api ?? CatApi();

  final CatApi _api;

  CatPhoto? current;
  int likeCount = 0;
  CatSessionStatus status = CatSessionStatus.initial;
  String? errorMessage;
  bool _busy = false;

  bool get isBusy => _busy;

  Future<void> start() => _runLoad();

  Future<void> like() async {
    if (_busy) return;
    _busy = true;
    likeCount += 1;
    status = CatSessionStatus.loading;
    errorMessage = null;
    notifyListeners();
    await _fetchAndSettle();
  }

  Future<void> skip() async {
    if (_busy) return;
    _busy = true;
    status = CatSessionStatus.loading;
    errorMessage = null;
    notifyListeners();
    await _fetchAndSettle();
  }

  /// Retry after an error — never increments the like counter.
  Future<void> retry() async {
    if (_busy) return;
    _busy = true;
    status = CatSessionStatus.loading;
    errorMessage = null;
    notifyListeners();
    await _fetchAndSettle();
  }

  Future<void> _runLoad() async {
    if (_busy) return;
    _busy = true;
    status = CatSessionStatus.loading;
    errorMessage = null;
    notifyListeners();
    await _fetchAndSettle();
  }

  Future<void> _fetchAndSettle() async {
    try {
      final photo = await _api.fetchRandomCat();
      current = photo;
      status = CatSessionStatus.ready;
      errorMessage = null;
    } on CatApiException catch (e) {
      status = CatSessionStatus.error;
      errorMessage = e.userMessage;
    } catch (_) {
      status = CatSessionStatus.error;
      errorMessage = 'Что-то пошло не так. Попробуйте ещё раз.';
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
