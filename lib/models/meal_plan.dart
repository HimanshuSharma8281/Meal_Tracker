import 'meal.dart';

class MealPlan {
  final String id;
  final DateTime date;
  final List<Meal> breakfast;
  final List<Meal> lunch;
  final List<Meal> dinner;
  final List<Meal> snacks;
  final NutritionalSummary dailySummary;
  final String? dietaryPreference;
  final double targetCalories;

  MealPlan({
    required this.id,
    required this.date,
    required this.breakfast,
    required this.lunch,
    required this.dinner,
    required this.snacks,
    required this.dailySummary,
    this.dietaryPreference,
    required this.targetCalories,
  });

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['id'],
      date: DateTime.parse(json['date']),
      breakfast: (json['breakfast'] as List)
          .map((meal) => Meal.fromJson(meal))
          .toList(),
      lunch:
          (json['lunch'] as List).map((meal) => Meal.fromJson(meal)).toList(),
      dinner:
          (json['dinner'] as List).map((meal) => Meal.fromJson(meal)).toList(),
      snacks:
          (json['snacks'] as List).map((meal) => Meal.fromJson(meal)).toList(),
      dailySummary: NutritionalSummary.fromJson(json['dailySummary']),
      dietaryPreference: json['dietaryPreference'],
      targetCalories: json['targetCalories']?.toDouble() ?? 2000.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'breakfast': breakfast.map((meal) => meal.toJson()).toList(),
      'lunch': lunch.map((meal) => meal.toJson()).toList(),
      'dinner': dinner.map((meal) => meal.toJson()).toList(),
      'snacks': snacks.map((meal) => meal.toJson()).toList(),
      'dailySummary': dailySummary.toJson(),
      'dietaryPreference': dietaryPreference,
      'targetCalories': targetCalories,
    };
  }

  List<Meal> get allMeals => [...breakfast, ...lunch, ...dinner, ...snacks];

  int get totalMeals => allMeals.length;

  bool get isCompleted =>
      breakfast.isNotEmpty && lunch.isNotEmpty && dinner.isNotEmpty;

  double get calorieProgress => dailySummary.calories / targetCalories;

  MealPlan copyWith({
    String? id,
    DateTime? date,
    List<Meal>? breakfast,
    List<Meal>? lunch,
    List<Meal>? dinner,
    List<Meal>? snacks,
    NutritionalSummary? dailySummary,
    String? dietaryPreference,
    double? targetCalories,
  }) {
    return MealPlan(
      id: id ?? this.id,
      date: date ?? this.date,
      breakfast: breakfast ?? this.breakfast,
      lunch: lunch ?? this.lunch,
      dinner: dinner ?? this.dinner,
      snacks: snacks ?? this.snacks,
      dailySummary: dailySummary ?? this.dailySummary,
      dietaryPreference: dietaryPreference ?? this.dietaryPreference,
      targetCalories: targetCalories ?? this.targetCalories,
    );
  }
}

class NutritionalSummary {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;

  NutritionalSummary({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    this.sugar = 0.0,
    this.sodium = 0.0,
  });

  factory NutritionalSummary.fromJson(Map<String, dynamic> json) {
    return NutritionalSummary(
      calories: json['calories']?.toDouble() ?? 0.0,
      protein: json['protein']?.toDouble() ?? 0.0,
      carbs: json['carbs']?.toDouble() ?? 0.0,
      fat: json['fat']?.toDouble() ?? 0.0,
      fiber: json['fiber']?.toDouble() ?? 0.0,
      sugar: json['sugar']?.toDouble() ?? 0.0,
      sodium: json['sodium']?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
    };
  }

  NutritionalSummary operator +(NutritionalSummary other) {
    return NutritionalSummary(
      calories: calories + other.calories,
      protein: protein + other.protein,
      carbs: carbs + other.carbs,
      fat: fat + other.fat,
      fiber: fiber + other.fiber,
      sugar: sugar + other.sugar,
      sodium: sodium + other.sodium,
    );
  }

  static NutritionalSummary fromMeals(List<Meal> meals) {
    return meals.fold(
      NutritionalSummary(
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
        fiber: 0,
        sugar: 0,
        sodium: 0,
      ),
      (summary, meal) => summary + meal.nutritionalInfo,
    );
  }
}

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }
}
