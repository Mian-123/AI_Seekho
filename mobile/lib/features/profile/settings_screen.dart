import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _devMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            const Divider(color: AppConstants.lineSoft, height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildDevModeCard(),
                  const SizedBox(height: 32),
                  _sectionTitle('AI PIPELINE'),
                  const SizedBox(height: 12),
                  _buildSwitchTile('Developer Mode', 'Raw agent output + traces', Icons.code, _devMode, (v) => setState(() => _devMode = v)),
                  _buildListTile('Agent Timeout', '15sec', Icons.timer_outlined),
                  _buildListTile('Search Radius', '10km', Icons.radar),
                  const SizedBox(height: 32),
                  _sectionTitle('APPEARANCE'),
                  const SizedBox(height: 12),
                  _buildListTile('Theme', 'Dark', Icons.dark_mode_outlined),
                  _buildListTile('Language', 'English', Icons.language),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppConstants.ink3,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppConstants.line),
              ),
              child: const Icon(Icons.arrow_back_ios_new, size: 13, color: AppConstants.textMid),
            ),
          ),
          const SizedBox(width: 12),
          Text('Settings', style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildDevModeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _devMode ? AppConstants.goldPale.withOpacity(0.1) : AppConstants.ink2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _devMode ? AppConstants.gold : AppConstants.lineSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.terminal, color: _devMode ? AppConstants.gold : AppConstants.textLow),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Developer Mode — ${_devMode ? 'ON' : 'OFF'}',
                  style: GoogleFonts.dmSans(color: _devMode ? AppConstants.gold : AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Shows raw agent JSON, ms timings, Firestore state, and trace exports. Enable for hackathon demo.',
                  style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1));
  }

  Widget _buildListTile(String title, String sub, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.lineSoft),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppConstants.textMid),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Text(sub, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 12)),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, size: 12, color: AppConstants.textLow),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String sub, IconData icon, bool value, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.lineSoft),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppConstants.textMid),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.w500)),
                Text(sub, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppConstants.primaryRed,
            inactiveTrackColor: AppConstants.ink4,
            inactiveThumbColor: AppConstants.textMid,
          ),
        ],
      ),
    );
  }
}
