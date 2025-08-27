AdoLED
A Flutter-based kiosk mode video player application that displays advertisements fetched from a Strapi CMS API.

Features
Kiosk Mode: Fullscreen immersive experience with hidden system UI
Auto-play: Continuously cycles through video advertisements
API Integration: Fetches ads from Strapi CMS with populated advertiser and file data
Error Handling: Robust error handling with automatic retry mechanisms
Auto Refresh: Periodically refreshes ad content every 30 minutes
Landscape Orientation: Optimized for landscape display
Network Video Streaming: Plays videos directly from Strapi file URLs
Installation
Prerequisites
Flutter SDK (>=3.1.0)
Android SDK for Android deployment
A running Strapi CMS instance with media content
Setup
Clone or create the project:
bash
flutter create ad_kiosk_player
cd ad_kiosk_player
Replace the default files with the provided code files
Update dependencies:
bash
flutter pub get
Configure your Strapi API URL: Edit lib/services/api_service.dart and update the baseUrl:
dart
static const String baseUrl = 'http://your-strapi-server:1337';
Build and run:
bash
# For Android
flutter build apk --release

# Or run in debug mode
flutter run
API Requirements
Your Strapi CMS should have the following content structure:

Media Collection Type
title (Text)
duration (Number)
advertiser (Relation to Advertiser)
file (Media - video files)
Advertiser Collection Type
name (Text)
email (Email)
company (Text, optional)
phone (Text, optional)
The app expects the API endpoint to return populated advertiser and file data:

GET /api/medias?populate[advertiser]=true&populate[file]=true
Configuration
Kiosk Mode Settings
The app is configured for kiosk mode with:

Immersive fullscreen display
Hidden system navigation
Disabled back button
Screen always on
Landscape orientation lock
Timing Settings
You can modify these constants in kiosk_player_screen.dart:

dart
// Refresh ads every 30 minutes
static const Duration _refreshInterval = Duration(minutes: 30);

// Retry failed requests after 5 minutes  
static const Duration _retryInterval = Duration(minutes: 5);
Video Player Features
Automatic playback of video queue
Seamless transitions between videos
Error recovery and skip to next video on playback issues
Network video streaming support
Aspect ratio preservation
Optional ad information overlay
Project Structure
lib/
├── main.dart                    # App entry point and kiosk setup
├── models/
│   └── ad_models.dart          # Data models for API response
├── services/
│   └── api_service.dart        # API calls and playlist management
└── screens/
    └── kiosk_player_screen.dart # Main video player widget

android/
└── app/src/main/
    ├── AndroidManifest.xml     # Android permissions and config
    └── kotlin/.../MainActivity.kt # Android kiosk mode setup
Kiosk Mode Deployment
Android Kiosk Setup
For production kiosk deployment:

Enable Developer Options on the Android device
Install the APK as a system app if possible
Set as Default Launcher (optional)
Configure Device Admin policies to prevent user interaction
Use Android Enterprise or Kiosk Mode solutions for enterprise deployment
Device Configuration
Recommended Android settings for kiosk mode:

Disable notifications
Hide status bar
Prevent access to settings
Auto-start app on boot
Disable sleep/screen timeout
Lock orientation to landscape
Testing
Development Testing
During development, you can:

Tap to pause/resume video
Double-tap to skip to next video
View ad information overlay (can be disabled)
API Testing
Test your Strapi API endpoint manually:

bash
curl "http://localhost:1337/api/medias?populate[advertiser]=true&populate[file]=true"
Troubleshooting
Common Issues
"Failed to load ads"
Check if Strapi server is running
Verify API endpoint URL
Check network connectivity
Ensure media files exist and are accessible
Videos not playing
Verify video file formats (MP4 recommended)
Check file permissions in Strapi
Ensure network can access media URLs
Check Android media codec support
App not in fullscreen
Verify AndroidManifest.xml permissions
Check MainActivity.kt implementation
Test on physical device (emulator may not support all kiosk features)
Network Configuration
For local development with localhost:

Use actual IP address instead of localhost for device testing
Ensure usesCleartextTraffic="true" in AndroidManifest.xml
Configure firewall to allow connections
Customization
Styling
Modify the overlay and UI elements in kiosk_player_screen.dart:

dart
// Remove ad info overlay for cleaner kiosk mode
// Comment out or remove the Positioned widget with ad info
Video Controls
The app is designed for hands-off operation, but you can modify:

Playback controls
Skip functionality
Manual refresh options
Admin interface
Error Handling
Customize retry logic and error messages in the API service and player screen.

Performance Optimization
Videos are streamed directly from network URLs
Old video controllers are properly disposed
Memory usage is managed through proper lifecycle handling
Background/foreground state management prevents resource waste
Security Considerations
API endpoints should be secured in production
Consider authentication tokens for Strapi API
Validate video content and sources
Implement proper HTTPS in production
License
This project is provided as-is for educational and commercial use.

Support
For issues related to:

Flutter setup: Check Flutter documentation
Strapi configuration: Check Strapi documentation
Android kiosk mode: Check Android Enterprise documentation
