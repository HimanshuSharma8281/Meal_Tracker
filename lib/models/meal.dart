import 'dart:io';
import 'meal_plan.dart';

class Meal {
  final String id;
  final String name;
  final String? description;
  final NutritionalSummary nutritionalInfo;
  final List<String> ingredients;
  final String? imagePath;
  final DateTime analyzedAt;
  final MealType? mealType;
  final bool isUserGenerated;
  final double? servingSize;
  final String? servingUnit;

  Meal({
    required this.id,
    required this.name,
    this.description,
    required this.nutritionalInfo,
    required this.ingredients,
    this.imagePath,
    required this.analyzedAt,
    this.mealType,
    this.isUserGenerated = false,
    this.servingSize,
    this.servingUnit,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      nutritionalInfo: NutritionalSummary.fromJson(json['nutritionalInfo']),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      imagePath: json['imagePath'],
      analyzedAt: DateTime.parse(json['analyzedAt']),
      mealType: json['mealType'] != null
          ? MealType.values.firstWhere((e) => e.name == json['mealType'])
          : null,
      isUserGenerated: json['isUserGenerated'] ?? false,
      servingSize: json['servingSize']?.toDouble(),
      servingUnit: json['servingUnit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'nutritionalInfo': nutritionalInfo.toJson(),
      'ingredients': ingredients,
      'imagePath': imagePath,
      'analyzedAt': analyzedAt.toIso8601String(),
      'mealType': mealType?.name,
      'isUserGenerated': isUserGenerated,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
    };
  }

  File? get imageFile {
    if (imagePath != null) {
      return File(imagePath!);
    }
    return null;
  }

  bool get hasImage => imagePath != null && File(imagePath!).existsSync();

  String get displayServingSize {
    if (servingSize != null && servingUnit != null) {
      return '$servingSize $servingUnit';
    }
    return 'Standard serving';
  }

  Meal copyWith({
    String? id,
    String? name,
    String? description,
    NutritionalSummary? nutritionalInfo,
    List<String>? ingredients,
    String? imagePath,
    DateTime? analyzedAt,
    MealType? mealType,
    bool? isUserGenerated,
    double? servingSize,
    String? servingUnit,
  }) {
    return Meal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      nutritionalInfo: nutritionalInfo ?? this.nutritionalInfo,
      ingredients: ingredients ?? this.ingredients,
      imagePath: imagePath ?? this.imagePath,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      mealType: mealType ?? this.mealType,
      isUserGenerated: isUserGenerated ?? this.isUserGenerated,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
    );
  }

  // Factory method for creating a meal from AI analysis
  factory Meal.fromAIAnalysis({
    required String name,
    String? description,
    required Map<String, dynamic> nutritionalData,
    required List<String> ingredients,
    String? imagePath,
    MealType? mealType,
  }) {
    return Meal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: description,
      nutritionalInfo: NutritionalSummary.fromJson(nutritionalData),
      ingredients: ingredients,
      imagePath: imagePath,
      analyzedAt: DateTime.now(),
      mealType: mealType,
      isUserGenerated: false,
    );
  }

  // Calculate nutritional density score (nutrients per calorie)
  double get nutritionalDensityScore {
    if (nutritionalInfo.calories <= 0) return 0.0;

    final proteinScore =
        (nutritionalInfo.protein * 4) / nutritionalInfo.calories;
    final fiberScore = (nutritionalInfo.fiber * 2) / nutritionalInfo.calories;

    return (proteinScore + fiberScore) * 100;
  }

  // Check if meal meets dietary restrictions
  bool meetsDietaryRestriction(String restriction) {
    switch (restriction.toLowerCase()) {
      case 'vegetarian':
        return !ingredients.any((ingredient) => _meatKeywords
            .any((meat) => ingredient.toLowerCase().contains(meat)));
      case 'vegan':
        return !ingredients.any((ingredient) => [
              ..._meatKeywords,
              ..._dairyKeywords
            ].any((animal) => ingredient.toLowerCase().contains(animal)));
      case 'keto':
        return nutritionalInfo.carbs <= 20;
      case 'low-fat':
        return nutritionalInfo.fat <= 10;
      default:
        return true;
    }
  }

  static const List<String> _meatKeywords = [
    'chicken',
    'beef',
    'pork',
    'fish',
    'turkey',
    'lamb',
    'seafood'
  ];

  static const List<String> _dairyKeywords = [
    'milk',
    'cheese',
    'butter',
    'cream',
    'yogurt'
  ];
}

// Analysis result model for Gemini AI responses
class MealAnalysisResult {
  final String mealName;
  final String? description;
  final Map<String, dynamic> nutritionalInfo;
  final List<String> ingredients;
  final double confidence;
  final List<String> suggestions;

  MealAnalysisResult({
    required this.mealName,
    this.description,
    required this.nutritionalInfo,
    required this.ingredients,
    required this.confidence,
    this.suggestions = const [],
  });

  factory MealAnalysisResult.fromJson(Map<String, dynamic> json) {
    return MealAnalysisResult(
      mealName: json['mealName'] ?? 'Unknown Meal',
      description: json['description'],
      nutritionalInfo: json['nutritionalInfo'] ?? {},
      ingredients: List<String>.from(json['ingredients'] ?? []),
      confidence: json['confidence']?.toDouble() ?? 0.0,
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }

  Meal toMeal({String? imagePath, MealType? mealType}) {
    return Meal.fromAIAnalysis(
      name: mealName,
      description: description,
      nutritionalData: nutritionalInfo,
      ingredients: ingredients,
      imagePath: imagePath,
      mealType: mealType,
    );
  }

  bool get isHighConfidence => confidence >= 0.8;
  bool get isMediumConfidence => confidence >= 0.6 && confidence < 0.8;
  bool get isLowConfidence => confidence < 0.6;
}
