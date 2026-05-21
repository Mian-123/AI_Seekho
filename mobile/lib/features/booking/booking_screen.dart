import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';
import '../../services/booking_repository.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = BookingRepository();
    final b = repo.lastBooking ?? {};
    final bookingId = b['booking_id'] ?? b['id'] ?? 'BK-2026-XXXXX';
    final provider = repo.selectedProvider ?? b['provider_id'] ?? 'Provider';
    final serviceType = _formatService(b['service_type'] ?? 'Service');
    final location = b['location'] ?? 'Islamabad';
    final datetime = b['datetime'] ?? b['schedule'] ?? 'Tomorrow · 9:00 AM';
    final status = (b['status'] ?? 'CONFIRMED').toString().toUpperCase();

    return Scaffold(
      backgroundColor: AppConstants.ink,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildConfirmedHeader(context),
                  _buildBadgeRow(),
                  const SizedBox(height: 14),
                  _buildReceipt(
                    context,
                    bookingId: bookingId,
                    provider: provider,
                    service: serviceType,
                    schedule: datetime,
                    location: location,
                    estimate: b['estimate'] ?? 'PKR 2,500',
                    status: status,
                  ),
                  const SizedBox(height: 14),
                  _buildFollowUpSchedule(context),
                  const SizedBox(height: 14),
                ],
              ),
            ),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  // ── Top bar ─────────────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppConstants.ink3, borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppConstants.line),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new, size: 13, color: AppConstants.textMid),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Confirmation', style: Theme.of(context).textTheme.bodyLarge),
              ),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/trace'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppConstants.ink3, borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppConstants.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.analytics_outlined, size: 11, color: AppConstants.textMid),
                      const SizedBox(width: 4),
                      Text('Trace', style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 9)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: AppConstants.lineSoft, height: 1),
      ],
    );
  }

  // ── Green confirmed header ───────────────────────────────────────────────────
  Widget _buildConfirmedHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Column(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppConstants.ok.withOpacity(0.15),
              border: Border.all(color: AppConstants.ok, width: 1.5),
            ),
            child: const Icon(Icons.check, color: AppConstants.ok, size: 24),
          ),
          const SizedBox(height: 10),
          Text('Booking Confirmed',
              style: GoogleFonts.instrumentSerif(
                  color: AppConstants.textHi, fontSize: 20)),
          const SizedBox(height: 4),
          Text('All systems updated successfully',
              style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildBadgeRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _badge('Firestore ✓', AppConstants.ok),
        const SizedBox(width: 6),
        _badge('Sheets ✓', AppConstants.gold),
        const SizedBox(width: 6),
        _badge('FCM ✓', AppConstants.primaryRed),
      ],
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Text(label,
          style: GoogleFonts.dmMono(color: color, fontSize: 8, fontWeight: FontWeight.w500)),
    );
  }

  // ── Receipt card ─────────────────────────────────────────────────────────────
  Widget _buildReceipt(BuildContext context,
      {required String bookingId,
      required String provider,
      required String service,
      required String schedule,
      required String location,
      required String estimate,
      required String status}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        border: Border.all(color: AppConstants.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Header row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: const BoxDecoration(
              color: AppConstants.ink3,
              border: Border(bottom: BorderSide(color: AppConstants.line)),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12), topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Booking ID',
                    style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 9, fontWeight: FontWeight.w500)),
                Text(bookingId,
                    style: GoogleFonts.dmMono(color: AppConstants.redHi, fontSize: 11, letterSpacing: 0.3)),
              ],
            ),
          ),
          _receiptRow('Provider', provider),
          _receiptRow('Service', service),
          _receiptRow('Schedule', schedule),
          _receiptRow('Location', location),
          _receiptRow('Estimate', estimate, color: AppConstants.gold),
          _receiptRow('Status', status, color: AppConstants.ok, noBorder: true),
        ],
      ),
    );
  }

  Widget _receiptRow(String key, String value,
      {Color? color, bool noBorder = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        border: noBorder ? null : const Border(bottom: BorderSide(color: AppConstants.lineSoft)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 9)),
          Text(value,
              style: GoogleFonts.dmSans(
                  color: color ?? AppConstants.textHi,
                  fontSize: 9, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ── Follow-up schedule ───────────────────────────────────────────────────────
  Widget _buildFollowUpSchedule(BuildContext context) {
    final steps = [
      {'label': 'Booking confirmed', 'done': true},
      {'label': '1hr reminder', 'done': true},
      {'label': 'Provider en route', 'done': false},
      {'label': 'Rate your service', 'done': false},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppConstants.ink2,
          border: Border.all(color: AppConstants.line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Follow-up schedule',
                style: GoogleFonts.dmSans(
                    color: AppConstants.textMid, fontSize: 10, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            ...steps.map((s) {
              final done = s['done'] as bool;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? AppConstants.ok : Colors.transparent,
                        border: Border.all(
                          color: done ? AppConstants.ok : AppConstants.line,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(s['label'] as String,
                        style: GoogleFonts.dmSans(
                          color: done ? AppConstants.textHi : AppConstants.textLow,
                          fontSize: 10,
                        )),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // ── Action buttons ───────────────────────────────────────────────────────────
  Widget _buildActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: const BoxDecoration(
        color: AppConstants.ink,
        border: Border(top: BorderSide(color: AppConstants.lineSoft)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () =>
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
              child: const Text('Back to Home'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pushNamed(context, '/trace'),
              child: const Text('View Agent Trace'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatService(String serviceType) {
    const map = {
      'ac_tech': 'AC Technician',
      'plumber': 'Plumber',
      'electrician': 'Electrician',
      'carpenter': 'Carpenter',
      'painter': 'Painter',
      'car_mechanic': 'Car Mechanic',
      'bike_mechanic': 'Bike Mechanic',
      'doctor': 'Doctor',
      'home_tutor': 'Home Tutor',
      'beautician': 'Beautician',
      'barber': 'Barber',
      'laundry': 'Laundry',
      'house_cleaner': 'House Cleaner',
      'refrigerator': 'Refrigerator Repair',
      'washing_machine': 'Washing Machine Repair',
      'pest_control': 'Pest Control',
    };
    return map[serviceType] ?? serviceType.replaceAll('_', ' ');
  }
}
