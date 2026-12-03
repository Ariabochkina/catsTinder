typedef Fact = ({String label, String value});

class Breed {
  const Breed({
    required this.id,
    required this.name,
    this.description,
    this.origin,
    this.temperament,
    this.lifeSpan,
    this.coat,
    this.weightKg,
    this.altNames,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String? description;
  final String? origin;
  final String? temperament;
  final String? lifeSpan;
  final String? coat;

  /// Есть только в `/breeds`; порода внутри `/images/search` приходит без веса.
  final String? weightKg;
  final String? altNames;
  final String? imageUrl;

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
        coat: _text(json['breed_group']),
        weightKg: switch (json['weight']) {
          {'metric': final Object? metric} => _range(metric),
          _ => null,
        },
        altNames: _text(json['alt_names']),
        imageUrl: switch (json['image']) {
          {'url': final Object? url} => _text(url),
          _ => null,
        },
      );
    }
    throw const FormatException('Breed requires non-empty id and name');
  }

  /// Короткие характеристики для плиток; темперамент показывается тегами отдельно.
  List<Fact> get facts => [
    if (origin case final origin?) (label: 'Origin', value: origin),
    if (lifeSpan case final lifeSpan?) (label: 'Lives', value: '$lifeSpan yrs'),
    if (coat case final coat?) (label: 'Coat', value: coat),
    if (weightKg case final weightKg?) (label: 'Weight', value: '$weightKg kg'),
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
