class Character {
  final String name;
  final String game;
  final String faction;
  final String? element;
  final String? path;
  final String role;
  final String image;

  Character({
    required this.name,
    required this.game,
    required this.faction,
    this.element,
    this.path,
    required this.role,
    required this.image, 
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      name: json['name'] ?? '',
      game: json['game'] ?? '',
      faction: json['faction'],
      element: json['element'],
      path: json['path'],
      role: json['role'] ?? '',
      image: json['image'] ?? 'https://via.placeholder.com/150',
    );
  }
}