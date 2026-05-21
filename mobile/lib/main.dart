import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'core/constants.dart';
import 'core/routes.dart';
import 'features/auth/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/location_screen.dart';
import 'features/layout/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase initialization failed. Please run flutterfire configure. Error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Khedmat',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: _buildAuthWrapper(),
      builder: (context, child) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              color: AppConstants.ink,
              child: child,
            ),
          ),
        );
      },
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }

  Widget _buildAuthWrapper() {
    try {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }
          if (snapshot.hasData && snapshot.data != null) {
            // Check if user has an address
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(snapshot.data!.uid).get(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    backgroundColor: AppConstants.ink,
                    body: Center(child: CircularProgressIndicator(color: AppConstants.primaryRed)),
                  );
                }
                
                final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
                final hasAddress = userData != null && userData.containsKey('address');
                
                if (!hasAddress) {
                  return const LocationScreen();
                }
                
                return const MainLayoutScreen();
              },
            );
          }
          return const LoginScreen();
        },
      );
    } catch (e) {
      return const LoginScreen();
    }
  }
}
