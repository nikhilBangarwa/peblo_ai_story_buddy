import 'package:flutter/material.dart';

import 'providers/story_flow_coordinator.dart';
import 'screens/home_screen.dart';
import 'utils/app_constants.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PebloStoryBuddyApp());
}

/// Root widget — wires providers via [StoryFlowScope] and applies theming.
class PebloStoryBuddyApp extends StatelessWidget {
  const PebloStoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StoryFlowScope(
      child: MaterialApp(
        title: AppConstants.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
