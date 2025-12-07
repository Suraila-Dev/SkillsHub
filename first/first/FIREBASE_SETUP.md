# Firebase Setup Instructions

## Prerequisites
Before running this app, you need to set up Firebase for your project.

## Steps to Configure Firebase

### 1. Create a Firebase Project
1. Go to https://console.firebase.google.com/
2. Click "Add Project" or "Create a Project"
3. Enter project name: "SkillHub" (or your preferred name)
4. Follow the setup wizard

### 2. Enable Authentication
1. In Firebase Console, go to "Authentication"
2. Click "Get Started"
3. Enable "Email/Password" sign-in method
4. Click "Save"

### 3. Create Firestore Database
1. In Firebase Console, go to "Firestore Database"
2. Click "Create Database"
3. Select "Start in test mode" (for development)
4. Choose a location close to you
5. Click "Enable"

### 4. Create Storage Bucket
1. In Firebase Console, go to "Storage"
2. Click "Get Started"
3. Start in test mode
4. Click "Done"

### 5. Configure Android App
1. In Firebase Console, click the Android icon to add an Android app
2. Enter package name: `com.example.first` (or your package from android/app/build.gradle.kts)
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`
5. Follow remaining setup instructions

### 6. Configure iOS App (if needed)
1. In Firebase Console, click the iOS icon
2. Enter bundle ID from `ios/Runner.xcodeproj/project.pbxproj`
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`
5. Follow remaining setup instructions

### 7. Update Android Configuration

Add to `android/build.gradle.kts` (project level):
```kotlin
buildscript {
    dependencies {
        classpath("com.google.gms:google-services:4.4.0")
    }
}
```

Add to `android/app/build.gradle.kts`:
```kotlin
plugins {
    id("com.google.gms.google-services")
}
```

### 8. Firestore Security Rules (Development)
In Firebase Console > Firestore Database > Rules, use:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 9. Storage Security Rules (Development)
In Firebase Console > Storage > Rules, use:
```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## Running the App

1. Install dependencies:
   ```
   flutter pub get
   ```

2. Run the app:
   ```
   flutter run
   ```

## Troubleshooting

- If you get a Firebase initialization error, make sure you've placed the config files in the correct locations
- For Android, ensure `google-services.json` is in `android/app/`
- For iOS, ensure `GoogleService-Info.plist` is in `ios/Runner/`
- Make sure you've enabled Email/Password authentication in Firebase Console
- Check that Firestore and Storage are properly initialized

## Production Setup

Before deploying to production:
1. Update Firestore rules to properly restrict access
2. Update Storage rules to restrict file uploads
3. Enable additional security features
4. Set up proper indexes for queries
