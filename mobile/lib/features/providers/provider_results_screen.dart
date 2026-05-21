import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';
import '../../services/booking_repository.dart';

class ProviderResultsScreen extends StatelessWidget {
  const ProviderResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = BookingRepository();
    final providers = repo.providers;
    final booking = repo.lastBooking;
    final serviceType = booking?['service_type'] ?? 'Service';

    return Scaffold(
      backgroundColor: AppConstants.ink,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, serviceType, providers.length),
            Expanded(
              child: providers.isEmpty
                  ? _buildEmpty(context, booking)
                  : _buildProviderList(context, providers, booking),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar ─────────────────────────────────────────────────────────────────
  Widget _buildTopBar(BuildContext context, String serviceType, int count) {
    final label = _formatServiceLabel(serviceType);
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.bodyLarge),
                    Text('$count providers · ranked',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppConstants.goldPale,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppConstants.gold),
                ),
                child: Text('AI Ranked',
                    style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 8)),
              ),
            ],
          ),
        ),
        const Divider(color: AppConstants.lineSoft, height: 1),
      ],
    );
  }

  // ── Provider list ────────────────────────────────────────────────────────────
  Widget _buildProviderList(
      BuildContext context, List<Map<String, dynamic>> providers, Map<String, dynamic>? booking) {
    // Sort by score descending
    final sorted = List<Map<String, dynamic>>.from(providers)
      ..sort((a, b) {
        final sa = (a['score'] ?? a['ranking_score'] ?? 0) as num;
        final sb = (b['score'] ?? b['ranking_score'] ?? 0) as num;
        return sb.compareTo(sa);
      });

    final top = sorted.isNotEmpty ? sorted.first : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      children: [
        // Top pick banner
        if (top != null) ...[
          _buildTopPickBanner(context, top, booking),
          const SizedBox(height: 14),
          Text('ALL PROVIDERS',
              style: GoogleFonts.dmMono(
                  color: AppConstants.textLow, fontSize: 9, letterSpacing: 0.7)),
          const SizedBox(height: 8),
        ],

        // All provider cards
        ...sorted.asMap().entries.map((entry) {
          final i = entry.key;
          final p = entry.value;
          return _buildProviderCard(context, p, isTop: i == 0, booking: booking);
        }),
      ],
    );
  }

  // ── Top pick banner ──────────────────────────────────────────────────────────
  Widget _buildTopPickBanner(
      BuildContext context, Map<String, dynamic> provider, Map<String, dynamic>? booking) {
    final name = provider['name'] ?? 'Top Provider';
    final score = (provider['score'] ?? provider['ranking_score'] ?? 0.91);
    final rating = provider['rating'] ?? 4.8;
    final reviewCount = provider['reviews_count'] ?? provider['reviewsCount'] ?? 142;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.ok.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.dmSans(
                        color: AppConstants.textMid, fontSize: 11),
                    children: [
                      const TextSpan(text: 'Top pick: '),
                      TextSpan(
                        text: name,
                        style: GoogleFonts.dmSans(
                            color: AppConstants.textHi,
                            fontWeight: FontWeight.w600),
                      ),
                      const TextSpan(text: ' — closest, highest rated'),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppConstants.ok.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppConstants.ok),
                ),
                child: Text(
                  'score: ${score is double ? score.toStringAsFixed(2) : score} / 1.00',
                  style: GoogleFonts.dmMono(color: AppConstants.ok, fontSize: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('$rating', style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(width: 4),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < (rating as num).floor() ? Icons.star : Icons.star_border,
                    size: 10, color: AppConstants.gold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('($reviewCount)',
                  style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 9)),
              const Spacer(),
              Text('2.1 km',
                  style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 9)),
            ],
          ),
          const SizedBox(height: 6),
          const Divider(color: AppConstants.lineSoft),
          const SizedBox(height: 6),
          Text('Closest available provider. Responds within 30 min. Verified 142 reviews.',
              style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 10)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _bookProvider(context, provider, booking),
              child: Text('View Booking Receipt — PKR ${provider['price_min'] ?? '2,500'}'),
            ),
          ),
        ],
      ),
    );
  }

  // ── Individual provider card ─────────────────────────────────────────────────
  Widget _buildProviderCard(BuildContext context, Map<String, dynamic> provider,
      {bool isTop = false, Map<String, dynamic>? booking}) {
    final name = provider['name'] ?? 'Provider';
    final initials = name.split(' ').take(2).map((w) => w.isNotEmpty ? w[0] : '').join();
    final score = (provider['score'] ?? provider['ranking_score'] ?? 0.0) as num;
    final rating = (provider['rating'] ?? 4.0) as num;
    final reviewCount = provider['reviews_count'] ?? provider['reviewsCount'] ?? 0;
    final priceMin = provider['price_min'] ?? 'N/A';
    final category = provider['category'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppConstants.ink3,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isTop ? AppConstants.ok.withOpacity(0.3) : AppConstants.line),
      ),
      child: Row(
        children: [
          // Avatar with initials
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: isTop ? AppConstants.ok.withOpacity(0.2) : AppConstants.ink4,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: isTop ? AppConstants.ok : AppConstants.line),
            ),
            child: Center(
              child: Text(initials,
                  style: GoogleFonts.dmSans(
                      color: isTop ? AppConstants.ok : AppConstants.textMid,
                      fontSize: 12, fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(name,
                          style: GoogleFonts.dmSans(
                              color: AppConstants.textHi,
                              fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                    if (isTop)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppConstants.ok.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: AppConstants.ok),
                        ),
                        child: Text('TOP PICK',
                            style: GoogleFonts.dmMono(color: AppConstants.ok, fontSize: 7)),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text('$rating ★',
                        style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 9)),
                    const SizedBox(width: 4),
                    Text('($reviewCount) · $category',
                        style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 9)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                score.toStringAsFixed(2),
                style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              Text('score',
                  style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 8)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () {
                  if (isTop) _bookProvider(context, provider, booking);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isTop ? AppConstants.primaryRed : AppConstants.ink4,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: isTop ? AppConstants.primaryRed : AppConstants.line),
                  ),
                  child: Text(
                    isTop ? 'View Receipt' : 'PKR $priceMin',
                    style: GoogleFonts.dmSans(
                        color: isTop ? Colors.white : AppConstants.textMid,
                        fontSize: 9, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, Map<String, dynamic>? booking) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 36, color: AppConstants.textLow),
            const SizedBox(height: 12),
            Text('No providers found',
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 4),
            Text('The booking may have been processed directly.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/booking'),
              child: const Text('View Booking'),
            ),
          ],
        ),
      ),
    );
  }

  void _bookProvider(BuildContext context, Map<String, dynamic> provider,
      Map<String, dynamic>? booking) {
    final repo = BookingRepository();
    repo.selectedProvider = provider['name']?.toString();
    Navigator.pushReplacementNamed(context, '/booking');
  }

  String _formatServiceLabel(String serviceType) {
    final map = {
      'ac_tech': 'AC Technicians',
      'plumber': 'Plumbers',
      'electrician': 'Electricians',
      'carpenter': 'Carpenters',
      'painter': 'Painters',
      'car_mechanic': 'Car Mechanics',
      'bike_mechanic': 'Bike Mechanics',
      'doctor': 'Doctors',
      'home_tutor': 'Home Tutors',
      'beautician': 'Beauticians',
      'barber': 'Barbers',
      'laundry': 'Laundry Services',
      'house_cleaner': 'House Cleaners',
      'refrigerator': 'Refrigerator Repair',
      'washing_machine': 'Washing Machine Repair',
      'pest_control': 'Pest Control',
    };
    return map[serviceType] ?? serviceType.replaceAll('_', ' ').toUpperCase();
  }
}
