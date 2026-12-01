import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/services_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const PawCareApp());
}

class PawCareApp extends StatelessWidget {
  const PawCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Skip the welcome screen if the user is still signed in.
    final signedIn = FirebaseAuth.instance.currentUser != null;
    return MaterialApp(
      title: 'PawCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: signedIn ? const ServicesScreen() : const HomeScreen(),
    );
  }
}
