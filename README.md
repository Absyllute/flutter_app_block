# flutter_app_block

Block distracting apps with one `AppBlocker` API. On Android, the block screen is your own Flutter widget.

- Ready-made app picker, or build your own
- Ready-made block screen, or design your own
- Blocked apps are remembered by the plugin
- No network requests

## Contents

- [Platform support](#platform-support)
- [Install](#install)
- [Quick start](#quick-start)
- [Permissions](#permissions)
- [Choosing apps](#choosing-apps)
- [Blocking and unblocking](#blocking-and-unblocking)
- [Block screen](#block-screen)
- [API reference](#api-reference)
- [Privacy and Google Play](#privacy-and-google-play)
- [Known limits](#known-limits)
- [Troubleshooting](#troubleshooting)

## Platform support

|                              | Android | iOS            |
|------------------------------|---------|----------------|
| Permission check and request | Yes     | Yes (untested) |
| App picker and blocking      | Yes     | Not yet        |

Requires Android 7.0+ (API 24) or iOS 16.0+.

**iOS cannot block apps yet.** `block`, `unblock` and `openAppPicker` throw there, so check the platform before calling them. The iOS code has never been compiled or tested.

## Install

```sh
flutter pub add flutter_app_block material_ui
```

[`material_ui`](https://pub.dev/packages/material_ui) is Flutter's Material library as a package. The block screen uses it.

On Android you don't need to edit your manifest: the plugin declares its accessibility service itself.

## Quick start

This is a complete app. It asks for permission, lets the user pick apps and blocks them.

```dart
import 'package:flutter_app_block/flutter_app_block.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppBlocker.instance.setBlockerScreen(blockerMain);
  runApp(const MaterialApp(home: HomePage()));
}

// The block screen. It must be a top-level function with this pragma.
@pragma('vm:entry-point')
void blockerMain() => runBlockerScreen(
  (context, app, actions) => BlockerScaffold(app: app, actions: actions),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _chooseAndBlock(BuildContext context) async {
    final blocker = AppBlocker.instance;

    var permission = await blocker.checkPermission();
    if (!permission.isGranted) {
      // Opens Accessibility settings.
      permission = await blocker.requestPermission();
    }
    if (!permission.isGranted || !context.mounted) return;

    final selection = await blocker.openAppPicker(context);
    if (selection != null) await blocker.block(selection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => _chooseAndBlock(context),
              child: const Text('Block apps'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => AppBlocker.instance.unblock(),
              child: const Text('Unblock all'),
            ),
          ],
        ),
      ),
    );
  }
}
```

This quick start is for Android. See [Platform support](#platform-support) before running it on iOS.

## Permissions

```dart
final state = await AppBlocker.instance.checkPermission();

if (!state.isGranted) {
  print(state.missing); // for example [PermissionRequirement.accessibility]
}
```

`checkPermission` never prompts. `requestPermission` sends Android users to the Accessibility settings, where they turn on the service (named **App blocker**). Explain why before you send them there.

For sideloaded apps, newer Android versions may first require **Allow restricted settings** on the app's info page.

### Renaming the service

To show your own name in the settings, add this to your app's `android/app/src/main/res/values/strings.xml`:

```xml
<resources>
    <string name="flutter_app_block_service_label">My app blocker</string>
</resources>
```

You can override `flutter_app_block_service_description` the same way. Keep it accurate.

## Choosing apps

### Built-in picker

```dart
final selection = await AppBlocker.instance.openAppPicker(
  context,
  initialSelection: previousSelection, // optional: pre-ticked apps
  showSystemApps: false,
  labels: const AppPickerLabels(title: 'Apps to block'),
);
```

It returns `null` if the user cancels, and an empty selection if they tap Done with nothing ticked. It follows your app's theme. Use `AppPickerLabels` to translate its text.

### Sheet, screen or your own design

```dart
final selection = await AppBlocker.instance.openAppPicker(
  context,
  style: AppPickerStyle.screen, // or .sheet (default)
  builder: (context, picker) => AppPickerScaffold(
    picker: picker,
    itemBuilder: (context, app) => SwitchListTile(
      title: Text(app.name),
      value: picker.isSelected(app),
      onChanged: (_) => picker.toggle(app),
    ),
  ),
);
```

`builder` is optional and works with both styles. `AppPickerScaffold` also takes `appBar`, `body`, `backgroundColor`, `bottomNavigationBar` and `floatingActionButton`. In a custom `body`, use `picker.apps`, `isLoading`, `hasError`, `selectedCount`, `search()`, `done()` and `cancel()`.

Colours and fonts follow your `material_ui` theme.

### Restyling and replacing parts

Use `theme` to restyle the default picker and `builders` to replace parts of it.

```dart
final selection = await AppBlocker.instance.openAppPicker(
  context,
  builder: (context, picker) => AppPickerScaffold(
    picker: picker,
    theme: const AppPickerTheme(iconSize: 48),
    builders: AppPickerBuilders(
      searchBar: (context, controller, picker) => Padding(
        padding: const EdgeInsets.all(16),
        child: SearchBar(
          controller: controller, // filters the list as you type
          hintText: 'Find an app',
        ),
      ),
    ),
  ),
);
```

| Builder     | Replaces                           |
|-------------|------------------------------------|
| `header`    | The title area and selected count  |
| `searchBar` | The search box                     |
| `item`      | A row in the list                  |
| `appIcon`   | The icon in the default row        |
| `loading`   | The loading spinner                |
| `error`     | The message when apps fail to load |
| `empty`     | The message when nothing matches   |
| `footer`    | The Cancel and Done buttons        |

To change only the look of the search box, use `AppPickerTheme(searchDecoration: ...)`.

### Fully custom flow

```dart
final apps = await AppBlocker.instance.getInstalledApps();
// Show them, let the user choose, then:
final selection = AppSelection.fromPackageNames(chosenPackageNames);
```

Each `InstalledApp` has `name`, `packageName`, `icon` and `isSystemApp`. Your own app is never listed.

The list is cached. Pass `refresh: true` to see newly installed apps, or call `preloadInstalledApps(context: context)` after the first frame so the picker opens without waiting.

### Saving a selection

```dart
import 'dart:convert';

final text = jsonEncode(selection.toJson());

final restored = AppSelection.fromJson(
  jsonDecode(text) as Map<String, Object?>,
);
```

The plugin already remembers what is blocked. Save a selection yourself if you want to pre-tick the picker next time.

## Blocking and unblocking

```dart
final blocker = AppBlocker.instance;

await blocker.block(selection); // adds to the blocked list
await blocker.unblock(selection: selection); // removes just these
await blocker.unblock(); // removes everything
final on = await blocker.isBlocking(); // true if anything is blocked
```

`block` **adds** to the list. To replace the list with a new choice:

```dart
await blocker.unblock();
await blocker.block(selection);
```

By package name (Android only):

```dart
await blocker.blockPackages(['com.google.android.youtube']);
await blocker.unblockPackages(['com.google.android.youtube']);
final blocked = await blocker.getBlockedPackages();
```

There are no timers or schedules. Call `block` and `unblock` when your app needs to.

## Block screen

Register your screen in `main`, before calling `block`. If you don't, `block` uses the default screen.

The function must be top-level and marked `@pragma('vm:entry-point')`. It runs separately from your app, so it can't see your app's variables or state.

Use `material_ui` widgets inside it.

### Change the default screen

```dart
BlockerScaffold(
  app: app,
  actions: actions,
  title: 'Stay focused',
  message: '${app.name} can wait.',
  closeLabel: 'Back to home',
)
```

### Build your own

```dart
@pragma('vm:entry-point')
void blockerMain() => runBlockerScreen(
  (context, app, actions) => BlockerScaffold(
    app: app,
    actions: actions,
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlockedAppIcon(app, size: 96),
          Text('${app.name} is blocked.'),
          FilledButton(
            onPressed: actions.closeBlockedApp,
            child: const Text('Close'),
          ),
        ],
      ),
    ),
  ),
  theme: ThemeData(colorSchemeSeed: Colors.teal),
  darkTheme: ThemeData(
    colorSchemeSeed: Colors.teal,
    brightness: Brightness.dark,
  ),
);
```

### Actions

| Action              | What it does                            |
|---------------------|-----------------------------------------|
| `closeBlockedApp()` | Goes to the home screen                 |
| `openBlocker()`     | Opens your app                          |
| `removeOverlay()`   | Allows the app until the user leaves it |
| `stopBlocking()`    | Unblocks this app                       |

`stopBlocking` changes the blocked list, so a selection you saved may no longer match it.

## API reference

All methods are on `AppBlocker.instance`.

| Method                         | What it does                 | On iOS today          |
|--------------------------------|------------------------------|-----------------------|
| `checkPermission()`            | Reads the permission state   | Untested              |
| `requestPermission()`          | Asks the user for permission | Untested              |
| `openAppPicker(context)`       | Lets the user choose apps    | Throws                |
| `getInstalledApps()`           | Lists launchable apps        | Returns an empty list |
| `preloadInstalledApps()`       | Loads the app list early     | Does nothing useful   |
| `clearInstalledAppsCache()`    | Forgets the cached list      | Clears the cache      |
| `setBlockerScreen(entryPoint)` | Sets your block screen       | Ignored               |
| `block(selection)`             | Blocks more apps             | Throws                |
| `unblock({selection})`         | Unblocks some or all apps    | Throws                |
| `blockPackages(names)`         | Blocks by package name       | Throws                |
| `unblockPackages(names)`       | Unblocks by package name     | Throws                |
| `getBlockedPackages()`         | Lists blocked package names  | Returns an empty list |
| `isBlocking()`                 | Is anything blocked?         | Returns `false`       |

`ShieldConfig` is exported for future iOS support and has no effect yet.

## Privacy and Google Play

Android blocking uses an accessibility service to see which app is on screen. It does not read window content, and the plugin makes no network requests. The blocked list is stored on the device.

Google Play reviews accessibility use closely. If you publish there, you must complete the accessibility declaration and show a clear disclosure, and get the user's agreement, before opening the settings. Check Google's current policy. Approval is not guaranteed.

## Known limits

- Tested on one phone (Samsung Galaxy A35).
- Users can turn the service off, and force-stopping your app disables it.
- Some phones need your app's battery usage set to Unrestricted.
- Picture-in-picture windows are not blocked.
- The block screen sends a media pause, which may also pause other apps such as Spotify. Some game sounds may continue.
- Split screen is untested.

## Troubleshooting

**Nothing gets blocked.** Check `checkPermission()`. Reinstalling your app can turn the service off.

**The service is on but stopped working.** Turn it off and on again in Accessibility settings.

**Blocked apps send me to the home screen after an update.** Open your app once so the block screen is registered again.

**My own block screen doesn't show.** Call `setBlockerScreen` in `main`, and check the function is top-level with `@pragma('vm:entry-point')`.

**A new app is missing from the list.** Call `getInstalledApps(refresh: true)`.

## License

MIT. See [LICENCE](LICENSE).
