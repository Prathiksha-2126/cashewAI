# CashewAI – Smart Cashew Farming Assistant

A comprehensive mobile Flutter application designed specifically for Goan cashew farmers, providing AI-powered disease detection, pest alerts, market prices, and farming advice in local languages.

## 🌱 Features

### Core Features
- **AI Disease Detection**: Computer vision analysis of cashew leaves, nuts, and trees
- **Pest Outbreak Prediction**: Weather-based risk forecasting for proactive farming
- **AI Farming Advisor**: Voice-enabled agricultural advice in Konkani and Hindi
- **Market Price Monitoring**: Real-time cashew market prices and trends
- **Voice Input Support**: Konkani speech recognition for accessibility

### Technical Features
- **Offline Support**: Partial functionality for rural connectivity
- **Multi-language Support**: Konkani, Hindi, and English interfaces
- **Responsive Design**: Optimized for basic Android smartphones
- **Smooth Animations**: Modern UI with micro-interactions
- **Error Handling**: Comprehensive error states and user feedback

## 📱 Screens

### 1. Splash Screen
- Animated logo entrance
- Loading states
- Smooth transition to login

### 2. Login Screen
- Mobile number authentication
- OTP verification
- Konkani language support
- Form validation

### 3. Home Screen (Ghar)
- Weather widget with local conditions
- Harvest alerts and notifications
- Quick access grid to all features
- Farm summary with performance metrics
- Animated entrance effects

### 4. Scan Crop Screen
- Camera interface with viewfinder
- Gallery image selection
- Real-time scanning animation
- Error handling for permissions
- Analysis loading states

### 5. Diagnosis Screen
- Disease detection results
- Confidence scores
- Treatment recommendations
- Step-by-step guidance
- Konkani language options

### 6. Pest Alerts (Aatavni)
- Risk level categorization (High/Medium/Low)
- Actionable recommendations
- Weather-based predictions
- Interactive alert cards

### 7. AI Saathi (Companion)
- Voice-enabled chat interface
- Speech-to-text in Konkani
- Text-to-speech responses
- Suggested queries
- Multi-language support

### 8. Market Prices (Bhav)
- Real-time market data
- Price trend indicators
- Multiple product categories
- Market news and insights

## 🛠 Technical Stack

### Frontend
- **Flutter**: Cross-platform mobile framework
- **Dart**: Programming language
- **Google Fonts**: Typography (Manrope family)
- **Flutter Animate**: Advanced animations

### Dependencies
- `image_picker`: Camera and gallery access
- `speech_to_text`: Voice recognition
- `flutter_tts`: Text-to-speech
- `permission_handler`: Device permissions
- `cached_network_image`: Image caching
- `lottie`: Animation support
- `provider`: State management
- `shared_preferences`: Local storage

### UI/UX
- **Material Design 3**: Modern design system
- **Custom Theme**: Goan agricultural color palette
- **Responsive Layout**: Adaptive to different screen sizes
- **Accessibility**: Voice input and screen reader support

## 🎨 Design System

### Color Palette
- **Primary**: Golden amber (#7F5600) - Cashew nuts
- **Secondary**: Forest green (#2D6A39) - Agriculture
- **Tertiary**: Earth red (#AF2E32) - Soil and urgency
- **Surface**: Warm cream (#FFF8F6) - Clean background

### Typography
- **Font**: Manrope (Google Fonts)
- **Weights**: 400-900 for hierarchy
- **Languages**: Devanagari script support for Konkani/Hindi

### Components
- **Cards**: Rounded corners (16-32px radius)
- **Buttons**: Pill-shaped with elevation
- **Navigation**: Bottom tab bar with icons
- **Animations**: Smooth transitions and micro-interactions

## 📁 Project Structure

```dart
lib/
├── main.dart                 # App entry point and navigation
├── theme/
│   └── app_theme.dart       # Color scheme and theming
├── screens/
│   ├── splash_screen.dart   # App launch screen
│   ├── login_screen.dart    # Authentication
│   ├── home_screen.dart     # Main dashboard
│   ├── scan_crop_screen.dart # Camera interface
│   ├── diagnosis_screen.dart # Results and treatment
│   ├── pest_alert_screen.dart # Risk notifications
│   ├── ai_saathi_screen.dart # Voice assistant
│   └── baazar_bhav_screen.dart # Market prices
└── utils/
    └── ui_helpers.dart     # Common UI utilities
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- Android device or emulator

### Installation

1. Clone the repository
2. Install dependencies: `flutter pub get`
3. Run the app: `flutter run`

### Build for Production
```bash
flutter build apk --release
```

## 🎯 Key Features Implementation

### 1. Navigation System
- Bottom navigation with 4 main tabs
- Smooth tab transitions
- Proper back navigation handling

### 2. Error Handling
- Comprehensive try-catch blocks
- User-friendly error messages
- Retry mechanisms
- Offline fallbacks

### 3. Animations
- Entrance animations for all screens
- Loading state animations
- Button press feedback
- Smooth page transitions

### 4. Localization
- Konkani language support
- Hindi language support
- English fallback
- RTL text support

## 📱 Platform Support

### Android
- Minimum SDK: 21 (Android 5.0)
- Target SDK: 34 (Android 14)
- Permissions: Camera, Microphone, Storage

---

**Built with ❤️ for Goan Farmers**
