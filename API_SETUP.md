# Google Maps API Setup Guide

## 🚀 Quick Setup

1. **Copy the environment file:**
   ```bash
   cp .env.example .env
   ```

2. **Get your Google Maps API Key:**
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create a new project or select existing one
   - Enable the Google Maps APIs (see list below)
   - Create credentials → API Key

3. **Update the .env file:**
   ```
   GOOGLE_MAPS_API_KEY=your_actual_api_key_here
   ```

4. **Install dependencies:**
   ```bash
   flutter pub get
   ```

5. **Run the app:**
   ```bash
   flutter run
   ```

## 📋 Required Google Maps APIs

Enable these APIs in your Google Cloud Console:

### Core Maps APIs:
- ✅ **Maps SDK for Android** - For Android app integration
- ✅ **Maps SDK for iOS** - For iOS app integration

### Feature APIs:
- ✅ **Places API** - For place search and autocomplete
- ✅ **Directions API** - For route calculation
- ✅ **Distance Matrix API** - For travel time/distance
- ✅ **Geocoding API** - For address ⟷ coordinates conversion
- ✅ **Roads API** - For snapping GPS points to roads
- ✅ **Elevation API** - For altitude data
- ✅ **Time Zone API** - For timezone information

## 🔐 Security Notes

- ✅ API key is stored in `.env` file (not committed to git)
- ✅ `.env` file is in `.gitignore` 
- ✅ Build process injects key into Android/iOS during compilation
- ✅ Example file (`.env.example`) provided for team sharing

## 🛠️ How It Works

### Flutter App (`lib/services/google_maps_service.dart`):
```dart
static String get _apiKey => dotenv.env['GOOGLE_MAPS_API_KEY'] ?? '';
```

### Android (`android/app/src/main/AndroidManifest.xml`):
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="${GOOGLE_MAPS_API_KEY}" />
```

### iOS (`ios/Runner/Info.plist`):
```xml
<key>GoogleMapsAPIKey</key>
<string>$(GOOGLE_MAPS_API_KEY)</string>
```

The build system automatically injects your API key from the `.env` file into all necessary locations during compilation.