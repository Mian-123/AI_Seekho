import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/constants.dart';
import '../../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  final bool isTab;
  const HomeScreen({super.key, this.isTab = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  final ApiService _api = ApiService();

  int _selectedCategory = 0;
  List<dynamic> _recentBookings = [];
  bool _loadingBookings = true;
  String _address = 'Loading...';
  String _userInitials = '?';

  // ── Quick request suggestions ───────────────────────────────────────────────
  final List<Map<String, String>> _quickRequests = [
    {'text': 'AC technician in G-13, kal subah', 'sub': 'G-13 · tomorrow 9 AM · urgent'},
    {'text': 'Bijli mistri chahiye aaj shaam G-10', 'sub': 'G-10 · today 5 PM'},
    {'text': 'Plumber needed in F-8, right now', 'sub': 'F-8 · urgent'},
    {'text': 'Carpenter for furniture repair in E-11', 'sub': 'E-11 · flexible timing'},
    {'text': 'Car mechanic near G-9, engine noise', 'sub': 'G-9 · ASAP'},
  ];

  @override
  void initState() {
    super.initState();
    _loadRecentBookings();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    // Get initials from display name
    final name = user.displayName ?? '';
    final parts = name.trim().split(' ');
    final initials = parts.length >= 2
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : name.isNotEmpty ? name[0].toUpperCase() : '?';
    // Get address from Firestore
    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if (mounted) {
      setState(() {
        _userInitials = initials;
        _address = doc.data()?['address'] ?? 'Set your location';
      });
    }
  }

  Future<void> _loadRecentBookings() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) { setState(() => _loadingBookings = false); return; }
      final snapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('user_id', whereIn: [user.uid, 'demo-user'])
          .get();
      final bookings = snapshot.docs.map((d) => d.data() as Map<String, dynamic>).toList();
      if (mounted) setState(() { _recentBookings = bookings; _loadingBookings = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingBookings = false);
    }
  }

  void _submitRequest([String? text]) {
    final input = (text ?? _controller.text).trim();
    if (input.isEmpty) return;
    Navigator.pushNamed(context, '/processing', arguments: {
      'input': input,
      'location': _address == 'Set your location' || _address == 'Loading...' ? null : _address,
    });
    _controller.clear();
  }

  void _tapCategory(int index) {
    setState(() => _selectedCategory = index);
    final query = AppConstants.services[index]['query'] as String;
    _controller.text = 'I need a $query';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          const Divider(color: AppConstants.lineSoft, height: 1),
          _buildHero(),
          const Divider(color: AppConstants.lineSoft, height: 1),
          _buildCategoryChips(),
          const Divider(color: AppConstants.lineSoft, height: 1),
          Expanded(child: _buildBody()),
          _buildInputBar(),
        ],
      ),
    );
    if (widget.isTab) return body;
    return Scaffold(backgroundColor: AppConstants.ink, body: body);
  }

  // ── Top bar ─────────────────────────────────────────────────────────────────
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Good morning', style: Theme.of(context).textTheme.bodyLarge),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 10, color: AppConstants.textLow),
                  const SizedBox(width: 2),
                  Text(_address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ],
          ),
          Row(
            children: [
              _iconBtn(
                widget.isTab ? Icons.menu : Icons.notifications_none,
                onTap: () {
                  if (widget.isTab) {
                    Scaffold.of(context).openDrawer();
                  } else {
                    Navigator.pushNamed(context, '/notifications');
                  }
                },
              ),
              const SizedBox(width: 8),
              _avatar(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: AppConstants.ink3,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppConstants.line),
        ),
        child: Icon(icon, size: 15, color: AppConstants.textMid),
      ),
    );
  }

  Widget _avatar() {
    return Container(
      width: 32, height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppConstants.redMid,
        border: Border.all(color: AppConstants.primaryRed, width: 1),
      ),
      child: Center(
        child: Text(_userInitials,
            style: GoogleFonts.dmSans(
              color: AppConstants.redPale, fontSize: 10, fontWeight: FontWeight.w700,
            )),
      ),
    );
  }

  // ── Hero ─────────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.instrumentSerif(
                color: AppConstants.textHi, fontSize: 22, height: 1.2,
              ),
              children: [
                const TextSpan(text: 'What service\ndo you '),
                TextSpan(
                  text: 'need today?',
                  style: GoogleFonts.instrumentSerif(
                    color: AppConstants.redHi, fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text('Ask in Urdu, English, or Roman Urdu',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  // ── Category chips (16 services, horizontally scrollable) ───────────────────
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        itemCount: AppConstants.services.length,
        itemBuilder: (context, i) {
          final svc = AppConstants.services[i];
          final selected = i == _selectedCategory;
          return GestureDetector(
            onTap: () => _tapCategory(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppConstants.primaryRed : AppConstants.ink2,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected ? AppConstants.redHi : AppConstants.line,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  svc.containsKey('image') && svc['image'] != null
                      ? Image.asset(
                          svc['image'] as String,
                          width: 14,
                          height: 14,
                          color: selected ? Colors.white : AppConstants.textMid,
                        )
                      : Icon(
                          svc['icon'] as IconData,
                          size: 14,
                          color: selected ? Colors.white : AppConstants.textMid,
                        ),
                  const SizedBox(width: 5),
                  Text(svc['label'] as String,
                      style: GoogleFonts.dmSans(
                        color: selected ? Colors.white : AppConstants.textMid,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Main scrollable body ─────────────────────────────────────────────────────
  Widget _buildBody() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      children: [
        // Quick requests section
        _sectionLabel('QUICK REQUESTS'),
        const SizedBox(height: 8),
        ..._quickRequests.map((r) => _buildQuickRequest(r['text']!, r['sub']!)),

        const SizedBox(height: 20),

        // Recent bookings section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionLabel('RECENT BOOKINGS'),
            GestureDetector(
              onTap: _loadRecentBookings,
              child: const Icon(Icons.refresh, size: 12, color: AppConstants.textLow),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_loadingBookings)
          _shimmerRow()
        else if (_recentBookings.isEmpty)
          _emptyBookings()
        else
          ..._recentBookings.take(4).map((b) => _buildBookingRow(b)),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.dmMono(
        color: AppConstants.textLow, fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 0.8,
      ),
    );
  }

  Widget _buildQuickRequest(String title, String sub) {
    return GestureDetector(
      onTap: () => _submitRequest(title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        decoration: BoxDecoration(
          color: AppConstants.ink3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppConstants.lineSoft),
        ),
        child: Row(
          children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: AppConstants.redMid,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppConstants.primaryRed),
              ),
              child: const Icon(Icons.flash_on_outlined, size: 13, color: AppConstants.redPale),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: GoogleFonts.dmSans(
                          color: AppConstants.textHi, fontSize: 10, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 1),
                  Text(sub,
                      style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 9)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 10, color: AppConstants.textLow),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingRow(dynamic booking) {
    final b = booking as Map<String, dynamic>;
    final isConfirmed = (b['status'] ?? '').toString().toLowerCase() == 'confirmed';
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppConstants.ink3,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppConstants.line),
      ),
      child: Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: AppConstants.ink4,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.receipt_long_outlined, size: 13, color: AppConstants.textMid),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b['provider_id']?.toString() ?? 'Provider',
                  style: GoogleFonts.dmSans(
                      color: AppConstants.textHi, fontSize: 10, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${b['booking_id'] ?? ''} · ${b['service_type'] ?? ''}',
                  style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 8),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: isConfirmed ? AppConstants.okPale : AppConstants.warnPale,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 5, height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isConfirmed ? AppConstants.ok : AppConstants.warn,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  isConfirmed ? 'Active' : 'Pending',
                  style: GoogleFonts.dmMono(
                    color: isConfirmed ? AppConstants.ok : AppConstants.warn,
                    fontSize: 8, fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shimmerRow() {
    return Container(
      height: 48,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: AppConstants.ink3,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppConstants.lineSoft),
      ),
    );
  }

  Widget _emptyBookings() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      alignment: Alignment.center,
      child: Text('No bookings yet. Book your first service!',
          style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 10)),
    );
  }

  // ── Chat input bar ─────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppConstants.lineSoft)),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        decoration: BoxDecoration(
          color: AppConstants.ink3,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppConstants.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onSubmitted: (_) => _submitRequest(),
                style: GoogleFonts.dmSans(
                    color: AppConstants.textHi, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Type your request in any language...',
                  hintStyle: GoogleFonts.dmSans(
                      color: AppConstants.textLow, fontSize: 11),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppConstants.ink4,
                border: Border.all(color: AppConstants.line),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text('UR',
                  style: GoogleFonts.dmMono(
                      color: AppConstants.textLow, fontSize: 8)),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _submitRequest,
              child: Container(
                width: 34, height: 34,
                decoration: BoxDecoration(
                  color: AppConstants.primaryRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_forward,
                    color: Colors.white, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
