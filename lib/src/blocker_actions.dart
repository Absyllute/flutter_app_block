/// What the buttons on a block screen can do.
abstract interface class BlockerActions {
  /// Leaves the blocked app and goes to the home screen.
  Future<void> closeBlockedApp();

  /// Opens your app, the one doing the blocking.
  Future<void> openBlocker();

  /// Removes the cover, until the user leaves the blocked app.
  Future<void> removeOverlay();

  /// Unblocks this app.
  Future<void> stopBlocking();
}
