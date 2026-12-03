typedef Fact = ({String label, String value});
typedef Rating = ({String label, int value});

class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.origin,
    this.temperament,
    this.lifeSpan,
    this.weightKg,
    this.altNames,
    this.imageUrl,
    this.ratings = const [],
  });

  final String id;
  final String name;
  final String? description;
  final String? origin;
  final String? temperament;
  final String? lifeSpan;
  final String? weightKg;
  final String? altNames;
  final String? imageUrl;
  final List<Rating> ratings;

  static const _ratingLabels = {
    'affection_level': 'Ласковость',
    'energy_level': 'Энергия',
    'intelligence': 'Ум',
    'child_friendly': 'Ладит с детьми',
    'social_needs': 'Общительность',
    'vocalisation': 'Разговорчивость',
  };

  factory Breed.fromJson(Map<String, dynamic> json) {
    if (json case {'id': final String id, 'name': final String name}
        when id.trim().isNotEmpty && name.trim().isNotEmpty) {
      return Breed(
        id: id,
        name: name.trim(),
        description: _text(json['description']),
        origin: _text(json['origin']),
        temperament: _text(json['temperament']),
        lifeSpan: _range(json['life_span']),
        weightKg: switch (json['weight']) {
          {'metric': final Object? metric} => _range(metric),
          _ => null,
        },
        altNames: _text(json['alt_names']),
        imageUrl: switch (json['image']) {
          {'url': final Object? url} => _text(url),
          _ => null,
        },
        ratings: [
          for (final MapEntry(:key, value: label) in _ratingLabels.entries)
            if (json[key] case final int value when value >= 1 && value <= 5)
              (label: label, value: value),
        ],
      );
    }
    throw const FormatException('Breed requires non-empty id and name');
  }

  /// Короткие характеристики для плиток; темперамент показывается тегами отдельно.
  List<Fact> get facts => [
    if (origin case final origin?) (label: 'Родина', value: origin),
    if (lifeSpan case final lifeSpan?) (label: 'Живёт', value: '$lifeSpan лет'),
    if (weightKg case final weightKg?) (label: 'Вес', value: '$weightKg кг'),
  ];

  List<String> get temperamentTags => [
    for (final tag in (temperament ?? '').split(','))
      if (tag.trim().isNotEmpty) tag.trim(),
  ];
}

class CatPhoto {
  const CatPhoto({required this.id, required this.url, required this.breed});

  final String id;
  final String url;
  final Breed breed;

  factory CatPhoto.fromJson(Map<String, dynamic> json, Breed breed) {
    if (json case {'id': final String id, 'url': final String url}
        when id.isNotEmpty && url.isNotEmpty) {
      return CatPhoto(id: id, url: url, breed: breed);
    }
    throw const FormatException('Cat image requires id and url');
  }
}

String? _text(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// "12 - 15" из API превращается в "12-15".
String? _range(Object? value) =>
    _text(value)?.replaceAll(RegExp(r'\s*-\s*'), '-');
