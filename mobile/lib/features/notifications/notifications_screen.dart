import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            const Divider(color: AppConstants.lineSoft, height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                children: [
                  _sectionTitle('TODAY'),
                  const SizedBox(height: 12),
                  _buildNotificationCard(
                    icon: Icons.check_circle,
                    iconColor: AppConstants.ok,
                    title: 'Booking Confirmed',
                    desc: 'Ali AC Services confirmed for tomorrow 9 AM - BK-2026-00247',
                    time: 'Just now',
                    unread: true,
                  ),
                  _buildNotificationCard(
                    icon: Icons.schedule,
                    iconColor: AppConstants.warn,
                    title: 'Upcoming Appointment',
                    desc: 'Reminder: AC Technician tomorrow at 9:00 AM in G-13',
                    time: '2h ago',
                    unread: true,
                  ),
                  _buildNotificationCard(
                    icon: Icons.star_border,
                    iconColor: AppConstants.textHi,
                    title: 'Service Completed',
                    desc: 'Bilal Electric Works completed your job. Rate your experience',
                    time: '5h ago',
                    unread: false,
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle('YESTERDAY'),
                  const SizedBox(height: 12),
                  _buildNotificationCard(
                    icon: Icons.local_shipping,
                    iconColor: AppConstants.gold,
                    title: 'Provider En Route',
                    desc: 'Bilal Electric Works is on the way. ETA 15 minutes',
                    time: '1d ago',
                    unread: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notifications', style: Theme.of(context).textTheme.bodyLarge),
                Text('2 unread', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppConstants.ink3,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppConstants.line),
            ),
            child: const Icon(Icons.done_all, size: 15, color: AppConstants.textMid),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(title, style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1));
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
    required String time,
    required bool unread,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: unread ? AppConstants.primaryRed.withOpacity(0.05) : AppConstants.ink2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: unread ? AppConstants.redMid : AppConstants.lineSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppConstants.ink3,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppConstants.lineSoft),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.bold)),
                    if (unread)
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppConstants.primaryRed, shape: BoxShape.circle)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.dmSans(color: AppConstants.textMid, fontSize: 12, height: 1.4)),
                const SizedBox(height: 8),
                Text(time, style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
