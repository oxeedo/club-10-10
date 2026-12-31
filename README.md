# Club 10:10

Club 10:10 is a mobile app for field submissions and attendance.

## Setup

1. Install the Flutter SDK and a platform toolchain (Android Studio or Xcode).
2. Install project dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:

   ```bash
   flutter run
   ```

The Club 10:10 API base URL is configured in `lib/config/config.dart`. The mobile
API routes are centralized in `lib/services/goep_api_service.dart`, with
authentication handled by `lib/services/auth_service.dart`.
