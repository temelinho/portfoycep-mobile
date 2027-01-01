/// Sizes from docs/05-ui-ux-guidelines.md, section 7.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

abstract final class AppRadius {
  static const control = 14.0;
  static const card = 18.0;
  static const sheet = 28.0;
}

abstract final class AppSizes {
  static const minTouchTarget = 48.0;
  static const button = 50.0;

  /// Lists and details do not grow wider than this on large screens.
  static const contentMaxWidth = 600.0;

  /// Forms are easier to read when they are narrower than lists.
  static const formMaxWidth = 480.0;

  /// From this width on, the menu is beside the page instead of below it.
  static const wideLayout = 600.0;
}
