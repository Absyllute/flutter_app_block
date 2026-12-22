# flutter_app_block

Block distracting apps with one `AppBlocker` API. On Android, the block screen is your own Flutter widget.

## Platform support

|                              | Android | iOS            |
|------------------------------|---------|----------------|
| Permission check and request | Yes     | Yes (untested) |
| App picker and blocking      | Yes     | Not yet        |

Android 7.0+ (API 24). iOS 16.0+. On iOS, `block`, `unblock` and `openAppPicker` currently throw, so check the platform before calling them. iOS code is untested.

## Usage

```dart
import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppBlocker.instance.setBlockerScreen(blockerMain); // optional, call before block
  runApp(const MyApp());
}

// Must be a top-level function: it runs separately from your app.
@pragma('vm:entry-point')
void blockerMain() => runBlockerScreen(
  (context, app, actions) => BlockerScaffold(app: app, actions: actions),
);
```

Then, from your UI:

```dart
final blocker = AppBlocker.instance;

final permission = await blocker.checkPermission();
if (!permission.isGranted) {
  await blocker.requestPermission(); // opens Accessibility settings
  return;
}

final selection = await blocker.openAppPicker(context);
if (selection != null) await blocker.block(selection); // adds to the blocked list

final on = await blocker.isBlocking();
await blocker.unblock(); // unblocks everything
```

Save a selection with `toJson` and restore it with `AppSelection.fromJson`. To build your own picker, use `getInstalledApps()`; pass `showSystemApps: true` for system apps and `refresh: true` to see newly installed ones.

## Block screen

`runBlockerScreen` gives you the blocked `app` (`name`, `packageName`, `icon`) and `actions`:

- `closeBlockedApp()`: goes to the home screen
- `openBlocker()`: opens your app
- `removeOverlay()`: allows the app until another app opens
- `stopBlocking()`: unblocks this app

Use `material_ui` widgets inside the block screen. The plugin has no timers or schedules; call `block` and `unblock` when you need to.

## Accessibility and privacy

Android blocking uses an accessibility service to see which app is on screen. It does not read window content, and the plugin makes no network requests. The blocked list is stored on the device.

If you publish on Google Play, you must complete the accessibility declaration and show your users a clear disclosure before sending them to settings.

For sideloaded apps, newer Android versions may require "Allow restricted settings" on the app's info page first.

## Known limits

- Tested on one phone (Samsung Galaxy A35).
- Users can turn the service off, and force-stopping the app disables it.
- Some phones need battery usage set to Unrestricted.
- Picture-in-picture windows are not blocked.
- The block screen sends a media pause, which may also pause other apps such as Spotify.
- After updating your app, open it once so the block screen is registered again.
