import 'package:hive_flutter/hive_flutter.dart';

part 'recipe.g.dart';

@HiveType(typeId: 0)
class Recipe extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String sourceUrl;

  @HiveField(4)
  SourceType sourceType;

  @HiveField(5)
  List<Ingredient> ingredients;

  @HiveField(6)
  List<CookingStep> steps;

  @HiveField(7)
  String? thumbnailUrl;

  @HiveField(8)
  DateTime savedAt;

  @HiveField(9)
  int? servings;

  @HiveField(10)
  String? cookingTime;

  @HiveField(11)
  bool isFavorite;

  @HiveField(12)
  List<String> tags;

  Recipe({
    required this.id,
    required this.title,
    this.description,
    required this.sourceUrl,
    required this.sourceType,
    required this.ingredients,
    required this.steps,
    this.thumbnailUrl,
    required this.savedAt,
    this.servings,
    this.cookingTime,
    this.isFavorite = false,
    this.tags = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'sourceUrl': sourceUrl,
        'sourceType': sourceType.name,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        'steps': steps.map((e) => e.toJson()).toList(),
        'thumbnailUrl': thumbnailUrl,
        'savedAt': savedAt.toIso8601String(),
        'servings': servings,
        'cookingTime': cookingTime,
        'isFavorite': isFavorite,
        'tags': tags,
      };
}

@HiveType(typeId: 1)
class Ingredient extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String? amount;

  @HiveField(2)
  String? unit;

  @HiveField(3)
  String? note;

  @HiveField(4)
  String? group;

  Ingredient({
    required this.name,
    this.amount,
    this.unit,
    this.note,
    this.group,
  });

  String get displayText {
    final parts = <String>[name];
    if (amount != null || unit != null) {
      final qty = [amount, unit].where((e) => e != null).join('');
      parts.add(qty);
    }
    if (note != null) parts.add('($note)');
    return parts.join(' ');
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'amount': amount,
        'unit': unit,
        'note': note,
        'group': group,
      };
}

@HiveType(typeId: 2)
class CookingStep extends HiveObject {
  @HiveField(0)
  int order;

  @HiveField(1)
  String description;

  @HiveField(2)
  String? tip;

  @HiveField(3)
  String? imageUrl;

  @HiveField(4)
  int? durationMinutes;

  CookingStep({
    required this.order,
    required this.description,
    this.tip,
    this.imageUrl,
    this.durationMinutes,
  });

  Map<String, dynamic> toJson() => {
        'order': order,
        'description': description,
        'tip': tip,
        'imageUrl': imageUrl,
        'durationMinutes': durationMinutes,
      };
}

@HiveType(typeId: 3)
enum SourceType {
  @HiveField(0)
  website,
  @HiveField(1)
  youtube,
  @HiveField(2)
  twitter,
  @HiveField(3)
  instagram,
  @HiveField(4)
  tiktok,
  @HiveField(5)
  other,
}

extension SourceTypeExt on SourceType {
  String get label {
    switch (this) {
      case SourceType.website:
        return 'ウェブサイト';
      case SourceType.youtube:
        return 'YouTube';
      case SourceType.twitter:
        return 'X (Twitter)';
      case SourceType.instagram:
        return 'Instagram';
      case SourceType.tiktok:
        return 'TikTok';
      case SourceType.other:
        return 'その他';
    }
  }

  String get icon {
    switch (this) {
      case SourceType.website:
        return '🌐';
      case SourceType.youtube:
        return '▶️';
      case SourceType.twitter:
        return '𝕏';
      case SourceType.instagram:
        return '📸';
      case SourceType.tiktok:
        return '🎵';
      case SourceType.other:
        return '📄';
    }
  }
}
