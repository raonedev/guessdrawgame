import 'dart:ui';

/// Represents a single point in a drawing path,
/// including its position, color, and stroke width.
class DrawingPoint {
  final Offset position;
  final Color color;
  final double strokeWidth;

  /// Creates a [DrawingPoint] with the given [position], [color], and [strokeWidth].
  DrawingPoint(this.position, this.color, this.strokeWidth);
}