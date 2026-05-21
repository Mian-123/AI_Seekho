import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _onServiceSelected(BuildContext context, String query) {
    Navigator.pop(context); // Close drawer
    Navigator.pushNamed(context, '/processing', arguments: 'I need a $query');
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppConstants.ink,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drawer Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppConstants.redMid,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppConstants.primaryRed, width: 1.5),
                    ),
                    child: const Center(
                      child: Icon(Icons.apps, color: AppConstants.redPale),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Explore Services',
                    style: GoogleFonts.instrumentSerif(
                      color: AppConstants.textHi,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'All categories available',
                    style: GoogleFonts.dmSans(
                      color: AppConstants.textLow,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppConstants.lineSoft, height: 1),
            
            // Categorized Services List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: AppConstants.categorizedServices.entries.map((entry) {
                  final categoryName = entry.key;
                  final services = entry.value;

                  return Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor: Colors.transparent, // Remove borders
                    ),
                    child: ExpansionTile(
                      iconColor: AppConstants.textHi,
                      collapsedIconColor: AppConstants.textMid,
                      title: Text(
                        categoryName,
                        style: GoogleFonts.dmSans(
                          color: AppConstants.textHi,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: services.map((svc) {
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 40),
                          leading: Icon(
                            svc['icon'] as IconData,
                            size: 18,
                            color: AppConstants.textLow,
                          ),
                          title: Text(
                            svc['label'] as String,
                            style: GoogleFonts.dmSans(
                              color: AppConstants.textMid,
                              fontSize: 13,
                            ),
                          ),
                          onTap: () => _onServiceSelected(context, svc['query'] as String),
                        );
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Footer
            const Divider(color: AppConstants.lineSoft, height: 1),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Khedmat AI © 2026',
                style: GoogleFonts.dmMono(
                  color: AppConstants.textLow,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
