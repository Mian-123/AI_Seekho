import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../auth/location_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  String _address = 'Loading...';
  bool _pushEnabled = true;
  bool _emailEnabled = false;

  @override
  void initState() {
    super.initState();
    _fetchAddress();
  }

  Future<void> _fetchAddress() async {
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
      if (mounted) {
        setState(() {
          _address = doc.data()?['address'] ?? 'No address set';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          const Divider(color: AppConstants.lineSoft, height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildStats(),
                const SizedBox(height: 32),
                _sectionTitle('PREFERENCES'),
                const SizedBox(height: 12),
                _buildListTile('Language', 'English/Urdu', Icons.language),
                _buildListTile('Default Area', _address, Icons.location_on_outlined, onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LocationScreen(isEditMode: true)),
                  );
                  _fetchAddress();
                }),
                const SizedBox(height: 24),
                _sectionTitle('NOTIFICATIONS'),
                const SizedBox(height: 12),
                _buildSwitchTile('Push Notifications', Icons.notifications_active_outlined, _pushEnabled, (v) => setState(() => _pushEnabled = v)),
                _buildSwitchTile('Email Receipts', Icons.mail_outline, _emailEnabled, (v) => setState(() => _emailEnabled = v)),
                const SizedBox(height: 32),
                _sectionTitle('ACCOUNT'),
                const SizedBox(height: 12),
                _buildListTile('Sign Out', '', Icons.logout, isDestructive: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Profile', style: Theme.of(context).textTheme.bodyLarge),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/settings'),
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppConstants.ink3,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppConstants.line),
              ),
              child: const Icon(Icons.settings_outlined, size: 15, color: AppConstants.textMid),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Guest User';
    final email = user?.email ?? 'Not logged in';
    final initials = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'G';

    return Row(
      children: [
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppConstants.redMid,
            border: Border.all(color: AppConstants.primaryRed, width: 2),
            image: user?.photoURL != null
                ? DecorationImage(image: NetworkImage(user!.photoURL!), fit: BoxFit.cover)
                : null,
          ),
          child: user?.photoURL == null
              ? Center(
                  child: Text(initials,
                      style: GoogleFonts.dmSans(
                        color: AppConstants.redPale, fontSize: 24, fontWeight: FontWeight.bold,
                      )),
                )
              : null,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 18, fontWeight: FontWeight.bold)),
              Text(email, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 12)),
              Text(user?.phoneNumber ?? '+92 300 0000000', style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppConstants.ink3,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppConstants.lineSoft),
          ),
          child: Text('Edit', style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 11)),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return Row(
      children: [
        _statBox('3', 'Bookings'),
        const SizedBox(width: 12),
        _statBox('4.9★', 'Rating'),
        const SizedBox(width: 12),
        _statBox('PKR 7k', 'Spent'),
      ],
    );
  }

  Widget _statBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppConstants.ink2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppConstants.lineSoft),
        ),
        child: Column(
          children: [
            Text(value, style: GoogleFonts.dmMono(color: AppConstants.primaryRed, fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1));
  }

  Widget _buildListTile(String title, String trailing, IconData icon, {bool isDestructive = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: () async {
        if (onTap != null) {
          onTap();
        }
        if (isDestructive && title == 'Sign Out') {
          await FirebaseAuth.instance.signOut();
          // The StreamBuilder in main.dart will automatically route back to LoginScreen
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppConstants.ink2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppConstants.lineSoft),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isDestructive ? AppConstants.primaryRed : AppConstants.textMid),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: GoogleFonts.dmSans(color: isDestructive ? AppConstants.primaryRed : AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.w500)),
            ),
            if (trailing.isNotEmpty) ...[
              Text(trailing, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 12)),
              const SizedBox(width: 8),
            ],
            if (!isDestructive)
              const Icon(Icons.arrow_forward_ios, size: 12, color: AppConstants.textLow),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(String title, IconData icon, bool value, Function(bool) onChanged) {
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
            child: Text(title, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.w500)),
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
