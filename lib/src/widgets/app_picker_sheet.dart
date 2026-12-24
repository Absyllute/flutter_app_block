import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_picker_controller.dart';
import '../models/app_selection.dart';
import '../models/installed_app.dart';
import 'app_picker_host.dart';

String _defaultSelectedCount(int count) => '$count selected';

/// The texts used by [AppPickerSheet]. Change them to translate the picker.
class AppPickerLabels {
  const AppPickerLabels({
    this.title = 'Choose apps',
    this.selectedCount = _defaultSelectedCount,
    this.searchHint = 'Search apps',
    this.done = 'Done',
    this.cancel = 'Cancel',
    this.noResults = 'No apps found',
    this.loadFailed = 'Could not load apps',
  });

  final String title;

  /// Builds the line under the title, like "3 selected".
  final String Function(int count) selectedCount;

  final String searchHint;
  final String done;
  final String cancel;
  final String noResults;
  final String loadFailed;
}

/// Changes how the default parts of the picker look.
///
/// Anything you leave out keeps its default. To replace a part completely,
/// use [AppPickerBuilders].
class AppPickerTheme {
  const AppPickerTheme({
    this.titleStyle,
    this.countStyle,
    this.headerPadding = const EdgeInsets.fromLTRB(24, 0, 24, 12),
    this.searchDecoration,
    this.searchTextStyle,
    this.searchPadding = const EdgeInsets.fromLTRB(16, 0, 16, 8),
    this.listPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    this.itemPadding = const EdgeInsets.symmetric(vertical: 2),
    this.itemContentPadding = const EdgeInsets.symmetric(horizontal: 12),
    this.itemShape,
    this.itemTitleStyle,
    this.tileColor,
    this.selectedTileColor,
    this.checkboxColor,
    this.checkboxAffinity = ListTileControlAffinity.trailing,
    this.iconSize = 40,
    this.iconBorderRadius = const BorderRadius.all(Radius.circular(10)),
    this.cancelButtonStyle,
    this.doneButtonStyle,
    this.footerPadding = const EdgeInsets.fromLTRB(24, 8, 24, 16),
  });

  final TextStyle? titleStyle;
  final TextStyle? countStyle;
  final EdgeInsetsGeometry headerPadding;

  /// Replaces the look of the search box. The search icon, hint and clear
  /// button are still added unless you set your own.
  final InputDecoration? searchDecoration;
  final TextStyle? searchTextStyle;
  final EdgeInsetsGeometry searchPadding;

  final EdgeInsetsGeometry listPadding;
  final EdgeInsetsGeometry itemPadding;
  final EdgeInsetsGeometry itemContentPadding;
  final ShapeBorder? itemShape;
  final TextStyle? itemTitleStyle;
  final Color? tileColor;
  final Color? selectedTileColor;
  final Color? checkboxColor;
  final ListTileControlAffinity checkboxAffinity;

  final double iconSize;
  final BorderRadius iconBorderRadius;

  final ButtonStyle? cancelButtonStyle;
  final ButtonStyle? doneButtonStyle;
  final EdgeInsetsGeometry footerPadding;
}

/// Replaces parts of the picker with your own widgets.
class AppPickerBuilders {
  const AppPickerBuilders({
    this.header,
    this.searchBar,
    this.item,
    this.appIcon,
    this.loading,
    this.error,
    this.empty,
    this.footer,
  });

  /// Replaces the title and selected count.
  final Widget Function(BuildContext context, AppPickerController picker)?
  header;

  /// Replaces the search box. Give [controller] to your text field and the
  /// list filters as the user types. Call `controller.clear()` to reset it.
  final Widget Function(
    BuildContext context,
    TextEditingController controller,
    AppPickerController picker,
  )?
  searchBar;

  /// Replaces a row. Use `picker.isSelected(app)` and `picker.toggle(app)`.
  final Widget Function(
    BuildContext context,
    AppPickerController picker,
    InstalledApp app,
  )?
  item;

  /// Replaces the icon in the default row.
  final Widget Function(BuildContext context, InstalledApp app)? appIcon;

  final WidgetBuilder? loading;
  final WidgetBuilder? error;

  /// Shown when the search matches nothing.
  final WidgetBuilder? empty;

  /// Replaces the buttons. Call `picker.done` and `picker.cancel`.
  final Widget Function(BuildContext context, AppPickerController picker)?
  footer;
}

/// A ready-made app picker: a search box and a list of apps with checkboxes.
///
/// It follows the theme of your app, so it works in light and dark mode
/// without any setup. Use [theme] to restyle it and [builders] to replace
/// parts of it.
///
/// Open it with [AppPickerSheet.show]. It returns:
/// * an [AppSelection] when the user taps Done (empty if nothing was ticked),
/// * `null` when the user cancels or swipes the sheet away.
///
/// Prefer your own design? Skip this widget, build your list from
/// `AppBlocker.instance.getInstalledApps()` and create the result with
/// `AppSelection.fromPackageNames`.
class AppPickerSheet extends StatefulWidget {
  const AppPickerSheet({
    super.key,
    this.apps,
    this.appsFuture,
    this.initialSelection,
    this.labels = const AppPickerLabels(),
    this.theme = const AppPickerTheme(),
    this.builders = const AppPickerBuilders(),
  }) : assert(apps != null || appsFuture != null, 'Give apps or appsFuture.');

  /// Apps you already have. They show immediately.
  final List<InstalledApp>? apps;

  /// Apps that are still loading. They replace [apps] when they arrive.
  final Future<List<InstalledApp>>? appsFuture;

  /// Apps that start out ticked.
  final AppSelection? initialSelection;

  final AppPickerLabels labels;
  final AppPickerTheme theme;
  final AppPickerBuilders builders;

  /// Shows the picker in a bottom sheet and waits for the result.
  /// Pass [apps], [appsFuture], or both.
  static Future<AppSelection?> show(
    BuildContext context, {
    List<InstalledApp>? apps,
    Future<List<InstalledApp>>? appsFuture,
    AppSelection? initialSelection,
    AppPickerLabels labels = const AppPickerLabels(),
    AppPickerTheme theme = const AppPickerTheme(),
    AppPickerBuilders builders = const AppPickerBuilders(),
    double heightFactor = 0.9,
    Color? backgroundColor,
    ShapeBorder? shape,
    bool showDragHandle = true,
  }) {
    // If loading fails before the sheet is built, don't report it as an
    // unhandled error. The sheet still receives it and shows a message.
    appsFuture?.ignore();

    return showModalBottomSheet<AppSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: showDragHandle,
      backgroundColor: backgroundColor,
      shape: shape,
      // Keeps the content inside a custom shape.
      clipBehavior: shape == null ? null : Clip.antiAlias,
      builder: (sheetContext) => Padding(
        // Lifts the sheet above the keyboard while the user is searching.
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: heightFactor,
          child: AppPickerSheet(
            apps: apps,
            appsFuture: appsFuture,
            initialSelection: initialSelection,
            labels: labels,
            theme: theme,
            builders: builders,
          ),
        ),
      ),
    );
  }

  @override
  State<AppPickerSheet> createState() => _AppPickerSheetState();
}

class _AppPickerSheetState extends State<AppPickerSheet> {
  @override
  Widget build(BuildContext context) {
    return AppPickerHost(
      apps: widget.apps,
      appsFuture: widget.appsFuture,
      initialSelection: widget.initialSelection,
      labels: widget.labels,
      builder: (context, picker) => AppPickerContent(
        picker: picker,
        theme: widget.theme,
        builders: widget.builders,
      ),
    );
  }
}

/// The default picker layout: title, search, list and buttons.
class AppPickerContent extends StatefulWidget {
  const AppPickerContent({
    super.key,
    required this.picker,
    this.showTitle = true,
    this.itemBuilder,
    this.theme = const AppPickerTheme(),
    this.builders = const AppPickerBuilders(),
  });

  final AppPickerController picker;
  final bool showTitle;

  /// Replaces a row. Takes priority over [AppPickerBuilders.item].
  final Widget Function(BuildContext context, InstalledApp app)? itemBuilder;

  final AppPickerTheme theme;
  final AppPickerBuilders builders;

  @override
  State<AppPickerContent> createState() => _AppPickerContentState();
}

class _AppPickerContentState extends State<AppPickerContent> {
  late final _searchController = TextEditingController(
    text: widget.picker.query,
  );

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    // The listener also fires when only the cursor moves.
    final text = _searchController.text;
    if (text != widget.picker.query) widget.picker.search(text);
  }

  @override
  Widget build(BuildContext context) {
    final picker = widget.picker;
    final builders = widget.builders;

    return Column(
      children: [
        builders.header?.call(context, picker) ?? _buildHeader(context),
        builders.searchBar?.call(context, _searchController, picker) ??
            _buildSearchBar(context),
        Expanded(child: _buildList(context)),
        builders.footer?.call(context, picker) ?? _buildFooter(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.theme;
    final picker = widget.picker;
    final labels = picker.labels;

    return Padding(
      padding: style.headerPadding,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showTitle) ...[
              Text(
                labels.title,
                style: style.titleStyle ?? theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 2),
            ],
            Text(
              labels.selectedCount(picker.selectedCount),
              style:
                  style.countStyle ??
                  theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final picker = widget.picker;
    final style = widget.theme;

    final decoration =
        style.searchDecoration ??
        InputDecoration(
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
        );

    final clearButton = picker.query.isEmpty
        ? null
        : IconButton(
            icon: const Icon(Icons.close),
            onPressed: _searchController.clear,
          );

    return Padding(
      padding: style.searchPadding,
      child: TextField(
        controller: _searchController,
        textInputAction: TextInputAction.search,
        style: style.searchTextStyle,
        decoration: decoration.copyWith(
          hintText: decoration.hint == null
              ? decoration.hintText ?? picker.labels.searchHint
              : null,
          prefixIcon: decoration.prefixIcon ?? const Icon(Icons.search),
          suffixIcon: decoration.suffixIcon ?? clearButton,
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final picker = widget.picker;
    final builders = widget.builders;
    final labels = picker.labels;

    if (picker.hasError) {
      return builders.error?.call(context) ??
          _EmptyState(icon: Icons.error_outline, text: labels.loadFailed);
    }
    if (picker.isLoading) {
      return builders.loading?.call(context) ??
          const Center(child: CircularProgressIndicator());
    }

    final visible = picker.apps;
    if (visible.isEmpty) {
      return builders.empty?.call(context) ??
          _EmptyState(text: labels.noResults);
    }

    return ListView.builder(
      padding: widget.theme.listPadding,
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final app = visible[index];
        return widget.itemBuilder?.call(context, app) ??
            builders.item?.call(context, picker, app) ??
            _buildRow(context, app);
      },
    );
  }

  Widget _buildRow(BuildContext context, InstalledApp app) {
    final scheme = Theme.of(context).colorScheme;
    final picker = widget.picker;
    final style = widget.theme;
    final ticked = picker.isSelected(app);

    return Padding(
      padding: style.itemPadding,
      child: CheckboxListTile(
        value: ticked,
        onChanged: (_) => picker.toggle(app),
        activeColor: style.checkboxColor,
        controlAffinity: style.checkboxAffinity,
        shape:
            style.itemShape ??
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: ticked
            ? style.selectedTileColor ??
                  scheme.secondaryContainer.withValues(alpha: 0.6)
            : style.tileColor,
        contentPadding: style.itemContentPadding,
        secondary:
            widget.builders.appIcon?.call(context, app) ??
            _AppIcon(
              icon: app.icon,
              size: style.iconSize,
              borderRadius: style.iconBorderRadius,
            ),
        title: Text(
          app.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.itemTitleStyle,
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final picker = widget.picker;
    final style = widget.theme;
    final labels = picker.labels;

    return SafeArea(
      top: false,
      child: Padding(
        padding: style.footerPadding,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: style.cancelButtonStyle,
                onPressed: picker.cancel,
                child: Text(labels.cancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                style: style.doneButtonStyle,
                onPressed: picker.done,
                child: Text(labels.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An app icon with rounded corners, or a plain placeholder.
class _AppIcon extends StatelessWidget {
  const _AppIcon({
    required this.icon,
    required this.size,
    required this.borderRadius,
  });

  final Uint8List? icon;
  final double size;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = icon;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.square(
        dimension: size,
        child: bytes == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.apps, color: scheme.onSurfaceVariant),
              )
            : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text, this.icon = Icons.search_off});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: color),
          const SizedBox(height: 12),
          Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: color)),
        ],
      ),
    );
  }
}
