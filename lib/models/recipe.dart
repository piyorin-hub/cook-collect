/// Core recipe data model.
class Ingredient {
  final String name;
  final String amount;

  const Ingredient({required this.name, this.amount = ''});

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String? ?? '',
      amount: json['amount'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'amount': amount};
}

class Recipe {
  final String id;
  final String title;
  final String servings;
  final String time;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final List<String> tips;
  final String sourceUrl;
  final String sourceType;
  final DateTime savedAt;

  const Recipe({
    required this.id,
    required this.title,
    this.servings = '',
    this.time = '',
    this.ingredients = const [],
    this.steps = const [],
    this.tips = const [],
    required this.sourceUrl,
    required this.sourceType,
    required this.savedAt,
  });

  factory Recipe.fromJson(Map<String, dynamic> json, {String? id}) {
    return Recipe(
      id: id ?? '',
      title: json['title'] as String? ?? '無題のレシピ',
      servings: json['servings'] as String? ?? '',
      time: json['time'] as String? ?? '',
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      steps: (json['steps'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      tips: (json['tips'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      sourceUrl: json['source_url'] as String? ?? '',
      sourceType: json['source_type'] as String? ?? 'Web',
      savedAt: json['saved_at'] != null
          ? DateTime.parse(json['saved_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'servings': servings,
        'time': time,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps,
        'tips': tips,
        'source_url': sourceUrl,
        'source_type': sourceType,
        'saved_at': savedAt.toIso8601String(),
      };

  Recipe copyWith({
    String? id,
    String? title,
    String? servings,
    String? time,
    List<Ingredient>? ingredients,
    List<String>? steps,
    List<String>? tips,
    String? sourceUrl,
    String? sourceType,
    DateTime? savedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      servings: servings ?? this.servings,
      time: time ?? this.time,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      tips: tips ?? this.tips,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceType: sourceType ?? this.sourceType,
      savedAt: savedAt ?? this.savedAt,
    );
  }
}
