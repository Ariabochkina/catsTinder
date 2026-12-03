import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'models.dart';

/// Ошибка, которую можно показать пользователю как есть.
sealed class CatApiException implements Exception {
  const CatApiException(this.userMessage);
  final String userMessage;

  @override
  String toString() => '$runtimeType: $userMessage';
}

final class MissingApiKeyException extends CatApiException {
  const MissingApiKeyException()
    : super(
        'Приложение собрано без ключа TheCatAPI, поэтому данные с сервера не загрузить.',
      );
}

final class NetworkException extends CatApiException {
  const NetworkException()
    : super('Нет связи с сервером. Проверьте интернет и попробуйте снова.');
}

final class RequestTimeoutException extends CatApiException {
  const RequestTimeoutException()
    : super('Сервер слишком долго не отвечает. Попробуйте ещё раз.');
}

final class HttpStatusException extends CatApiException {
  HttpStatusException(int status) : super(_message(status));

  static String _message(int status) => switch (status) {
    401 || 403 => 'TheCatAPI не принял ключ. Проверьте CAT_API_KEY в сборке.',
    429 => 'Слишком много запросов. Подождите немного и повторите.',
    >= 500 => 'У сервера котов проблемы ($status). Попробуйте чуть позже.',
    _ => 'Сервер ответил ошибкой $status. Попробуйте ещё раз.',
  };
}

final class EmptyResponseException extends CatApiException {
  const EmptyResponseException()
    : super('Сервер прислал пустой ответ. Попробуйте ещё раз.');
}

final class NoBreedException extends CatApiException {
  const NoBreedException()
    : super('Не нашлось кота с указанной породой. Попробуйте ещё раз.');
}

final class BadDataException extends CatApiException {
  const BadDataException()
    : super('Сервер прислал непонятные данные. Попробуйте ещё раз.');
}

/// Единственное место, где приложение ходит в сеть и разбирает JSON.
class CatApi {
  CatApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const _attemptsForBreed = 3;

  Future<CatPhoto> fetchRandomCat() async {
    for (var attempt = 1; ; attempt++) {
      final items = await _getList('/images/search', {
        'limit': '1',
        'has_breeds': '1',
        'include_breeds': '1',
      });
      final json = _asObject(items.first);
      if (json['breeds'] case [final Map<String, dynamic> breedJson, ...]) {
        return _parse(() => CatPhoto.fromJson(json, Breed.fromJson(breedJson)));
      }
      if (attempt == _attemptsForBreed) throw const NoBreedException();
    }
  }

  Future<List<Breed>> fetchBreeds() async {
    final items = await _getList('/breeds');
    final breeds = <Breed>[];
    for (final item in items) {
      if (item is! Map<String, dynamic>) continue;
      try {
        breeds.add(Breed.fromJson(item));
      } on FormatException {
        // Одна битая запись не должна прятать остальной каталог.
        continue;
      }
    }
    if (breeds.isEmpty) throw const BadDataException();
    return breeds;
  }

  void dispose() => _client.close();

  Future<List<Object?>> _getList(
    String path, [
    Map<String, String>? query,
  ]) async {
    if (!AppConfig.hasApiKey) throw const MissingApiKeyException();

    final base = AppConfig.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base$path').replace(queryParameters: query);

    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'x-api-key': AppConfig.apiKey})
          .timeout(timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on Exception {
      // ClientException, SocketException, HandshakeException - для человека
      // это одна ситуация: до сервера не достучаться.
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusException(response.statusCode);
    }
    final body = response.body.trim();
    if (body.isEmpty) throw const EmptyResponseException();

    final decoded = _parse(() => jsonDecode(body));
    return switch (decoded) {
      [] => throw const EmptyResponseException(),
      final List<Object?> list => list,
      _ => throw const BadDataException(),
    };
  }

  Map<String, dynamic> _asObject(Object? item) => switch (item) {
    final Map<String, dynamic> map => map,
    _ => throw const BadDataException(),
  };

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on FormatException {
      throw const BadDataException();
    }
  }
}
