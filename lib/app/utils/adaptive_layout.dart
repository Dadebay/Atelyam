import 'package:flutter/material.dart';

/// Widths are based on the space a page actually receives, including iPad
/// Split View, rather than on the device's physical screen size.
abstract final class AdaptiveLayout {
  static const double tabletBreakpoint = 700;
  static const double maxContentWidth = 1120;

  static bool isTablet(double availableWidth) =>
      availableWidth >= tabletBreakpoint;

  static int gridColumns(
    double availableWidth, {
    double horizontalPadding = 32,
    double spacing = 12,
    double minTileWidth = 210,
    int maxColumns = 5,
  }) {
    final contentWidth =
        (availableWidth - horizontalPadding).clamp(0.0, double.infinity);
    return ((contentWidth + spacing) / (minTileWidth + spacing))
        .floor()
        .clamp(2, maxColumns);
  }

  static Widget centeredContent({
    required Widget child,
    double maxWidth = maxContentWidth,
  }) =>
      Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
