/// Model reprezentujący pojedynczą postać z Rick and Morty API.
///
/// Obsługuje zarówno parsowanie z JSON (odpowiedź z REST API),
/// jak i mapowanie do/z lokalnej bazy danych SQLite (tryb offline).
class Character {
  final int id;
  final String name;
  final String status; // Alive / Dead / unknown
  final String species;
  final String type;
  final String gender;
  final String originName;
  final String locationName;
  final String image;
  final int episodeCount;
  final String created;

  const Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.originName,
    required this.locationName,
    required this.image,
    required this.episodeCount,
    required this.created,
  });

  /// Tworzy obiekt z mapy JSON zwróconej przez API.
  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      status: (json['status'] ?? 'unknown') as String,
      species: (json['species'] ?? '') as String,
      type: (json['type'] ?? '') as String,
      gender: (json['gender'] ?? 'unknown') as String,
      originName: (json['origin']?['name'] ?? 'Nieznane') as String,
      locationName: (json['location']?['name'] ?? 'Nieznane') as String,
      image: (json['image'] ?? '') as String,
      episodeCount: (json['episode'] as List?)?.length ?? 0,
      created: (json['created'] ?? '') as String,
    );
  }

  /// Mapa zapisywana do lokalnej bazy danych SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'originName': originName,
      'locationName': locationName,
      'image': image,
      'episodeCount': episodeCount,
      'created': created,
    };
  }

  /// Odtwarza obiekt z wiersza bazy danych SQLite.
  factory Character.fromMap(Map<String, dynamic> map) {
    return Character(
      id: map['id'] as int,
      name: map['name'] as String,
      status: map['status'] as String,
      species: map['species'] as String,
      type: map['type'] as String,
      gender: map['gender'] as String,
      originName: map['originName'] as String,
      locationName: map['locationName'] as String,
      image: map['image'] as String,
      episodeCount: map['episodeCount'] as int,
      created: map['created'] as String,
    );
  }
}
