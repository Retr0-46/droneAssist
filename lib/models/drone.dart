// Модель дрона
class Drone {
  final int id;
  final String name;
  final String description;
  final String imageUrl;
  final double maxSpeed;
  final int flightTime;
  final double maxPayload;
  final String category;
  final String article;
  final List<String> tags;

  Drone({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.maxSpeed,
    required this.flightTime,
    required this.maxPayload,
    required this.category,
    required this.article,
    required this.tags,
  });

  // Фабричный метод для создания из JSON (с сервера)
  factory Drone.fromJson(Map<String, dynamic> json) {
    return Drone(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      maxSpeed: (json['maxSpeed'] as num).toDouble(),
      flightTime: json['flightTime'] as int,
      maxPayload: (json['maxPayload'] as num).toDouble(),
      category: json['category'] as String,
      article: json['article'] as String,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  // Метод для конвертации в JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'maxSpeed': maxSpeed,
      'flightTime': flightTime,
      'maxPayload': maxPayload,
      'category': category,
      'article': article,
      'tags': tags,
    };
  }

  // Метод для копирования с изменениями
  Drone copyWith({
    int? id,
    String? name,
    String? description,
    String? imageUrl,
    double? maxSpeed,
    int? flightTime,
    double? maxPayload,
    String? category,
    String? article,
    List<String>? tags,
  }) {
    return Drone(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      maxSpeed: maxSpeed ?? this.maxSpeed,
      flightTime: flightTime ?? this.flightTime,
      maxPayload: maxPayload ?? this.maxPayload,
      category: category ?? this.category,
      article: article ?? this.article,
      tags: tags ?? this.tags,
    );
  }

  @override
  String toString() {
    return 'Drone(name: $name, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Drone && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}