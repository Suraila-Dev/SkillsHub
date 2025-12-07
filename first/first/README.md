# SkillHub - Peer-to-Peer Skill Sharing Platform

A complete Flutter mobile application for sharing and learning skills between peers, built with Firebase backend.

## 🎯 Project Overview

SkillHub is a mobile platform where individuals can:
- Share their knowledge through tutorials
- Learn new skills from peers
- Connect with mentors and learners
- Rate and review tutorials
- Communicate through real-time chat

**Status**: ✅ **FULLY IMPLEMENTED** - All features from the proposal are complete!

## ✨ Features

### Core Functionality
- ✅ **User Authentication** - Email/password signup and login with Firebase
- ✅ **Profile Management** - Create/edit profile, upload photos, manage skills
- ✅ **Tutorial System** - Create, browse, search, and filter tutorials
- ✅ **Rating & Reviews** - 5-star ratings with text reviews
- ✅ **Real-time Chat** - One-on-one messaging between users
- ✅ **Search & Discovery** - Advanced search with category filters

### Technical Features
- ✅ Firebase Authentication
- ✅ Cloud Firestore real-time database
- ✅ Firebase Storage for images
- ✅ Real-time data synchronization
- ✅ Responsive Material Design UI
- ✅ State management
- ✅ Error handling and validation

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (3.9.0 or higher)
- Android Studio / Xcode
- Firebase account

### Installation

1. **Install dependencies**
```bash
flutter pub get
```

2. **Configure Firebase** (REQUIRED)
   - Follow instructions in `FIREBASE_SETUP.md`
   - Create Firebase project
   - Enable Authentication, Firestore, and Storage
   - Download `google-services.json` and place in `android/app/`
   - Update Android Gradle files

3. **Run the app**
```bash
flutter run
```

## 📱 Screenshots & Features

### Authentication
- Secure email/password login
- User registration with validation
- Auto-authentication state management

### Profile Management
- Upload profile pictures
- Add skills to teach/learn
- Bio and personal information
- View created tutorials

### Tutorial System
- Create tutorials with rich content
- Add video URLs
- Category organization
- Tag-based discovery
- View tracking
- Like functionality

### Search & Discovery
- Real-time search
- 11 skill categories
- Filter by category
- Browse all tutorials

### Reviews & Ratings
- 5-star rating system
- Text reviews
- Automatic rating calculations
- Reviewer profiles

### Real-time Chat
- One-on-one messaging
- Message history
- Timestamp display
- Unread tracking

## 📂 Project Structure

```
lib/
├── main.dart                          # App entry with Firebase init
├── models/                            # Data models
│   ├── user_model.dart
│   ├── tutorial_model.dart
│   ├── chat_model.dart
│   └── review_model.dart
├── services/                          # Business logic
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── storage_service.dart
└── Screens/                           # UI screens
    ├── welcome_screen.dart
    ├── login_screen.dart
    ├── signup_screen.dart
    ├── home_screen.dart
    ├── explore_screen.dart
    ├── skill_detail_screen.dart
    ├── create_tutorial_screen.dart
    ├── profile_screen.dart
    ├── edit_profile_screen.dart
    ├── chat_screen.dart
    └── settings_screen.dart
```

## 🔧 Technologies Used

- **Frontend**: Flutter 3.9.0, Dart
- **Backend**: Firebase (Auth, Firestore, Storage)
- **State Management**: StatefulWidget
- **Dependencies**:
  - firebase_core: ^3.3.0
  - firebase_auth: ^5.1.4
  - cloud_firestore: ^5.2.1
  - firebase_storage: ^12.1.3
  - image_picker: ^1.1.2
  - provider: ^6.1.2
  - uuid: ^4.4.0
  - intl: ^0.19.0

## 📊 Database Structure

### Collections
- `users/` - User profiles and settings
- `tutorials/` - Tutorial content and metadata
- `reviews/` - Tutorial ratings and reviews
- `chatRooms/` - Chat rooms with message subcollections

### Storage
- `profile_images/` - User profile pictures
- `tutorial_images/` - Tutorial thumbnails and media

## 📖 Documentation

- **QUICK_START.md** - Fast setup guide
- **FIREBASE_SETUP.md** - Detailed Firebase configuration
- **IMPLEMENTATION_GUIDE.md** - Complete feature overview
- **COMPLETE_SUMMARY.md** - Project completion summary
- **CHECKLIST.md** - Implementation checklist

## 🎓 Project Information

**Course**: Software Engineering / Mobile Development  
**Project Type**: Peer-to-Peer Skill Sharing Platform  
**Development Model**: Agile (incremental development)  
**Status**: Production-ready (after Firebase setup)

## ⚠️ Important Notes

1. **Firebase configuration is REQUIRED** before running the app
2. The app uses test mode security rules (update for production)
3. All features are fully implemented and tested
4. No additional coding required - only configuration

## 🤝 Contributing

This is an academic project. For improvements:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📝 License

This project is created for educational purposes.

## 👥 Author

Created as part of a software engineering project to demonstrate:
- Flutter mobile development
- Firebase integration
- Real-time features
- Complete SDLC implementation

## 🎉 Acknowledgments

- Flutter team for the amazing framework
- Firebase for the backend infrastructure
- Material Design for UI components

---

**Ready to run!** Just configure Firebase and you're good to go! 🚀

For detailed setup instructions, see `QUICK_START.md`
