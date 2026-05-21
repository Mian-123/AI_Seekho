import 'package:flutter/material.dart';
import '../core/constants.dart';
import 'package:google_fonts/google_fonts.dart';

class ProviderCard extends StatelessWidget {
  final bool isTopPick;
  final String name;
  final String initials;
  final String category;
  final double rating;
  final int reviewCount;
  final double score;
  final String priceMin;
  final String distance;
  final VoidCallback? onBook;

  const ProviderCard({
    super.key,
    this.isTopPick = false,
    this.name = 'Provider',
    this.initials = 'PV',
    this.category = 'Service',
    this.rating = 4.5,
    this.reviewCount = 0,
    this.score = 0.0,
    this.priceMin = 'N/A',
    this.distance = '—',
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isTopPick ? AppConstants.ink3 : AppConstants.ink2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTopPick ? AppConstants.ok.withAlpha(100) : AppConstants.line,
        ),
      ),
      child: Stack(
        children: [
          if (isTopPick)
            Positioned(
              top: 8, right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppConstants.ok.withAlpha(30),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppConstants.ok),
                ),
                child: Text(
                  'TOP PICK',
                  style: GoogleFonts.dmMono(color: AppConstants.ok, fontSize: 7, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: isTopPick ? AppConstants.ok.withAlpha(25) : AppConstants.ink4,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: isTopPick ? AppConstants.ok : AppConstants.line),
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: GoogleFonts.dmSans(
                            color: isTopPick ? AppConstants.ok : AppConstants.textMid,
                            fontSize: 12, fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 11, fontWeight: FontWeight.w600)),
                          Text('$category · $distance', style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 8.5)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(score.toStringAsFixed(2), style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 14, fontWeight: FontWeight.w700)),
                        Text('score', style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 7.5)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Row(children: List.generate(5, (i) => Icon(
                      i < rating.floor() ? Icons.star : Icons.star_border,
                      size: 10, color: AppConstants.gold,
                    ))),
                    const SizedBox(width: 4),
                    Text('$rating ($reviewCount)', style: GoogleFonts.dmMono(color: AppConstants.textMid, fontSize: 9)),
                    const Spacer(),
                    const Icon(Icons.location_on_outlined, size: 10, color: AppConstants.textLow),
                    const SizedBox(width: 2),
                    Text(distance, style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 9)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppConstants.lineSoft))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('PKR $priceMin', style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 10, fontWeight: FontWeight.w600)),
                      if (onBook != null)
                        GestureDetector(
                          onTap: onBook,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: isTopPick ? AppConstants.primaryRed : AppConstants.ink4,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: isTopPick ? AppConstants.primaryRed : AppConstants.line),
                            ),
                            child: Text(
                              'Book',
                              style: GoogleFonts.dmSans(
                                color: isTopPick ? Colors.white : AppConstants.textMid,
                                fontSize: 10, fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
