class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.origin,
    this.temperament,
    this.lifeSpan,
    this.altNames,
    this.countryCode,
  });

  final String id;
  final String name;
  final String? description;
  final String? origin;
  final String? temperament;
  final String? lifeSpan;
  final String? altNames;
  final String? countryCode;

  factory Breed.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      throw const FormatException('Breed requires non-empty id and name');
    }
    return Breed(
      id: id,
      name: name,
      description: _optionalString(json['description']),
      origin: _optionalString(json['origin']),
      temperament: _optionalString(json['temperament']),
      lifeSpan: _optionalString(json['life_span']),
      altNames: _optionalString(json['alt_names']),
      countryCode: _optionalString(json['country_code']),
    );
  }

  /// 3–4 characteristics for breed detail screens.
  List<({String label, String value})> get characteristics {
    final items = <({String label, String value})>[];
    void add(String label, String? value) {
      final v = value?.trim();
      if (v != null && v.isNotEmpty) {
        items.add((label: label, value: v));
      }
    }

    add('Происхождение', origin);
    add('Темперамент', temperament);
    add('Продолжительность жизни', lifeSpan);
    add('Другие названия', altNames);
    if (items.length < 4) {
      add('Код страны', countryCode);
    }
    return items.take(4).toList(growable: false);
  }
}

class CatPhoto {
  const CatPhoto({required this.id, required this.url, required this.breed});

  final String id;
  final String url;
  final Breed breed;

  factory CatPhoto.fromSearchJson(Map<String, dynamic> json) {
    final id = json['id'];
    final url = json['url'];
    if (id is! String || id.isEmpty || url is! String || url.isEmpty) {
      throw const FormatException('Cat image requires id and url');
    }
    final breedsRaw = json['breeds'];
    if (breedsRaw is! List || breedsRaw.isEmpty) {
      throw const FormatException('Cat image has no breed');
    }
    final first = breedsRaw.first;
    if (first is! Map) {
      throw const FormatException('Breed entry is not an object');
    }
    final breed = Breed.fromJson(Map<String, dynamic>.from(first));
    return CatPhoto(id: id, url: url, breed: breed);
  }
}

String? _optionalString(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
