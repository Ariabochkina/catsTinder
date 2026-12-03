import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'models.dart';

sealed class CatApiException implements Exception {
  const CatApiException(this.userMessage);
  final String userMessage;

  @override
  String toString() => userMessage;
}

final class MissingApiKeyException extends CatApiException {
  const MissingApiKeyException()
    : super('Нет ключа API. Задайте CAT_API_KEY через --dart-define.');
}

final class NetworkException extends CatApiException {
  const NetworkException()
    : super('Нет сети. Проверьте подключение и попробуйте снова.');
}

final class RequestTimeoutException extends CatApiException {
  const RequestTimeoutException()
    : super('Сервер слишком долго отвечает. Попробуйте ещё раз.');
}

final class HttpStatusException extends CatApiException {
  HttpStatusException(int status)
    : super(
        status == 401 || status == 403
            ? 'Ключ API отклонён. Проверьте CAT_API_KEY.'
            : 'Сервер вернул ошибку ($status). Попробуйте позже.',
      );
}

final class EmptyResponseException extends CatApiException {
  const EmptyResponseException()
    : super('Пустой ответ от сервера. Попробуйте ещё раз.');
}

final class NoBreedException extends CatApiException {
  const NoBreedException() : super('Пришёл кот без породы. Запросим другого.');
}

final class BadDataException extends CatApiException {
  const BadDataException()
    : super('Не удалось разобрать данные. Попробуйте ещё раз.');
}

class CatApi {
  CatApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = AppConfig.baseUrl.replaceAll(RegExp(r'/$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$normalizedPath').replace(queryParameters: query);
  }

  Map<String, String> get _headers {
    final headers = <String, String>{'Accept': 'application/json'};
    if (AppConfig.hasApiKey) {
      headers['x-api-key'] = AppConfig.apiKey;
    }
    return headers;
  }

  void _ensureKey() {
    if (!AppConfig.hasApiKey) {
      throw const MissingApiKeyException();
    }
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri, headers: _headers).timeout(timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on http.ClientException {
      throw const NetworkException();
    } catch (e) {
      if (e is CatApiException) rethrow;
      // Web and some platforms surface network failures as other types.
      throw const NetworkException();
    }
  }

  Future<CatPhoto> fetchRandomCat() async {
    _ensureKey();
    final uri = _uri('/images/search', {
      'limit': '1',
      'has_breeds': '1',
      'include_breeds': '1',
    });
    final response = await _get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusException(response.statusCode);
    }
    final body = response.body.trim();
    if (body.isEmpty) {
      throw const EmptyResponseException();
    }
    late final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const BadDataException();
    }
    if (decoded is! List || decoded.isEmpty) {
      throw const EmptyResponseException();
    }
    final first = decoded.first;
    if (first is! Map) {
      throw const BadDataException();
    }
    try {
      return CatPhoto.fromSearchJson(Map<String, dynamic>.from(first));
    } on FormatException catch (e) {
      if (e.message.contains('no breed')) {
        throw const NoBreedException();
      }
      throw const BadDataException();
    }
  }

  Future<List<Breed>> fetchBreeds() async {
    _ensureKey();
    final uri = _uri('/breeds');
    final response = await _get(uri);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusException(response.statusCode);
    }
    final body = response.body.trim();
    if (body.isEmpty) {
      throw const EmptyResponseException();
    }
    late final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw const BadDataException();
    }
    if (decoded is! List) {
      throw const BadDataException();
    }
    if (decoded.isEmpty) {
      throw const EmptyResponseException();
    }
    final breeds = <Breed>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      try {
        breeds.add(Breed.fromJson(Map<String, dynamic>.from(item)));
      } on FormatException {
        continue;
      }
    }
    if (breeds.isEmpty) {
      throw const BadDataException();
    }
    return breeds;
  }

  void dispose() {
    _client.close();
  }
}
