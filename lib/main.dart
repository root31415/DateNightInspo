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

class _DateSuggesterScreenState extends State<DateSuggesterScreen>
    with SingleTickerProviderStateMixin {
  // This list is now initialized empty and populated asynchronously from the JSON file.
  List<String> _dateIdeas = [];
  bool _isLoading = true; // State flag to track if data is still loading

  String _currentIdea = 'Loading ideas...'; // Initial message

  // Animation controller for the custom button press feedback
  late AnimationController _buttonController;

  // --- New Method: Asynchronously loads data from the assets/date_ideas.json file ---
  Future<void> _loadDateIdeas() async {
    try {
      // 1. Load the JSON file content as a single string
      final String response =
          await rootBundle.loadString('assets/date_ideas.json');

      // 2. Decode the JSON string into a Map
      final data = json.decode(response);

      setState(() {
        // 3. Extract the list of strings from the 'ideas' key
        _dateIdeas = List<String>.from(data['ideas']);

        // Set the initial message only if the list is successfully loaded
        _currentIdea = 'Tap the button for your next date night!';
        _isLoading = false;
      });
    } catch (e) {
      // Handle error during loading (e.g., file not found or corrupted JSON)
      setState(() {
        _currentIdea = 'Error loading ideas. Check pubspec.yaml!';
        _isLoading = false;
      });
      // Print the error for debugging purposes
      print('Error loading date ideas: $e');
    }
  }
  // ----------------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    // Start loading data immediately when the widget is created
    _loadDateIdeas();

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150), // Quick animation duration
      lowerBound: 0.9, // Scale down to 90%
      upperBound: 1.0, // Scale back to 100%
    );
    _buttonController.value = 1.0; // Initialize at full size
  }

  @override
  void dispose() {
    _buttonController.dispose();
    super.dispose();
  }

  // Function to select a new, unique date idea.
  void _getNewDateIdea() {
    // Safety check: Don't run if the list is empty or still loading
    if (_dateIdeas.isEmpty) return;

    // Start the button press animation
    _buttonController.reverse().then((_) => _buttonController.forward());

    // Logic to select a new idea, ensuring it's not the same as the current one.
    setState(() {
      String newIdea;
      do {
        newIdea = _dateIdeas[Random().nextInt(_dateIdeas.length)];
      } while (newIdea == _currentIdea && _dateIdeas.length > 1);
      _currentIdea = newIdea;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Theme.of(context).colorScheme.secondary;

    // Check if the app is ready to suggest dates (data loaded and list is not empty)
    final bool isReady = !_isLoading && _dateIdeas.isNotEmpty;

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
                  const Text(
                    'Find inspiration for a perfect evening.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),

              // --- Date Idea Display (with Smooth Transition) ---
              SizedBox(
                height:
                    150, // Fixed height to prevent layout shifts during transition
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(
                        milliseconds: 600), // Slower duration for elegance
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      // Custom transition: combines Scale and Fade
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(
                          opacity: animation,
                          child: child,
                        ),
                      );
                    },
                    child: Text(
                      _currentIdea,
                      // The 'key' is crucial for AnimatedSwitcher to recognize the text has changed.
                      key: ValueKey<String>(_currentIdea),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                        fontStyle: _currentIdea.contains('Tap the button') ||
                                _currentIdea.contains('Loading')
                            ? FontStyle.italic
                            : FontStyle.normal,
                      ),
                    ),
                  ),
                ),
              ),

              // --- Huge Beautiful Button ---
              ScaleTransition(
                scale: _buttonController, // Applies the animated scale effect
                child: GestureDetector(
                  // Only allow tapping if the app is ready (isReady = true)
                  onTap: isReady ? _getNewDateIdea : null,
                  // Custom styled button using a Material widget for elevation and shape
                  child: Material(
                    // Change color and elevation slightly when not ready to indicate disabled state
                    color: isReady ? accentColor : accentColor.withOpacity(0.4),
                    elevation: isReady ? 10.0 : 2.0,
                    borderRadius: BorderRadius.circular(24.0),
                    child: SizedBox(
                      height: 100, // Large tap target
                      child: Center(
                        child: Text(
                          isReady ? 'Suggest a Date!' : 'Loading...',
                          style: TextStyle(
                            color: isReady ? Colors.black87 : Colors.black45,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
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
