import 'dart:developer';
// import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../data/models/drawing_point_model.dart';

/// [ChangeNotifier] that manages the state of the drawing application,
/// including the current pen color, pen width, and all drawn paths.
class DrawingProvider extends ChangeNotifier {
  // final _db = FirebaseDatabase.instance.ref();

  Color _currentPenColor = Colors.black;
  double _currentPenWidth = 5.0;
  final List<DrawingPath> _allPaths = [];
  DrawingPath? _currentPath; // Path currently being drawn

  /// The currently selected pen color.
  Color get currentPenColor => _currentPenColor;

  /// The currently selected pen width.
  double get currentPenWidth => _currentPenWidth;

  /// An unmodifiable list of all completed drawing paths on the canvas.
  List<DrawingPath> get allPaths => List.unmodifiable(_allPaths);

  /// The path currently being drawn. Can be null if no drawing is in progress.
  DrawingPath? get currentPath => _currentPath;

  /// Sets the new pen color and notifies listeners.
  void setCurrentPenColor(Color color) {
    if (_currentPenColor != color) {
      _currentPenColor = color;
      notifyListeners();
    }
  }

  /// Sets the new pen width and notifies listeners.
  void setCurrentPenWidth(double width) {
    if (_currentPenWidth != width) {
      _currentPenWidth = width;
      notifyListeners();
    }
  }

  /// Starts a new drawing path at the given [position].
  ///
  /// Initializes [_currentPath] with the first point using the current
  /// pen color and width, and notifies listeners to update the canvas.
  void startNewPath(Offset position) {
    _currentPath = DrawingPath([
      DrawingPoint(position, _currentPenColor, _currentPenWidth),
    ]);
    notifyListeners();
  }

  /// Adds a new point to the [currentPath] at the given [position].
  ///
  /// If a path is currently being drawn, adds a new [DrawingPoint] to it
  /// using the current pen color and width, and notifies listeners.
  void addPointToCurrentPath(Offset position) {
    if (_currentPath != null) {
      _currentPath!.points.add(
        DrawingPoint(position, _currentPenColor, _currentPenWidth),
      );
      notifyListeners();
    }
  }

  /// Ends the current drawing path and adds it to the list of completed paths.
  ///
  /// Clears [_currentPath] for the next drawing action and notifies listeners.
  void endCurrentPath() {
    if (_currentPath != null) {
      _allPaths.add(_currentPath!);
      _currentPath = null;
      notifyListeners();
    }
  }

  Future<void> logallValue() async {
    log("allpath length :${_allPaths.length}");
    for (var path in _allPaths) {
      final positionsString = path.points
          .map((p) => "${p.position.dx.toStringAsFixed(2)},${p.position.dy.toStringAsFixed(2)}")
          .join(':');
      log("points:-------------------> $positionsString");
    }
  }

  /// Clears all drawing paths from the canvas.
  void clearCanvas() {
    _allPaths.clear();
    _currentPath = null;
    notifyListeners();
  }
}

/// Represents a continuous path drawn by the user,
/// consisting of a list of [DrawingPoint]s.
class DrawingPath {
  final List<DrawingPoint> points;

  /// Creates a [DrawingPath] with the given list of [points].
  DrawingPath(this.points);
}
