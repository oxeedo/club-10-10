# Edmys Instructor App

Edmys is a premium mobile application designed for instructors to manage their courses, students, earnings, and engagement on the Edmys LMS platform.

## 🚀 Getting Started

Follow these steps to set up and run the Edmys app on your local machine.

### 1. Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.0 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / Xcode (for mobile emulators)
- A running instance of the EduEx Backend

### 2. Installation

Clone the repository and install dependencies:

```bash
flutter pub get
```

### 3. Configuration

#### **Base URL Setup**
Open `lib/config/config.dart` and update the `baseUrl` to point to your backend API:

```dart
// lib/config/config.dart
static const String baseUrl = 'https://your-api-domain.com';
```

#### **Payment Gateway Setup**
Payment gateways are primarily configured on the **EduEx Backend**. Ensure your API keys for Stripe, PayPal, or Razorpay are correctly set in the backend `.env` file and admin settings. The app will automatically use the enabled gateways for instructor withdrawals and earnings management.

### 4. Customization

#### **Change Package Name / Bundle ID**
To change the package name for Android and the Bundle ID for iOS, follow these steps:

**Android:**
1. Update `applicationId` in `android/app/build.gradle`.
2. Update the package name in `AndroidManifest.xml` (main, debug, and profile).
3. Rename the directory structure in `android/app/src/main/kotlin/` to match your new package name.

**iOS:**
1. Open `ios/Runner.xcworkspace` in Xcode.
2. Go to the **General** tab of the Runner target.
3. Update the **Bundle Identifier**.

#### **Change App Icon**
The project uses `flutter_launcher_icons`. To change the icon:
1. Replace `assets/img/icon.png` with your new icon.
2. Run the following command:
   ```bash
   flutter pub run flutter_launcher_icons
   ```

### 5. Running the Project

To run the app on a connected device or emulator:

```bash
flutter run
```

---
