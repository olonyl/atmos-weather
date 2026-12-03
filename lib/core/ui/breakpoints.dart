/// Layout widths shared by every screen so mobile and desktop switch together.
abstract final class Breakpoints {
  /// Below this width the layout is a single, tighter column.
  static const double compact = 600;

  /// From this width on, panels sit side by side.
  static const double wide = 840;
}
