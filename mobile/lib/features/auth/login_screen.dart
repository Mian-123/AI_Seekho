import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/constants.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      if (kIsWeb) {
        // Web uses native Firebase popups
        final provider = GoogleAuthProvider();
        await FirebaseAuth.instance.signInWithPopup(provider);
      } else {
        // Mobile (APK) uses the google_sign_in package
        final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
        if (gUser == null) {
          setState(() => _isLoading = false);
          return;
        }
        
        final GoogleSignInAuthentication gAuth = await gUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: gAuth.accessToken,
          idToken: gAuth.idToken,
        );
        
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
      // Main.dart StreamBuilder will automatically detect auth state change and navigate to MainLayout.
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firebase Auth Error: ${e.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink2,
      body: Stack(
        children: [
          // ── Geometric corner accent (Matches Splash) ─────────────────────
          Positioned(
            top: 0, right: 0,
            child: Container(
              width: 130, height: 130,
              decoration: const BoxDecoration(
                color: Color(0x661A0A0A),
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(80)),
              ),
            ),
          ),
          Positioned(
            top: 0, right: 0,
            child: Container(
              width: 85, height: 85,
              decoration: BoxDecoration(
                color: AppConstants.redMid.withOpacity(0.55),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(55)),
              ),
            ),
          ),
          Positioned(
            top: 0, right: 0,
            child: Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: AppConstants.primaryRed.withOpacity(0.7),
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30)),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64, height: 64,
                    decoration: BoxDecoration(
                      color: AppConstants.ink,
                      border: Border.all(color: AppConstants.line),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Image.asset(
                        'assets/images/01_khedmat_logo.png',
                        width: 36, height: 36,
                      ),
                    ),
                  ),
              const SizedBox(height: 32),
              Text(
                'Welcome to Khedmat',
                style: GoogleFonts.dmSans(
                  color: AppConstants.textHi,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Sign in to book trusted professionals for any service you need.',
                style: GoogleFonts.dmSans(
                  color: AppConstants.textMid,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _isLoading ? null : _signInWithGoogle,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF202124), // Google dark background
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppConstants.lineSoft),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isLoading)
                        const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      else ...[
                        Image.asset(
                          'assets/images/26_google_signin.png',
                          width: 40, height: 40,
                        ),
                        const SizedBox(width: 16),
                        Text(
                          'Google Sign-In',
                          style: GoogleFonts.roboto(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      ],
      ),
    );
  }
}
