import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:guessthedraw/stateManagement/drawing_provider.dart';
import 'package:provider/provider.dart';

import 'data/models/drawing_point_model.dart';
import 'firebase_options.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const DrawingApp(),
    );
  }
}

/// CustomPainter to draw all [DrawingPath]s on the canvas.
class DrawingCanvasPainter extends CustomPainter {
  final List<DrawingPath> allPaths;
  final DrawingPath? currentPath;

  /// Creates a [DrawingCanvasPainter] with a list of completed [allPaths]
  /// and an optional [currentPath] being drawn.
  DrawingCanvasPainter({required this.allPaths, this.currentPath});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw all completed paths
    for (final DrawingPath path in allPaths) {
      _drawPath(canvas, path.points);
    }

    // Draw the path currently being drawn
    if (currentPath != null) {
      _drawPath(canvas, currentPath!.points);
    }
  }

  // Helper method to draw a single path from a list of points
  void _drawPath(Canvas canvas, List<DrawingPoint> points) {
    if (points.isEmpty) {
      return;
    }

    Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (int i = 0; i < points.length - 1; i++) {
      final DrawingPoint p1 = points[i];
      final DrawingPoint p2 = points[i + 1];

      // Only draw if the color and width are consistent between points
      // (This assumes continuous drawing with same color/width for a segment)
      // If we want to allow color/width changes mid-stroke, this logic needs adjustment.
      // For this app, it's assumed stroke properties apply to the entire path segment.
      paint.color = p1.color;
      paint.strokeWidth = p1.strokeWidth;

      canvas.drawLine(p1.position, p2.position, paint);
    }
  }

  @override
  bool shouldRepaint(covariant DrawingCanvasPainter oldDelegate) {
    // Repaint only if the lists of paths or the current path itself has changed.
    // Comparing list identity is sufficient as the lists are recreated/modified by the provider.
    return oldDelegate.allPaths != allPaths ||
        oldDelegate.currentPath != currentPath;
  }
}

/// The main widget for the drawing application.
class DrawingApp extends StatelessWidget {
  /// Creates a [DrawingApp].
  const DrawingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Canvas Board'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.clear),
            tooltip: 'Clear Canvas',
            onPressed: () {
              context.read<DrawingProvider>().clearCanvas();
            },
          ),
          IconButton(
            icon: const Icon(Icons.login),
            tooltip: 'print logs',
            onPressed: () {
              context.read<DrawingProvider>().logallValue();
            },
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: Consumer<DrawingProvider>(
              builder:
                  (
                    BuildContext context,
                    DrawingProvider drawing,
                    Widget? child,
                  ) {
                    return GestureDetector(
                      onPanStart: (DragStartDetails details) {
                        drawing.startNewPath(details.localPosition);
                      },
                      onPanUpdate: (DragUpdateDetails details) {
                        drawing.addPointToCurrentPath(details.localPosition);
                      },
                      onPanEnd: (DragEndDetails details) {
                        drawing.endCurrentPath();
                      },
                      child: CustomPaint(
                        painter: DrawingCanvasPainter(
                          allPaths: drawing.allPaths,
                          currentPath: drawing.currentPath,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints.expand(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height,
                          ),
                        ),
                      ),
                    );
                  },
            ),
          ),
          _ColorSelectionPanel(),
          _PenWidthSlider(),
        ],
      ),
    );
  }
}

/// Widget for selecting the pen color.
class _ColorSelectionPanel extends StatelessWidget {
  final List<Color> _colors = <Color>[
    Colors.black,
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.yellow,
    Colors.orange,
    Colors.purple,
    Colors.white, // For erasing or white-on-black mode
  ];

  /// Creates a [_ColorSelectionPanel].
  _ColorSelectionPanel();

  @override
  Widget build(BuildContext context) {
    final DrawingProvider drawingProvider = context.watch<DrawingProvider>();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Pen Color:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8.0),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _colors.map<Widget>((Color color) {
                final bool isSelected =
                    drawingProvider.currentPenColor == color;
                return GestureDetector(
                  onTap: () {
                    drawingProvider.setCurrentPenColor(color);
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4.0),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                        width: isSelected ? 3.0 : 1.0,
                      ),
                    ),
                    width: 36.0,
                    height: 36.0,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget for adjusting the pen width using a slider.
class _PenWidthSlider extends StatelessWidget {
  /// Creates a [_PenWidthSlider].
  const _PenWidthSlider();

  @override
  Widget build(BuildContext context) {
    final DrawingProvider drawingProvider = context.watch<DrawingProvider>();

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Pen Width:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Slider(
            value: drawingProvider.currentPenWidth,
            min: 1.0,
            max: 20.0,
            divisions: 19,
            label: drawingProvider.currentPenWidth.round().toString(),
            onChanged: (double value) {
              drawingProvider.setCurrentPenWidth(value);
            },
          ),
        ],
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ChangeNotifierProvider<DrawingProvider>(
      create: (BuildContext context) => DrawingProvider(),
      builder: (BuildContext context, Widget? child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: const DrawingApp(),
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
        );
      },
    ),
  );
}
