# Habit Tracker 📱

A modern, cross-platform habit tracking application built with Flutter that helps users build and maintain positive habits through intuitive tracking, motivation, and analytics.

## 🚀 Features

### Core Functionality
- **Habit Management**: Create, edit, and delete daily/weekly habits
- **Progress Tracking**: Monitor completion streaks and overall progress
- **Category Organization**: Organize habits by categories (Health, Study, Fitness, Productivity, Mental Health, Others)
- **Smart Notifications**: Track completion status and maintain streaks

### User Experience
- **Modern UI/UX**: Clean, intuitive interface with Material Design 3
- **Dark/Light Theme**: Automatic theme switching with user preference support
- **Responsive Design**: Optimized for mobile, tablet, and desktop
- **Smooth Animations**: Engaging interactions and visual feedback

### Motivation & Inspiration
- **Daily Quotes**: Curated motivational quotes from multiple APIs
- **Favorite Quotes**: Save and manage your favorite inspirational quotes
- **Quote Sharing**: Copy quotes to clipboard for easy sharing

### Data & Sync
- **Cloud Storage**: Firebase Firestore integration for data persistence
- **User Authentication**: Secure user accounts with Firebase Auth
- **Cross-Device Sync**: Access your habits from any device
- **Offline Support**: Demo mode for offline usage

### Analytics & Insights
- **Streak Tracking**: Monitor consecutive completion days
- **Progress Visualization**: Visual representation of habit completion
- **Historical Data**: Track long-term habit performance
- **Completion Statistics**: View completion rates and patterns

## 🛠️ Technology Stack

- **Frontend**: Flutter 3.x
- **Backend**: Firebase
  - **Authentication**: Firebase Auth
  - **Database**: Cloud Firestore
  - **Hosting**: Firebase Hosting
- **State Management**: Provider pattern
- **APIs**: Quotable API, ZenQuotes API
- **Platforms**: Android, iOS, Web, Desktop

## 📱 Screenshots


![1](https://github.com/user-attachments/assets/668e6628-07fe-4f3e-8366-3ff7908e5865)
![2](https://github.com/user-attachments/assets/726180b9-741d-4f33-b04d-b62f42d6aab7)
![3](https://github.com/user-attachments/assets/00852e8d-1fed-4307-9cf3-11cdad477d04)
![4](https://github.com/user-attachments/assets/b528019d-e16f-40e1-b184-79510d0634d7)
![5](https://github.com/user-attachments/assets/1f7f5f56-72e1-4962-8107-4b6d32f818e6)
![6](https://github.com/user-attachments/assets/f548c167-0ba0-446a-bff8-27aa50082c8f)
![7](https://github.com/user-attachments/assets/2e85f7d4-0ea1-40f0-b383-c4405103b304)
![8](https://github.com/user-attachments/assets/5f76b94d-98db-4c9e-8404-027be93ef010)
![9](https://github.com/user-attachments/assets/93130007-6e10-4584-bc03-793ef87ee59d)
![10](https://github.com/user-attachments/assets/a608185f-44d0-4432-9f42-a9e10dfaba23)
![11](https://github.com/user-attachments/assets/93abeb49-5fe4-4633-901b-0b87deee8b7e)
![12](https://github.com/user-attachments/assets/bb66e7b3-a91b-4264-b01d-e52b934527e3)
![13](https://github.com/user-attachments/assets/5faf60ed-643f-427c-8003-83e34cc27c1e)
![14](https://github.com/user-attachments/assets/88b43aa3-aa37-481b-afc7-1b244459dd40)
![15](https://github.com/user-attachments/assets/256a9c39-598a-4684-b158-09e42b689976)
![16](https://github.com/user-attachments/assets/6789a848-4bfb-4fd4-aa13-903043dbe83f)


## 🏗️ Project Structure

```
lib/
├── main.dart                          # App entry point and configuration
├── firebase_options.dart              # Firebase configuration
├── models/                            # Data models
│   ├── habit.dart                    # Habit entity model
│   ├── quote.dart                    # Quote entity model
│   └── user_profile.dart             # User profile model
├── providers/                         # State management
│   ├── auth_provider.dart            # Authentication state
│   ├── habits_provider.dart          # Habits data management
│   ├── profile_provider.dart         # User profile state
│   ├── quotes_provider.dart          # Quotes and favorites
│   └── theme_provider.dart           # Theme and appearance
├── screens/                           # UI screens
│   ├── auth/                         # Authentication screens
│   │   ├── login_screen.dart        # User login
│   │   └── splash_screen.dart       # App splash screen
│   ├── favorites_quotes_screen.dart  # Favorite quotes view
│   ├── habit_detail_screen.dart      # Individual habit details
│   ├── habit_form_screen.dart        # Create/edit habit form
│   ├── home_screen.dart              # Main dashboard
│   ├── profile_screen.dart           # User profile
│   └── settings_screen.dart          # App settings
├── services/                          # Business logic and external services
│   ├── auth_service.dart             # Authentication operations
│   ├── firestore_service.dart        # Database operations
│   ├── preferences_service.dart      # Local storage
│   └── quotes_service.dart           # External quotes API
├── utils/                             # Utility functions and constants
│   ├── constants.dart                # App constants
│   ├── firestore_paths.dart          # Database path definitions
│   ├── streak_utils.dart             # Streak calculation logic
│   └── validators.dart               # Input validation
└── widgets/                           # Reusable UI components
    ├── habit_card.dart               # Individual habit display
    └── quote_carousel.dart           # Quotes display carousel
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Firebase project setup

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/habit_tracker.git
   cd habit_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project
   - Enable Authentication and Firestore
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place configuration files in appropriate directories

4. **Run the app**
   ```bash
   flutter run
   ```

### Configuration

1. **Firebase Configuration**
   - Update `lib/firebase_options.dart` with your Firebase project settings
   - Configure authentication methods in Firebase Console
   - Set up Firestore security rules

2. **API Keys** (Optional)
   - Configure external quote APIs in `lib/services/quotes_service.dart`
   - Add API keys to environment variables if required

## 📋 Usage

### Creating Habits
1. Tap the "+" button on the home screen
2. Fill in habit details (title, category, frequency)
3. Set optional notes and start date
4. Save to start tracking

### Tracking Progress
- Mark habits as complete by tapping the checkbox
- View current streaks and completion history
- Monitor progress through the dashboard

### Managing Favorites
- Like quotes to save them to favorites
- Access favorite quotes from the heart icon
- Share inspirational quotes with others

## 🔧 Configuration

### Environment Variables
```bash
# Firebase Configuration
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_API_KEY=your_api_key

# External APIs (Optional)
QUOTABLE_API_URL=https://api.quotable.io
ZENQUOTES_API_URL=https://zenquotes.io
```

### Build Variants
- **Debug**: Development build with debugging enabled
- **Release**: Production build optimized for performance
- **Profile**: Performance profiling build

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## 📦 Building

### Android APK
```bash
flutter build apk --release
```

### iOS App Bundle
```bash
flutter build ios --release
```

### Web Build
```bash
flutter build web --release
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Follow Flutter coding conventions
- Write meaningful commit messages
- Add tests for new features
- Update documentation as needed

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Flutter Team**: For the amazing cross-platform framework
- **Firebase**: For backend services and infrastructure
- **Quotable API**: For inspirational quotes
- **ZenQuotes API**: For additional quote content
- **Material Design**: For design guidelines and inspiration

## 📞 Support
- **Email**: farahakhan518@gmail.com

## 🔮 Roadmap

### Upcoming Features
- [ ] Habit reminders and notifications
- [ ] Advanced analytics and charts
- [ ] Social features and sharing
- [ ] Habit templates and suggestions
- [ ] Export/import functionality
- [ ] Multi-language support

### Long-term Goals
- [ ] AI-powered habit recommendations
- [ ] Integration with health apps
- [ ] Wearable device support
- [ ] Community features
- [ ] Gamification elements

---

**Made with ❤️ using Flutter**

*Help users build better habits, one day at a time.*
