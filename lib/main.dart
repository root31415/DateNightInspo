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
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blueGrey,
          brightness: Brightness.dark,
        ).copyWith(
          secondary: Colors.pinkAccent[100], // Accent color for interaction
        ),
        useMaterial3: true,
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
  List<Map<String, dynamic>> _dateIdeas = []; // Now a list of Maps (en/fa)
  bool _isLoading = true;

  // UI State
  Map<String, dynamic>?
      _currentIdeaMap; // Stores the full object {en:..., fa:...}
  bool _isScratchable = false;
  String _selectedLanguage = 'en'; // Default language

  // Helper to get the text based on current selection
  String get _currentText {
    if (_isLoading) return 'Loading...';
    if (_currentIdeaMap == null)
      return _selectedLanguage == 'en'
          ? 'Tap "Get New Card" to begin!'
          : 'برای شروع دکمه زیر را بزنید';
    return _currentIdeaMap![_selectedLanguage] ?? '';
  }

  // Helper for text direction
  TextDirection get _textDirection {
    return _selectedLanguage == 'fa' ? TextDirection.rtl : TextDirection.ltr;
  }

  // Helper for font family (optional, but good for sizing)
  TextStyle get _textStyle {
    return TextStyle(
      fontSize: 24, // Slightly smaller to accommodate Persian script height
      fontWeight: FontWeight.w600,
      color: Colors.white,
      fontFamily:
          _selectedLanguage == 'fa' ? 'Arial' : null, // Fallback for Persian
    );
  }

  Future<void> _loadDateIdeas() async {
    try {
      final String response =
          await rootBundle.loadString('assets/date_ideas.json');
      final data = json.decode(response);

      setState(() {
        // Parse as List of Maps
        _dateIdeas = List<Map<String, dynamic>>.from(data['ideas']);
        _isLoading = false;
        _isScratchable = false;
      });
    } catch (e) {
      print('Error loading date ideas: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDateIdeas();
  }

  void _getNewDateIdea() {
    if (_dateIdeas.isEmpty || _isLoading) return;

    Map<String, dynamic> newIdea;
    do {
      newIdea = _dateIdeas[Random().nextInt(_dateIdeas.length)];
    } while (newIdea == _currentIdeaMap && _dateIdeas.length > 1);

    setState(() {
      _currentIdeaMap = newIdea;
      _isScratchable = true;
    });
  }

  void _handleScratchEnd() {
    // Logic when user lifts finger (optional)
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.secondary;
    final bool isReady = !_isLoading && _dateIdeas.isNotEmpty;

    Widget centerWidget;

    if (_isScratchable) {
      centerWidget = ScratchCard(
        // Key uses the EN text as ID. Changing language won't change this ID,
        // so the scratch card STATE (scratches) is preserved while text changes!
        key: ValueKey<String>('ScratchCard-${_currentIdeaMap?['en']}'),
        hiddenText: _currentText,
        textDirection: _textDirection,
        textStyle: _textStyle,
        onScratchEnd: _handleScratchEnd,
        accentColor: accentColor,
      );
    } else {
      centerWidget = Text(
        _currentText,
        key: ValueKey<String>(
            _currentText), // This key changes with language, causing nice fade
        textAlign: TextAlign.center,
        textDirection: _textDirection,
        style: _textStyle.copyWith(
          fontStyle:
              _currentIdeaMap == null ? FontStyle.italic : FontStyle.normal,
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- Header: Title + Language Dropdown ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date Night',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w900,
                            color: accentColor.withOpacity(0.8),
                          ),
                        ),
                        Text(
                          _selectedLanguage == 'en'
                              ? 'Ideas for two'
                              : 'ایده‌های دو نفره',
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  // Language Selector
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: PopupMenuButton<String>(
                      // FIX: Removed 'initialValue' property.
                      // This prevents the menu from shifting up to align the selected item,
                      // forcing it to always drop down like a curtain.
                      offset: const Offset(0, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      color: Colors.blueGrey[800],
                      tooltip: '',
                      onSelected: (String newValue) {
                        setState(() {
                          _selectedLanguage = newValue;
                        });
                      },
                      itemBuilder: (BuildContext context) =>
                          <PopupMenuEntry<String>>[
                        const PopupMenuItem<String>(
                            value: 'en',
                            child: Text('🇺🇸 EN',
                                style: TextStyle(color: Colors.white))),
                        const PopupMenuItem<String>(
                            value: 'fa',
                            child: Text('🇮🇷 FA',
                                style: TextStyle(color: Colors.white))),
                      ],
                      // Custom child to mimic the look of a button
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _selectedLanguage == 'en' ? '🇺🇸 EN' : '🇮🇷 FA',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.keyboard_arrow_down,
                                color: Colors.white70),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // --- Date Idea Display Area ---
              SizedBox(
                height: 200, // Slightly taller for multi-line Persian text
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 600),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      return ScaleTransition(
                          scale: animation,
                          child:
                              FadeTransition(opacity: animation, child: child));
                    },
                    child: centerWidget,
                  ),
                ),
              ),

              const Spacer(),

              // --- Instructions Text ---
              Text(
                _isScratchable
                    ? (_selectedLanguage == 'en'
                        ? 'Scratch below to reveal!'
                        : 'کارت زیر را بخراشید!')
                    : (_selectedLanguage == 'en'
                        ? 'Tap for a new card'
                        : 'برای کارت جدید ضربه بزنید'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white54),
              ),

              const SizedBox(height: 16),

              // --- "Get New Card" Button ---
              GestureDetector(
                onTap: isReady ? _getNewDateIdea : null,
                child: Material(
                  color: isReady ? accentColor : accentColor.withOpacity(0.2),
                  elevation: isReady ? 10.0 : 0.0,
                  borderRadius: BorderRadius.circular(24.0),
                  child: SizedBox(
                    height: 80,
                    child: Center(
                      child: Text(
                        _isLoading
                            ? 'Loading...'
                            : (_selectedLanguage == 'en'
                                ? 'Get New Card'
                                : 'کارت جدید'),
                        style: TextStyle(
                          color: isReady ? Colors.black87 : Colors.white30,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          fontFamily:
                              _selectedLanguage == 'fa' ? 'Arial' : null,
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
  final TextDirection textDirection;
  final TextStyle textStyle;

  const ScratchCard({
    required super.key,
    required this.hiddenText,
    required this.onScratchEnd,
    required this.accentColor,
    required this.textDirection,
    required this.textStyle,
  });

  @override
  State<ScratchCard> createState() => _ScratchCardState();
}

class _ScratchCardState extends State<ScratchCard> {
  List<Offset?> _scratchPoints = [];

  void _addPoint(Offset globalPosition) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box != null) {
      final Offset localPosition = box.globalToLocal(globalPosition);
      setState(() {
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
          height: 200, // Matched parent container
          child: CustomPaint(
            painter: ScratchPainter(
              scratchPoints: _scratchPoints,
              hiddenText: widget.hiddenText,
              coverColor: widget.accentColor,
              textDirection: widget.textDirection,
              textStyle: widget.textStyle,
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
  final TextDirection textDirection;
  final TextStyle textStyle;

  static const double scratchRadius = 40.0;

  ScratchPainter({
    required this.scratchPoints,
    required this.hiddenText,
    required this.coverColor,
    required this.textDirection,
    required this.textStyle,
  });

  void _drawCenteredText(Canvas canvas, Size size, String text) {
    final textSpan = TextSpan(text: text, style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: textDirection,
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
    _drawCenteredText(canvas, size, hiddenText);

    // --- 2. Save a Layer ---
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    // --- 3. Draw the Cover ---
    Paint coverPaint = Paint()..color = coverColor;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), coverPaint);

    // --- 4. Draw Guiding Text (Stays in English usually, or can be localized) ---
    final guideSpan = TextSpan(
        text: textDirection == TextDirection.rtl ? '!بخراشید' : 'SCRATCH ME!',
        style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
            color: Colors.black.withOpacity(0.6)));
    final guidePainter = TextPainter(
        text: guideSpan,
        textAlign: TextAlign.center,
        textDirection: textDirection);
    guidePainter.layout(maxWidth: size.width);
    guidePainter.paint(
        canvas,
        Offset((size.width - guidePainter.width) / 2,
            (size.height - guidePainter.height) / 2));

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
    // CRITICAL: Repaint if scratches change OR if the text/language changes!
    return oldDelegate.scratchPoints.length != scratchPoints.length ||
        oldDelegate.hiddenText != hiddenText ||
        oldDelegate.textDirection != textDirection;
  }
}
