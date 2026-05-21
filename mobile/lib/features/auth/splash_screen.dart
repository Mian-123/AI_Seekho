import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink2,
      body: Stack(
        children: [
          // ── Geometric corner accent ─────────────────────────────────────────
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



          // ── Bottom content ───────────────────────────────────────────────────
          Align(
            alignment: Alignment.bottomCenter,
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero text
                      RichText(
                        text: TextSpan(
                          style: Theme.of(context).textTheme.displayLarge,
                          children: [
                            const TextSpan(text: 'Book any\n'),
                            TextSpan(
                              text: 'service',
                              style: GoogleFonts.instrumentSerif(
                                color: AppConstants.redHi,
                                fontSize: 30,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const TextSpan(text: ',\ninstantly.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'POWERED BY 5-AGENT AI PIPELINE',
                        style: GoogleFonts.dmMono(
                          color: AppConstants.textLow, fontSize: 9, letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Language chips
                      Row(
                        children: [
                          _langChip('English'),
                          const SizedBox(width: 6),
                          _langChip('اردو'),
                          const SizedBox(width: 6),
                          _langChip('Roman UR'),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // CTA
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                          child: const Text('Get Started'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                          child: const Text('Sign In'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _langChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppConstants.ink,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppConstants.line),
      ),
      child: Text(label,
          style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 9)),
    );
  }
}
