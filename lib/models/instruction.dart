class Instruction {
  final int id;
  final String article;
  final String title;
  final String description;
  final List<String> details;
  final List<String> detailsImages;
  final List<String> steps;
  final List<String> images;
  final List<String> hints;
  final List<String> tips;
  final String category;
  final int difficulty;
  final int estimatedTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  Instruction({
    required this.id,
    required this.article,
    required this.title,
    required this.description,
    required this.details,
    required this.detailsImages,
    required this.steps,
    required this.images,
    required this.hints,
    required this.tips,
    required this.category,
    required this.difficulty,
    required this.estimatedTime,
    required this.createdAt,
    required this.updatedAt,
  });

  // Фабричный метод для создания из JSON (с сервера)
  factory Instruction.fromJson(Map<String, dynamic> json) {
    return Instruction(
      id: json['id'] as int,
      article: json['article'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      details: List<String>.from(json['details'] ?? []),
      detailsImages: List<String>.from(json['details_images'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      images: List<String>.from(json['images'] ?? []),
      hints: List<String>.from(json['hints'] ?? []),
      tips: List<String>.from(json['tips'] ?? []),
      category: json['category'] as String,
      difficulty: json['difficulty'] as int,
      estimatedTime: json['estimated_time'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // Метод для конвертации в JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'article': article,
      'title': title,
      'description': description,
      'details': details,
      'details_images': detailsImages,
      'steps': steps,
      'images': images,
      'hints': hints,
      'tips': tips,
      'category': category,
      'difficulty': difficulty,
      'estimated_time': estimatedTime,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Метод для копирования с изменениями
  Instruction copyWith({
    int? id,
    String? article,
    String? title,
    String? description,
    List<String>? details,
    List<String>? detailsImages,
    List<String>? steps,
    List<String>? images,
    List<String>? hints,
    List<String>? tips,
    String? category,
    int? difficulty,
    int? estimatedTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Instruction(
      id: id ?? this.id,
      article: article ?? this.article,
      title: title ?? this.title,
      description: description ?? this.description,
      details: details ?? this.details,
      detailsImages: detailsImages ?? this.detailsImages,
      steps: steps ?? this.steps,
      images: images ?? this.images,
      hints: hints ?? this.hints,
      tips: tips ?? this.tips,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      estimatedTime: estimatedTime ?? this.estimatedTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Instruction(id: $id, title: $title, category: $category)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Instruction && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}