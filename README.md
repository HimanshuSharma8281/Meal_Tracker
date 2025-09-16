# Motto - AI-Powered Meal Analysis & Planning App

A Flutter mobile application that leverages Google Gemini AI to analyze meal photos and generate personalized meal plans.

## 🚀 Features

### 📸 Meal Photo Analysis
- Camera integration for capturing meal photos
- AI-powered meal identification using Google Gemini 2.5 API
- Detailed nutritional breakdown (calories, protein, carbs, fat, fiber)
- Ingredient detection and listing
- Save analyzed meals for future reference

### 🍽️ Meal Planning Assistant
- User dietary preferences and restrictions input
- Daily calorie and macro goal setting
- AI-generated complete daily meal plans
- Customizable meal types (breakfast, lunch, dinner, snacks)
- Comprehensive nutritional summaries

### 📊 History & Analytics
- Complete meal history tracking
- Daily/weekly nutrition summaries
- Progress visualization with charts and graphs
- Nutrition trend analysis

## 🛠️ Technology Stack

- **Framework:** Flutter (Latest stable version)
- **AI Integration:** Google Gemini 2.5 API
- **State Management:** Provider/Bloc/Riverpod (TBD)
- **HTTP Client:** Dio for API communication
- **Camera:** Camera package for photo capture
- **Local Storage:** Shared Preferences/Hive for offline data
- **UI Design:** Material Design 3

## 📱 Screenshots

*Coming soon...*

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Google Gemini API key

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/motto.git
cd motto
```

2. Install dependencies:
```bash
flutter pub get
```

3. Set up your Google Gemini API key:
   - Create a `.env` file in the root directory
   - Add your API key: `GEMINI_API_KEY=your_api_key_here`

4. Run the app:
```bash
flutter run
```

## 🔧 Configuration

### API Setup
1. Get your Google Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Add the key to your environment variables or `.env` file
3. Never commit your API key to version control

### Permissions
The app requires the following permissions:
- Camera access for photo capture
- Storage access for saving images
- Internet access for API calls

## 📋 TODO

- [ ] Implement camera functionality
- [ ] Integrate Google Gemini API
- [ ] Add state management
- [ ] Implement local storage
- [ ] Create data models
- [ ] Add error handling
- [ ] Implement meal history
- [ ] Add nutrition charts
- [ ] Write unit tests
- [ ] Add integration tests

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support, please open an issue on GitHub or contact [your-email@example.com](mailto:your-email@example.com).