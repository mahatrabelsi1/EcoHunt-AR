import 'package:flutter/material.dart';
import 'services/storage_service.dart';
import 'services/game_state.dart';
import 'screens/intro_screen.dart';
import 'screens/rules_screen.dart';
import 'screens/wizard_intro_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mission_map_screen.dart';
import 'screens/mission_task_screen.dart';
import 'screens/qr_scanner_screen.dart';
import 'screens/result_screen.dart';
import 'screens/level_play_screen.dart';
import 'screens/photo_moment_screen.dart';
import 'screens/teacher_dashboard_screen.dart';
import 'screens/recycling_challenge.dart';
import 'screens/climate_challenge.dart';
import 'screens/magnetism_challenge.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  runApp(EcoHuntApp());
}

class EcoHuntApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoHunt AR',
      theme: ThemeData(
        primarySwatch: Colors.green,
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green)
            .copyWith(secondary: Colors.blueAccent),
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => RulesScreen(),
        '/wizard-intro': (_) => WizardIntroScreen(),
        '/age': (_) => IntroScreen(),
        '/home': (_) => HomeScreen(),
        '/map': (_) => MissionMapScreen(),
        '/mission-task': (_) => MissionTaskScreen(),
        '/level': (_) => LevelPlayScreen(),
        '/photo': (_) => PhotoMomentScreen(),
        '/qr': (_) => QRScannerScreen(),
        '/result': (_) => ResultScreen(),
        '/teacher': (_) => TeacherDashboardScreen(),
        '/recycling': (_) => RecyclingChallenge(),
        '/climate': (_) => ClimateChallenge(),
        '/magnetism': (_) => MagnetismChallenge(),
      },
    );
  }
}
