# Flutter Local Notifications - Professional Setup Guide

## Overview
This is a production-ready Flutter local notifications implementation with support for Android, iOS, Linux, Windows, and macOS platforms.

## Features
✅ Cross-platform notification support
✅ Immediate and scheduled notifications
✅ Payload handling for deep linking
✅ Background notification handling
✅ Error handling and logging
✅ Notification cancellation
✅ Pending notifications count
✅ Professional code structure
✅ Type-safe implementation

## Installation Steps

### 1. Add Dependencies
```bash
flutter pub add flutter_local_notifications
flutter pub add timezone
```

Or manually add to `pubspec.yaml`:
```yaml
dependencies:
  flutter_local_notifications: ^17.0.0
  timezone: ^0.9.0
```

### 2. Android Configuration

Edit `android/app/build.gradle`:
```gradle
android {
    compileSdkVersion 34  // Use latest SDK version
    
    defaultConfig {
        minSdkVersion 21  // Minimum SDK 21 for notifications
    }
}
```

Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    
    <application>
        <!-- Your activities here -->
    </application>
</manifest>
```

For Android 13+, request notification permission in your app:
```dart
// Request permission before showing notifications
if (Platform.isAndroid) {
  final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  
  await androidImplementation?.requestNotificationsPermission();
}
```

### 3. iOS Configuration

Edit `ios/Podfile`:
```ruby
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    end
  end
end
```

### 4. Linux Configuration

Ensure `libnotify` is installed:
```bash
# Ubuntu/Debian
sudo apt-get install libnotify-dev

# Fedora
sudo dnf install libnotify-devel

# Arch
sudo pacman -S libnotify
```

### 5. macOS Configuration

No additional setup required. Notifications work out of the box on macOS 10.14+.

### 6. Windows Configuration

No additional setup required. Windows 10+ is supported.

## Usage Examples

### Basic Notification
```dart
await NotificationService.showNotification(
  id: 1,
  title: 'Hello',
  body: 'This is a notification',
  payload: 'custom_payload',
);
```

### Notification with Delay
```dart
await NotificationService.showNotification(
  id: 2,
  title: 'Reminder',
  body: 'Your reminder message',
  payload: 'reminder_action',
  delay: Duration(seconds: 5),
);
```

### Scheduled Notification (with timezone support)
```dart
// First import timezone package
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;

// Initialize timezone on app startup
void initializeTimezone() {
  tzdata.initializeTimeZones();
}

// Schedule notification
await NotificationService.showScheduledNotification(
  id: 3,
  title: 'Scheduled Alert',
  body: 'This appears at a specific time',
  delay: Duration(minutes: 5),
  payload: 'scheduled_action',
);
```

### Cancel Notifications
```dart
// Cancel specific notification
await NotificationService.cancelNotification(1);

// Cancel all notifications
await NotificationService.cancelAllNotifications();

// Get pending notifications count
int count = await NotificationService.getPendingNotificationsCount();
print('Pending notifications: $count');
```

## Handling Notification Responses

### Foreground Response (App is open)
The notification response is automatically handled by the `_handleNotificationResponse` method in `NotificationService`. You can customize this to navigate or perform actions:

```dart
static void _handleNotificationResponse(
    NotificationResponse notificationResponse) {
  final String? payload = notificationResponse.payload;
  
  if (payload == 'chat') {
    // Navigate to chat screen
    navigatorKey.currentState?.pushNamed('/chat');
  } else if (payload == 'order') {
    // Navigate to orders screen
    navigatorKey.currentState?.pushNamed('/orders');
  }
}
```

### Background Response (App is terminated or backgrounded)
The `_handleBackgroundNotificationResponse` method handles notifications when the app is not in foreground. Note: This must be a top-level function and marked with `@pragma('vm:entry-point')`.

## Permissions

### Android
- `POST_NOTIFICATIONS` (Android 13+) - Required to show notifications
- Automatically added to AndroidManifest.xml by the package

### iOS
- Notifications permission is requested when initializing the service
- User must approve in system settings

### Linux, macOS, Windows
- No special permissions required

## Best Practices

1. **Always initialize first**: Call `NotificationService.init()` in `main()` before `runApp()`
2. **Error handling**: Wrap notification calls in try-catch blocks
3. **Unique IDs**: Use unique notification IDs to manage multiple notifications
4. **Payload size**: Keep payloads small (under 100KB)
5. **User permissions**: Request necessary permissions before showing notifications
6. **Testing**: Test on all target platforms during development

## Common Issues & Solutions

### Issue: "Too many positional arguments" error
**Solution**: Ensure you're using the latest version of `flutter_local_notifications` and have initialized the service correctly for your platform.

### Issue: Notifications not appearing on Android
**Solution**: 
- Check that `minSdkVersion` is at least 21
- Verify notification permission is granted
- Ensure app is installed (not just run in emulator)

### Issue: iOS notifications not working
**Solution**:
- Check iOS deployment target is 12.0 or higher
- Verify notification permissions in iOS settings
- Test on actual device (simulator may have limitations)

### Issue: Linux notifications not showing
**Solution**:
- Install `libnotify-dev` package
- Check that `dbus` service is running
- Verify desktop notification settings are enabled

## File Structure
```
lib/
├── main.dart                    # App entry point
├── notification_service.dart    # Notification service
└── home_screen.dart            # Example usage screen

android/app/
├── build.gradle                 # Android build config
└── src/main/AndroidManifest.xml # Android permissions

ios/
└── Podfile                       # iOS dependencies

pubspec.yaml                      # Flutter dependencies
```

## Support Matrix
| Platform | Status | Min Version |
|----------|--------|-------------|
| Android  | ✅     | 5.0 (API 21) |
| iOS      | ✅     | 12.0        |
| Linux    | ✅     | Any         |
| macOS    | ✅     | 10.14       |
| Windows  | ✅     | 10          |

## Additional Resources
- [flutter_local_notifications documentation](https://pub.dev/packages/flutter_local_notifications)
- [timezone package](https://pub.dev/packages/timezone)
- [Android notification documentation](https://developer.android.com/design/platform-guidelines/notifications)
- [iOS UserNotifications framework](https://developer.apple.com/documentation/usernotifications)

## License
MIT License - Feel free to use in your projects

## Author
Professional Flutter Development Team
