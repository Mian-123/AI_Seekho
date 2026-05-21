import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _selectedFilter = 0; // 0 = All, 1 = Past, 2 = In Progress
  
  List<dynamic> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isLoading = false);
        return;
      }
      // Query Firestore directly - works regardless of backend auth state
      final snapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('user_id', whereIn: [user.uid, 'demo-user'])
          .orderBy('created_at', descending: true)
          .get();
      final bookings = snapshot.docs.map((d) => d.data()).toList();
      if (mounted) setState(() { _bookings = bookings; _isLoading = false; });
    } catch (e) {
      // Fallback: try without orderBy in case index doesn't exist
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) { setState(() => _isLoading = false); return; }
        final snapshot = await FirebaseFirestore.instance
            .collection('bookings')
            .where('user_id', whereIn: [user.uid, 'demo-user'])
            .get();
        final bookings = snapshot.docs.map((d) => d.data()).toList();
        if (mounted) setState(() { _bookings = bookings; _isLoading = false; });
      } catch (_) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          _buildFilters(),
          const Divider(color: AppConstants.lineSoft, height: 1),
          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryRed))
                : _bookings.isEmpty 
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) => _buildBookingCard(_bookings[index]),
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
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('My Bookings', style: Theme.of(context).textTheme.bodyLarge),
                Text('${_bookings.length} total', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          GestureDetector(
            onTap: _loadBookings,
            child: Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppConstants.ink3,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppConstants.line),
              ),
              child: const Icon(Icons.refresh, size: 15, color: AppConstants.textMid),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          _filterChip('All', 0),
          const SizedBox(width: 8),
          _filterChip('Past', 1),
          const SizedBox(width: 8),
          _filterChip('In Progress', 2),
        ],
      ),
    );
  }

  Widget _filterChip(String label, int index) {
    final bool isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppConstants.primaryRed : AppConstants.ink3,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppConstants.redHi : AppConstants.lineSoft),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmSans(
            color: isSelected ? Colors.white : AppConstants.textMid,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Text(
        'No bookings found',
        style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 13),
      ),
    );
  }

  Widget _buildBookingCard(dynamic b) {
    final status = (b['status'] ?? '').toString().toLowerCase();
    final bool isConfirmed = status == 'confirmed';
    final bool isInProgress = status == 'in progress';

    // Simple filter matching
    if (_selectedFilter == 1 && status != 'completed') return const SizedBox.shrink();
    if (_selectedFilter == 2 && (status == 'completed')) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppConstants.ink3,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppConstants.lineSoft),
            ),
            child: Icon(Icons.handyman, size: 18, color: isConfirmed ? AppConstants.ok : AppConstants.textMid),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      b['service_type'] ?? 'Service',
                      style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isConfirmed ? AppConstants.okPale : AppConstants.warnPale,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        (b['status'] ?? 'PENDING').toString().toUpperCase(),
                        style: GoogleFonts.dmMono(
                          color: isConfirmed ? AppConstants.ok : AppConstants.warn,
                          fontSize: 8, fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  b['provider_id'] ?? 'Provider',
                  style: GoogleFonts.dmSans(color: AppConstants.textMid, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Text(
                  b['booking_id'] ?? '#BK-XXXX-XXXXX',
                  style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
