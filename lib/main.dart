import 'package:flutter/material.dart';
import 'dart:math';
// Import services for loading assets and convert for JSON parsing
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

// Main function to run the application.
void main() {
  runApp(const DateSuggesterApp());
}

// Define the root of the application, setting up the theme.
class DateSuggesterApp extends StatelessWidget {
  const DateSuggesterApp({super.key});

  @override
  Widget build(BuildContext context) {
    // We use a dark, calming Blue Grey theme with a Pink accent.
    return MaterialApp(
      title: 'Date Suggester',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blueGrey,
          brightness: Brightness.dark,
        ).copyWith(
          secondary: Colors.pinkAccent[100], // Accent color for interaction
        ),
        useMaterial3: true,
        // Customizing the text style for the application
        textTheme: Typography.englishLike2021.apply(
          bodyColor: Colors.white70,
          displayColor: Colors.white,
        ),
      ),
      home: const DateSuggesterScreen(),
    );
  }
}

// The main screen for generating date ideas.
class DateSuggesterScreen extends StatefulWidget {
  const DateSuggesterScreen({super.key});

  @override
  State<DateSuggesterScreen> createState() => _DateSuggesterScreenState();
}

class _DateSuggesterScreenState extends State<DateSuggesterScreen> {
  // Data State
  List<String> _dateIdeas = [];
  bool _isLoading = true;

  // UI State
  String _currentIdea = 'Loading ideas...';
  bool _isScratchable = false; // Tracks if a card is currently scratchable

  // --- Asynchronously loads data from the assets/date_ideas.json file ---
  Future<void> _loadDateIdeas() async {
    try {
      final String response =
          await rootBundle.loadString('assets/date_ideas.json');
      final data = json.decode(response);

      setState(() {
        _dateIdeas = List<String>.from(data['ideas']);
        _currentIdea = 'Tap "Get New Card" to begin!';
        _isLoading = false;
        _isScratchable = false; // No scratch card initially
      });
    } catch (e) {
      setState(() {
        _currentIdea = 'Error loading ideas. Check pubspec.yaml!';
        _isLoading = false;
        _isScratchable = false;
      });
      print('Error loading date ideas: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDateIdeas();
  }

  // Function to select a new, unique date idea and prepare the card for scratching.
  void _getNewDateIdea() {
    if (_dateIdeas.isEmpty || _isLoading) return;

    // Logic to select a new idea, ensuring it's not the same as the current one.
    String newIdea;
    do {
      newIdea = _dateIdeas[Random().nextInt(_dateIdeas.length)];
    } while (newIdea == _currentIdea && _dateIdeas.length > 1);

    setState(() {
      _currentIdea = newIdea;
      _isScratchable = true; // Show the scratch card!
    });
  }

  void _handleScratchEnd() {
    // Scratch end logic placeholder
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool isReady = !_isLoading && _dateIdeas.isNotEmpty;

    // The main widget to be displayed in the center.
    Widget centerWidget;

    if (_isScratchable) {
      // Display the scratch card hiding the new idea
      centerWidget = ScratchCard(
        // ValueKey ensures the widget is completely rebuilt (resetting scratch points)
        // whenever the _currentIdea changes.
        key: ValueKey<String>('ScratchCard-${_currentIdea}'),
        hiddenText: _currentIdea,
        onScratchEnd: _handleScratchEnd,
        accentColor: accentColor,
      );
    } else {
      // Display the initial/error message or the previous idea's text
      centerWidget = Text(
        _currentIdea,
        key: ValueKey<String>(_currentIdea),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w300,
          color: Colors.white,
          fontStyle:
              _currentIdea.contains('Tap') || _currentIdea.contains('Error')
                  ? FontStyle.italic
                  : FontStyle.normal,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- Title & Description ---
              Column(
                children: [
                  Text(
                    'Date Night',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: accentColor.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isScratchable
                        ? 'Scratch the card below to reveal your destiny!'
                        : 'Click below to generate a new card.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),

              // --- Date Idea Display Area ---
              SizedBox(
                height: 150,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: centerWidget,
                  ),
                ),
              ),

              // --- "Get New Card" Button ---
              GestureDetector(
                // FIX: Removed "!_isScratchable" check. Button is now active whenever data is ready.
                onTap: isReady ? _getNewDateIdea : null,
                child: Material(
                  // FIX: Removed "!_isScratchable" check for styling as well.
                  color: isReady ? accentColor : accentColor.withOpacity(0.2),
                  elevation: isReady ? 10.0 : 0.0,
                  borderRadius: BorderRadius.circular(24.0),
                  child: SizedBox(
                    height: 100,
                    child: Center(
                      child: Text(
                        _isLoading ? 'Loading...' : 'Get New Card',
                        style: TextStyle(
                          color: isReady ? Colors.black87 : Colors.white30,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// CUSTOM SCRATCH CARD WIDGET
// =========================================================================

class ScratchCard extends StatefulWidget {
  final String hiddenText;
  final VoidCallback onScratchEnd;
  final Color accentColor;

  const ScratchCard({
    required super.key,
    required this.hiddenText,
    required this.onScratchEnd,
    required this.accentColor,
  });

  @override
  State<ScratchCard> createState() => _ScratchCardState();
}

class _ScratchCardState extends State<ScratchCard> {
  // Stores the points where the user has scratched.
  List<Offset?> _scratchPoints = [];

  // Helper to add point from details
  void _addPoint(Offset globalPosition) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      final Offset localPosition = box.globalToLocal(globalPosition);
      setState(() {
        // Create a NEW list instance so CustomPainter detects the change
        _scratchPoints = List.from(_scratchPoints)..add(localPosition);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 10.0,
      borderRadius: BorderRadius.circular(24.0),
      clipBehavior: Clip.hardEdge,
      color: Colors.blueGrey[800],
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (details) => _addPoint(details.globalPosition),
        onPanStart: (details) => _addPoint(details.globalPosition),
        onPanUpdate: (details) => _addPoint(details.globalPosition),
        onPanEnd: (details) {
          setState(() {
            _scratchPoints = List.from(_scratchPoints)..add(null);
          });
          widget.onScratchEnd();
        },
        child: SizedBox(
          width: double.infinity,
          height: 150,
          child: CustomPaint(
            painter: ScratchPainter(
              scratchPoints: _scratchPoints,
              hiddenText: widget.hiddenText,
              coverColor: widget.accentColor,
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// CUSTOM PAINTER FOR THE SCRATCH EFFECT
// =========================================================================

class ScratchPainter extends CustomPainter {
  final List<Offset?> scratchPoints;
  final String hiddenText;
  final Color coverColor;

  static const double scratchRadius = 40.0;

  ScratchPainter({
    required this.scratchPoints,
    required this.hiddenText,
    required this.coverColor,
  });

  void _drawCenteredText(Canvas canvas, Size size, String text, TextStyle style,
      {Color? color}) {
    final textSpan = TextSpan(
      text: text,
      style: color != null ? style.copyWith(color: color) : style,
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    final double textMaxWidth = size.width - 40;
    textPainter.layout(minWidth: 0, maxWidth: textMaxWidth);

    final offset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );
    textPainter.paint(canvas, offset);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // --- 1. Draw the Hidden Text ---
    _drawCenteredText(canvas, size, hiddenText,
        const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        color: Colors.white);

    // --- 2. Save a Layer ---
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    // --- 3. Draw the Cover ---
    Paint coverPaint = Paint()..color = coverColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), coverPaint);

    // --- 4. Draw Guiding Text ---
    _drawCenteredText(
        canvas,
        size,
        'SCRATCH ME!',
        const TextStyle(
            fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2),
        color: Colors.black.withOpacity(0.6));

    // --- 5. Draw Eraser Circles ---
    Paint eraserPaint = Paint()
      ..blendMode = BlendMode.clear
      ..style = PaintingStyle.fill;

    for (var point in scratchPoints) {
      if (point != null) {
        canvas.drawCircle(point, scratchRadius, eraserPaint);
      }
    }

    // --- 6. Restore Layer ---
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ScratchPainter oldDelegate) {
    return true;
  }
}
