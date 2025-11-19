import 'package:flutter/material.dart';
import 'dart:math';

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
  // List of romantic and fun date ideas.
  final List<String> _dateIdeas = [
    'Cook a complicated dish together (and try not to burn it!)',
    'Visit a local museum or art gallery you\'ve never been to.',
    'Have a themed movie night with homemade snacks.',
    'Go stargazing away from the city lights.',
    'Build a blanket fort and play board games inside it.',
    'Try out a new, unusual fitness class together (e.g., aerial yoga).',
    'Write a bucket list for the next year and plan the first item.',
    'Have a coffee shop crawl, trying the signature drink at three places.',
    'Volunteer together for a local cause.',
    'Take a road trip to the nearest town you\'ve never visited.',
  ];

  String _currentIdea = 'Tap the button for your next date night!';

  // Animation controller for the custom button press feedback
  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();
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
              // AnimatedSwitcher handles the transition between the old and new text widgets.
              SizedBox(
                height:
                    150, // Fixed height to prevent layout shifts during transition
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(
                        milliseconds: 600), // Slower duration for elegance
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                      // Custom transition: combines Scale and Fade for a "minimalistic, yet not very simple" look.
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
                      // We use the idea itself as the unique key.
                      key: ValueKey<String>(_currentIdea),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w300,
                        color: Colors.white,
                        fontStyle: _currentIdea.contains('Tap the button')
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
                  onTap: _getNewDateIdea,
                  // Custom styled button using a Material widget for elevation and shape
                  child: Material(
                    color: accentColor,
                    elevation: 10.0,
                    borderRadius: BorderRadius.circular(24.0),
                    child: const SizedBox(
                      height: 100, // Large tap target
                      child: Center(
                        child: Text(
                          'Suggest a Date!',
                          style: TextStyle(
                            color: Colors.black87,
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
