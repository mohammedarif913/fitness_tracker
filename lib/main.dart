import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/activity_model.dart';
import 'models/place_model.dart';
import 'models/activity_session_model.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser Hive
  await Hive.initFlutter();

  // Enregistrer les adapters Hive
  Hive.registerAdapter(ActivityModelAdapter());
  Hive.registerAdapter(ActivityTypeAdapter());
  Hive.registerAdapter(LocationPointAdapter());
  Hive.registerAdapter(PlaceAdapter());
  Hive.registerAdapter(PlaceTypeAdapter());
  Hive.registerAdapter(ActivitySessionAdapter());
  Hive.registerAdapter(DailyStatsAdapter());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
