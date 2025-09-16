import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'services/gemini_service.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Motto - Meal Analysis',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const MainScreen(),
    );
  }
}

// Add a global meal history list
List<Map<String, dynamic>> mealHistory = [];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = [
    const MealAnalysisScreen(),
    const MealPlanningScreen(),
    const HistoryScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Analyze Meal',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Meal Planning',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}

class MealAnalysisScreen extends StatefulWidget {
  const MealAnalysisScreen({super.key});

  @override
  State<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends State<MealAnalysisScreen>
    with SingleTickerProviderStateMixin {
  File? _selectedImage;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  final ImagePicker _picker = ImagePicker();
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (photo != null) {
        setState(() {
          _selectedImage = File(photo.path);
          _analysisResult = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to take photo: $e')),
      );
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _analysisResult = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick image: $e')),
      );
    }
  }

  Future<void> _analyzeMeal() async {
    if (_selectedImage == null) return;
    setState(() {
      _isAnalyzing = true;
    });
    try {
      final result = await GeminiService.analyzeMealImage(_selectedImage!);
      setState(() {
        _analysisResult = result;
      });
      _controller.forward(from: 0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal analyzed successfully!')),
      );
    } catch (e) {
      print('Analysis error: $e');
      _showApiErrorDialog(context, 'Failed to analyze meal', e.toString());
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  void _saveMealToHistory() {
    if (_analysisResult != null) {
      final meal = Map<String, dynamic>.from(_analysisResult!);
      meal['savedAt'] = DateTime.now();
      mealHistory.add(meal);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal saved to history!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Analysis'),
        backgroundColor: theme.colorScheme.primary.withOpacity(0.8),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade100, Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_selectedImage == null) ...[
                  const Icon(Icons.camera_alt, size: 80, color: Colors.green),
                  const SizedBox(height: 20),
                  const Text(
                    'Take a photo of your meal for AI analysis',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _takePhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Camera'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _pickFromGallery,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Gallery'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) => Opacity(
                      opacity: _fadeAnimation.value,
                      child: child,
                    ),
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(
                          _selectedImage!,
                          height: 220,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_isAnalyzing)
                    Column(
                      children: [
                        const CircularProgressIndicator(color: Colors.green),
                        const SizedBox(height: 10),
                        const Text('Analyzing your meal...',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    )
                  else if (_analysisResult == null)
                    ElevatedButton.icon(
                      onPressed: _analyzeMeal,
                      icon: const Icon(Icons.auto_awesome, color: Colors.white),
                      label: const Text('Analyze Meal'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    )
                  else
                    _buildAnalysisResults(),
                ],
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _selectedImage != null
          ? FloatingActionButton(
              onPressed: () {
                setState(() {
                  _selectedImage = null;
                  _analysisResult = null;
                });
              },
              tooltip: 'Take New Photo',
              backgroundColor: Colors.orange,
              child: const Icon(Icons.refresh),
            )
          : null,
    );
  }

  Widget _buildAnalysisResults() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) => Opacity(
        opacity: _fadeAnimation.value,
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 6,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.green.shade200,
                        child: const Icon(Icons.restaurant_menu,
                            color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _analysisResult!['mealName']?.toString() ??
                              'Analyzed Meal',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Nutritional Information',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _nutrientChip(
                          'Calories',
                          '${_analysisResult!['calories'] ?? 0}',
                          Colors.orange),
                      _nutrientChip('Protein',
                          '${_analysisResult!['protein'] ?? 0}g', Colors.blue),
                      _nutrientChip('Carbs',
                          '${_analysisResult!['carbs'] ?? 0}g', Colors.purple),
                      _nutrientChip('Fat', '${_analysisResult!['fat'] ?? 0}g',
                          Colors.red),
                      _nutrientChip('Fiber',
                          '${_analysisResult!['fiber'] ?? 0}g', Colors.teal),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 15),
          Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Detected Ingredients',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children:
                        ((_analysisResult!['ingredients'] as List<dynamic>?) ??
                                ['No ingredients detected'])
                            .map((ingredient) => Chip(
                                  label: Text(ingredient.toString()),
                                  backgroundColor: Colors.green.shade50,
                                ))
                            .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _saveMealToHistory,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('Save Meal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nutrientChip(String label, String value, Color color) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _buildNutritionRow(String label, String value) {
    // Not used anymore, replaced by _nutrientChip in new UI
    return const SizedBox.shrink();
  }
}

class MealPlanningScreen extends StatefulWidget {
  const MealPlanningScreen({super.key});

  @override
  State<MealPlanningScreen> createState() => _MealPlanningScreenState();
}

class _MealPlanningScreenState extends State<MealPlanningScreen>
    with SingleTickerProviderStateMixin {
  String _selectedDiet = 'None';
  double _targetCalories = 2000;
  bool _isGenerating = false;
  Map<String, dynamic>? _generatedPlan;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation =
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildMealPlanCarousel() {
    final meals = _generatedPlan!['meals'] as List<dynamic>;
    return SizedBox(
      height: 260,
      child: PageView.builder(
        itemCount: meals.length,
        controller: PageController(viewportFraction: 0.88),
        itemBuilder: (context, index) {
          final meal = meals[index];
          return AnimatedBuilder(
            animation: _fadeAnimation,
            builder: (context, child) => Opacity(
              opacity: _fadeAnimation.value,
              child: child,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  margin:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  color: Colors.green.shade50,
                  child: SizedBox(
                    height: constraints.maxHeight,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.green.shade200,
                                child:
                                    Icon(Icons.fastfood, color: Colors.white),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  meal['mealType'] ?? 'Meal',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text('${meal['calories']} cal'),
                                backgroundColor: Colors.orange.shade100,
                                labelStyle: const TextStyle(
                                    color: Colors.orange,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            meal['name'] ?? 'Meal Name',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            meal['description'] ?? 'Meal description',
                            style: const TextStyle(
                                fontSize: 15, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Planning'),
        backgroundColor: theme.colorScheme.primary.withOpacity(0.8),
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade100, Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              const Text(
                'Create your personalized meal plan',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dietary Preferences',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _selectedDiet,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.green.shade50,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        isExpanded: true,
                        items: [
                          'None',
                          'Vegetarian',
                          'Vegan',
                          'Keto',
                          'Mediterranean'
                        ]
                            .map((diet) => DropdownMenuItem(
                                  value: diet,
                                  child: Text(diet),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDiet = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily Calorie Target',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text('${_targetCalories.round()} calories',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Slider(
                        value: _targetCalories,
                        min: 1200,
                        max: 3500,
                        divisions: 23,
                        activeColor: Colors.green,
                        thumbColor: Colors.orange,
                        onChanged: (value) {
                          setState(() {
                            _targetCalories = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome, color: Colors.white),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _isGenerating ? null : _generateMealPlan,
                  label: _isGenerating
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            ),
                            SizedBox(width: 10),
                            Text('Generating...'),
                          ],
                        )
                      : const Text('Generate Meal Plan'),
                ),
              ),
              if (_generatedPlan != null) ...[
                const SizedBox(height: 30),
                const Text(
                  'Your Meal Plan',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green),
                ),
                const SizedBox(height: 15),
                _buildMealPlanCarousel(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateMealPlan() async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final result = await GeminiService.generateMealPlan(
        dietaryPreference: _selectedDiet,
        targetCalories: _targetCalories,
      );

      setState(() {
        _generatedPlan = result;
      });
      _controller.forward(from: 0);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal plan generated successfully!')),
      );
    } catch (e) {
      print('Meal plan error: $e');
      _showApiErrorDialog(
          context, 'Failed to generate meal plan', e.toString());
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Map<String, num> _nutritionSummary(List<Map<String, dynamic>> meals) {
    num calories = 0, protein = 0, carbs = 0, fat = 0, fiber = 0;
    for (var meal in meals) {
      calories += meal['calories'] ?? 0;
      protein += meal['protein'] ?? 0;
      carbs += meal['carbs'] ?? 0;
      fat += meal['fat'] ?? 0;
      fiber += meal['fiber'] ?? 0;
    }
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
    };
  }

  List<BarChartGroupData> _weeklyBarChartData(DateTime weekStart) {
    List<BarChartGroupData> bars = [];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final meals = getMealsForDay(day);
      final summary = _nutritionSummary(meals);
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: summary['calories']?.toDouble() ?? 0,
              color: Colors.orange,
              width: 18,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    return bars;
  }

  // Helper to get today's and this week's meals
  List<Map<String, dynamic>> getMealsForDay(DateTime day) {
    return mealHistory.where((meal) {
      final date = meal['savedAt'] as DateTime?;
      return date != null &&
          date.year == day.year &&
          date.month == day.month &&
          date.day == day.day;
    }).toList();
  }

  List<Map<String, dynamic>> getMealsForWeek(DateTime weekStart) {
    return mealHistory.where((meal) {
      final date = meal['savedAt'] as DateTime?;
      if (date == null) return false;
      final diff = date.difference(weekStart).inDays;
      return diff >= 0 && diff < 7;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final weekStart = today.subtract(Duration(days: today.weekday - 1));
    final todayMeals = getMealsForDay(today);
    final weekMeals = getMealsForWeek(weekStart);
    final todaySummary = _nutritionSummary(todayMeals);
    final weekSummary = _nutritionSummary(weekMeals);

    return Scaffold(
      appBar: AppBar(
        title: const Text('History & Analytics'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: mealHistory.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.history, size: 80, color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'Your meal history will appear here',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Take photos of your meals to start tracking',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ListView(
                children: [
                  // Nutrition Tracking Summary
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Today\'s Nutrition',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: [
                              _summaryChip('Calories', todaySummary['calories'],
                                  Colors.orange),
                              _summaryChip('Protein', todaySummary['protein'],
                                  Colors.blue),
                              _summaryChip('Carbs', todaySummary['carbs'],
                                  Colors.purple),
                              _summaryChip(
                                  'Fat', todaySummary['fat'], Colors.red),
                              _summaryChip(
                                  'Fiber', todaySummary['fiber'], Colors.teal),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Weekly Nutrition',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: [
                              _summaryChip('Calories', weekSummary['calories'],
                                  Colors.orange),
                              _summaryChip('Protein', weekSummary['protein'],
                                  Colors.blue),
                              _summaryChip(
                                  'Carbs', weekSummary['carbs'], Colors.purple),
                              _summaryChip(
                                  'Fat', weekSummary['fat'], Colors.red),
                              _summaryChip(
                                  'Fiber', weekSummary['fiber'], Colors.teal),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Progress Visualization
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Weekly Calorie Trend',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 240,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                barGroups:
                                    _weeklyBarChartDataEnhanced(weekStart),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: 500,
                                      getTitlesWidget: (value, meta) {
                                        if (value % 500 == 0) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                right: 4.0),
                                            child: Text(
                                              value.toInt().toString(),
                                              style:
                                                  const TextStyle(fontSize: 12),
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                      reservedSize: 40,
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final days = [
                                          'Mon',
                                          'Tue',
                                          'Wed',
                                          'Thu',
                                          'Fri',
                                          'Sat',
                                          'Sun'
                                        ];
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4.0),
                                          child: Text(days[value.toInt() % 7],
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        );
                                      },
                                    ),
                                  ),
                                  topTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  horizontalInterval: 500,
                                  getDrawingHorizontalLine: (value) => FlLine(
                                    color: Colors.grey.shade300,
                                    strokeWidth: 1,
                                  ),
                                ),
                                borderData: FlBorderData(
                                  show: true,
                                  border: Border(
                                    left: BorderSide(
                                        color: Colors.grey.shade400, width: 1),
                                    bottom: BorderSide(
                                        color: Colors.grey.shade400, width: 1),
                                  ),
                                ),
                                barTouchData: BarTouchData(
                                  enabled: true,
                                  touchTooltipData: BarTouchTooltipData(
                                    //  tooltipBgColor: Colors.white,
                                    getTooltipItem:
                                        (group, groupIndex, rod, rodIndex) {
                                      final days = [
                                        'Mon',
                                        'Tue',
                                        'Wed',
                                        'Thu',
                                        'Fri',
                                        'Sat',
                                        'Sun'
                                      ];
                                      return BarTooltipItem(
                                        '${days[group.x % 7]}\n',
                                        const TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold),
                                        children: [
                                          TextSpan(
                                            text: '${rod.toY.toInt()} cal',
                                            style: const TextStyle(
                                                color: Colors.orange,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                                minY: 0,
                                maxY: _getMaxY(weekStart) + 500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('Day of Week',
                                  style: TextStyle(fontSize: 12)),
                              Text('Calories', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Meal History List
                  const Text(
                    'Saved Meals',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  ...mealHistory.reversed.map((meal) => Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(18.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.green.shade100,
                                    child: const Icon(Icons.restaurant,
                                        color: Colors.green),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      meal['mealName']?.toString() ?? 'Meal',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${meal['calories']} cal',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Use Wrap instead of Row for nutrient chips
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _nutrientChip('Protein',
                                      '${meal['protein']}g', Colors.blue),
                                  _nutrientChip('Carbs', '${meal['carbs']}g',
                                      Colors.purple),
                                  _nutrientChip(
                                      'Fat', '${meal['fat']}g', Colors.red),
                                  _nutrientChip('Fiber', '${meal['fiber']}g',
                                      Colors.teal),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Ingredients:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                children:
                                    (meal['ingredients'] as List<dynamic>?)
                                            ?.map((ing) => Chip(
                                                  label: Text(ing.toString()),
                                                  backgroundColor:
                                                      Colors.green.shade50,
                                                ))
                                            .toList() ??
                                        [],
                              ),
                              if (meal['savedAt'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    'Saved: ${_formatDate(meal['savedAt'])}',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      )),
                ],
              ),
      ),
    );
  }

  Widget _summaryChip(String label, num? value, Color color) {
    return Chip(
      label: Text('$label: ${value?.toStringAsFixed(0) ?? "0"}'),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget _nutrientChip(String label, String value, Color color) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  // Enhanced bar chart data with gradient color
  List<BarChartGroupData> _weeklyBarChartDataEnhanced(DateTime weekStart) {
    List<BarChartGroupData> bars = [];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final meals = getMealsForDay(day);
      final summary = _nutritionSummary(meals);
      bars.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: summary['calories']?.toDouble() ?? 0,
              gradient: LinearGradient(
                colors: [Colors.orange, Colors.deepOrange],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 18,
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ),
      );
    }
    return bars;
  }

  double _getMaxY(DateTime weekStart) {
    double maxY = 0;
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final meals = getMealsForDay(day);
      final summary = _nutritionSummary(meals);
      final calories = summary['calories']?.toDouble() ?? 0;
      if (calories > maxY) maxY = calories;
    }
    return maxY;
  }
}

// Add this helper function outside any class
void _showApiErrorDialog(BuildContext context, String title, String error) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(color: Colors.red)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sorry, something went wrong while communicating with the server.',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          const Text(
            'Please check your internet connection or try again later.',
            style: TextStyle(fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK', style: TextStyle(color: Colors.green)),
        ),
      ],
    ),
  );
}
