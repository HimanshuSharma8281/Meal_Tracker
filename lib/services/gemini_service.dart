import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/environment.dart';

class GeminiService {
  static Future<Map<String, dynamic>> analyzeMealImage(File imageFile) async {
    try {
      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      print('Sending request to Gemini API...');
      
      final response = await http.post(
        Uri.parse('${Environment.geminiApiUrl}?key=${Environment.geminiApiKey}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': 'Analyze this meal image and provide nutritional information. Return ONLY a JSON object with: mealName (string), calories (number), protein (number in grams), carbs (number in grams), fat (number in grams), fiber (number in grams), and ingredients (array of strings). Be as accurate as possible based on what you see in the image.'
                },
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image
                  }
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.1,
            'topK': 32,
            'topP': 1,
            'maxOutputTokens': 1000,
          }
        }),
      );

      print('Response status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final content = data['candidates'][0]['content']['parts'][0]['text'];
          
          // Try to parse JSON from the response
          try {
            final jsonStart = content.indexOf('{');
            final jsonEnd = content.lastIndexOf('}') + 1;
            if (jsonStart != -1 && jsonEnd > jsonStart) {
              final jsonString = content.substring(jsonStart, jsonEnd);
              final parsedResult = jsonDecode(jsonString);
              
              // Validate the structure
              if (parsedResult is Map<String, dynamic> &&
                  parsedResult.containsKey('mealName') &&
                  parsedResult.containsKey('calories')) {
                return parsedResult;
              }
            }
          } catch (e) {
            print('JSON parsing error: $e');
          }
          
          // If JSON parsing fails, return a default structure with the content
          return _parseTextResponse(content);
        } else {
          throw Exception('No candidates in API response');
        }
      } else {
        final errorBody = response.body;
        print('API Error: $errorBody');
        throw Exception('API call failed with status ${response.statusCode}: $errorBody');
      }
    } catch (e) {
      print('Error in analyzeMealImage: $e');
      throw Exception('Failed to analyze meal: $e');
    }
  }

  static Map<String, dynamic> _parseTextResponse(String content) {
    // Try to extract nutritional information from text response
    final lines = content.split('\n');
    String mealName = 'Analyzed Meal';
    int calories = 400;
    int protein = 20;
    int carbs = 30;
    int fat = 15;
    int fiber = 5;
    List<String> ingredients = ['Mixed ingredients'];

    // Simple text parsing for fallback
    for (String line in lines) {
      final lowerLine = line.toLowerCase();
      if (lowerLine.contains('meal') || lowerLine.contains('dish')) {
        mealName = line.trim().replaceAll(RegExp(r'[^\w\s]'), '').trim();
        if (mealName.length > 50) mealName = 'Analyzed Meal';
        break;
      }
      
      // Try to extract numbers for nutritional values
      final calorieMatch = RegExp(r'(\d+)\s*calories?', caseSensitive: false).firstMatch(line);
      if (calorieMatch != null) {
        calories = int.tryParse(calorieMatch.group(1)!) ?? calories;
      }
    }

    return {
      'mealName': mealName,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'ingredients': ingredients
    };
  }

  static Future<Map<String, dynamic>> generateMealPlan({
    required String dietaryPreference,
    required double targetCalories,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Environment.geminiApiUrl}?key=${Environment.geminiApiKey}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': 'Create a daily meal plan for someone with $dietaryPreference dietary preference and a target of ${targetCalories.round()} calories. Include breakfast, lunch, dinner, and 2 snacks. For each meal, provide the name, estimated calories, and brief description. Return as JSON with meals array containing: mealType, name, calories, description.'
                }
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.3,
            'topK': 32,
            'topP': 1,
            'maxOutputTokens': 2000,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['candidates'][0]['content']['parts'][0]['text'];
        
        try {
          final jsonStart = content.indexOf('{');
          final jsonEnd = content.lastIndexOf('}') + 1;
          if (jsonStart != -1 && jsonEnd > jsonStart) {
            final jsonString = content.substring(jsonStart, jsonEnd);
            return jsonDecode(jsonString);
          }
        } catch (e) {
          return _generateDefaultMealPlan(targetCalories);
        }
      }
      
      throw Exception('API call failed: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to generate meal plan: $e');
    }
  }

  static Map<String, dynamic> _generateDefaultMealPlan(double calories) {
    return {
      'meals': [
        {
          'mealType': 'Breakfast',
          'name': 'Healthy Breakfast',
          'calories': (calories * 0.25).round(),
          'description': 'Nutritious morning meal'
        },
        {
          'mealType': 'Lunch',
          'name': 'Balanced Lunch',
          'calories': (calories * 0.35).round(),
          'description': 'Satisfying midday meal'
        },
        {
          'mealType': 'Dinner',
          'name': 'Light Dinner',
          'calories': (calories * 0.3).round(),
          'description': 'Evening meal'
        },
        {
          'mealType': 'Snacks',
          'name': 'Healthy Snacks',
          'calories': (calories * 0.1).round(),
          'description': 'Two small snacks'
        }
      ]
    };
  }
}
     
