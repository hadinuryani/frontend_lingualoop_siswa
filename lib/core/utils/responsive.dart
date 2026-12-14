import 'package:material_ui/material_ui.dart';

/// Utilitas breakpoint dan pembatas lebar konten agar tampilan nyaman di HP maupun tablet.
class AppResponsive {
  AppResponsive._();

  static const double tabletBreakpoint = 600;
  static const double expandedBreakpoint = 840;
  static const double wideBreakpoint = 1100;

  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isTablet(BuildContext context) =>
      widthOf(context) >= tabletBreakpoint;

  static bool isExpanded(BuildContext context) =>
      widthOf(context) >= expandedBreakpoint;

  static double horizontalPadding(BuildContext context) {
    final double w = widthOf(context);
    if (w >= wideBreakpoint) return 32;
    if (w >= tabletBreakpoint) return 24;
    return 16;
  }

  static EdgeInsets pagePadding(
    BuildContext context, {
    double top = 16,
    double bottom = 104,
  }) {
    final double h = horizontalPadding(context);
    return EdgeInsets.fromLTRB(h, top, h, bottom);
  }

  /// Padding horizontal adaptif yang otomatis memusatkan ListView pada tablet/layar lebar.
  static EdgeInsets centeredPagePadding(
    BuildContext context, {
    double maxWidth = 840,
    double top = 16,
    double bottom = 104,
  }) {
    final double width = widthOf(context);
    final double minH = horizontalPadding(context);
    final double computed = (width - maxWidth) / 2;
    final double h = computed > minH ? computed : minH;
    return EdgeInsets.fromLTRB(h, top, h, bottom);
  }

  static int gridColumns(BuildContext context) {
    final double w = widthOf(context);
    if (w >= 960) return 3;
    if (w >= tabletBreakpoint) return 2;
    return 1;
  }

  /// Membatasi lebar konten di tablet/layar lebar agar tetap proporsional dan mudah dibaca.
  static Widget constrain({
    required Widget child,
    double maxWidth = 960,
  }) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
