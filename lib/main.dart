import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MiagedApp());
}

class MiagedApp extends StatelessWidget {
  const MiagedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGED',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      // TODO: remplacer par la page de login (US#1), user1 en dur pour l'instant
      home: const HomePage(login: 'user1'),
    );
  }
}
