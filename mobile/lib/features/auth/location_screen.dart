import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dio/dio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/constants.dart';

class LocationScreen extends StatefulWidget {
  final bool isEditMode;
  const LocationScreen({super.key, this.isEditMode = false});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Dio _dio = Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl));
  List<dynamic> _suggestions = [];
  bool _isSearching = false;
  bool _isLocating = false;
  String? _detectedAddress;

  @override
  void initState() {
    super.initState();
    // Auto-detect location when screen opens
    _detectCurrentLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Uses geolocator to get GPS position, then reverse-geocodes via backend
  Future<void> _detectCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Location permission is permanently denied. Please enable it in your browser/device settings.'),
            ),
          );
        }
        setState(() => _isLocating = false);
        return;
      }

      final Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Reverse geocode via our backend proxy (avoids CORS)
      final res = await _dio.get(
        '/maps/reverse-geocode',
        queryParameters: {'lat': pos.latitude, 'lng': pos.longitude},
      );

      final address = res.data['data']['address'] as String;
      if (mounted) {
        setState(() {
          _detectedAddress = address;
          _searchController.text = address;
          _suggestions = [];
          _isLocating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLocating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not detect location: $e')),
        );
      }
    }
  }

  Future<void> _onSearchChanged(String query) async {
    if (query.trim().length < 2) {
      setState(() => _suggestions = []);
      return;
    }
    setState(() => _isSearching = true);
    try {
      final res = await _dio.get(
        '/maps/autocomplete',
        queryParameters: {'input': query},
      );
      if (mounted) {
        setState(() {
          _suggestions = res.data['data'] as List<dynamic>;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _selectSuggestion(String placeId, String description) async {
    setState(() { _isSearching = true; _suggestions = []; });
    try {
      final res = await _dio.get(
        '/maps/place-details',
        queryParameters: {'place_id': placeId},
      );
      final data = res.data['data'];
      await _saveAndNavigate(
        address: data['address'] as String,
        lat: (data['lat'] as num).toDouble(),
        lng: (data['lng'] as num).toDouble(),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isSearching = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting location: $e')),
        );
      }
    }
  }

  Future<void> _confirmDetectedLocation() async {
    if (_detectedAddress == null) return;
    setState(() => _isLocating = true);
    try {
      final pos = await Geolocator.getCurrentPosition();
      await _saveAndNavigate(
        address: _detectedAddress!,
        lat: pos.latitude,
        lng: pos.longitude,
      );
    } catch (e) {
      setState(() => _isLocating = false);
    }
  }

  Future<void> _saveAndNavigate({
    required String address,
    required double lat,
    required double lng,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'address': address,
      'lat': lat,
      'lng': lng,
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (mounted) {
      if (widget.isEditMode) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink,
      appBar: AppBar(
        backgroundColor: AppConstants.ink,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: widget.isEditMode
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: AppConstants.textHi),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(
          widget.isEditMode ? 'Change Address' : 'Set Your Location',
          style: GoogleFonts.dmSans(
            color: AppConstants.textHi,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(color: AppConstants.lineSoft, height: 1),

            // ── Header ────────────────────────────────────────────────
            if (!widget.isEditMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Where do you need service?',
                      style: GoogleFonts.dmSans(
                        color: AppConstants.textHi,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'We\'ll match you with the nearest workers.',
                      style: GoogleFonts.dmSans(
                        color: AppConstants.textMid,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // ── Auto-detected location card ───────────────────────────
            if (_isLocating)
              _buildDetectingCard()
            else if (_detectedAddress != null && _suggestions.isEmpty && _searchController.text == _detectedAddress)
              _buildDetectedCard(),

            // ── Search bar ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OR SEARCH MANUALLY',
                    style: GoogleFonts.dmMono(
                      color: AppConstants.textLow,
                      fontSize: 9,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: GoogleFonts.dmSans(color: AppConstants.textHi),
                    decoration: InputDecoration(
                      hintText: 'Type street, area or city...',
                      hintStyle: GoogleFonts.dmSans(color: AppConstants.textLow),
                      prefixIcon: const Icon(Icons.search, color: AppConstants.textMid, size: 20),
                      suffixIcon: _isSearching
                          ? const Padding(
                              padding: EdgeInsets.all(14.0),
                              child: SizedBox(
                                width: 16, height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppConstants.primaryRed),
                              ),
                            )
                          : _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18, color: AppConstants.textLow),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() { _suggestions = []; _detectedAddress = null; });
                                    _detectCurrentLocation();
                                  },
                                )
                              : null,
                      filled: true,
                      fillColor: AppConstants.ink2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppConstants.primaryRed, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Suggestions list ─────────────────────────────────────
            Expanded(
              child: _suggestions.isEmpty
                  ? _buildEmptyHint()
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, __) => const Divider(color: AppConstants.lineSoft, height: 1),
                      itemBuilder: (context, i) {
                        final s = _suggestions[i];
                        final main = s['structured_formatting']?['main_text'] ?? s['description'] ?? '';
                        final secondary = s['structured_formatting']?['secondary_text'] ?? '';
                        return InkWell(
                          onTap: () => _selectSuggestion(s['place_id'], s['description'] ?? ''),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                            child: Row(
                              children: [
                                Container(
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(
                                    color: AppConstants.ink3,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.place_outlined, size: 18, color: AppConstants.primaryRed),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(main,
                                          style: GoogleFonts.dmSans(
                                              color: AppConstants.textHi,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500)),
                                      if (secondary.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(secondary,
                                            style: GoogleFonts.dmSans(
                                                color: AppConstants.textLow, fontSize: 11)),
                                      ],
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 12, color: AppConstants.textLow),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectingCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppConstants.ink2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppConstants.primaryRed.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: AppConstants.primaryRed),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Detecting your current location...',
                style: GoogleFonts.dmSans(color: AppConstants.textMid, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetectedCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppConstants.ink2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppConstants.primaryRed.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.my_location, size: 16, color: AppConstants.primaryRed),
                const SizedBox(width: 8),
                Text(
                  'Current Location',
                  style: GoogleFonts.dmMono(
                    color: AppConstants.primaryRed,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _detectedAddress!,
              style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 13),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLocating ? null : _confirmDetectedLocation,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  'Use This Location',
                  style: GoogleFonts.dmSans(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHint() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search, size: 40, color: AppConstants.textLow),
          const SizedBox(height: 10),
          Text(
            'Type to search for your area',
            style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'e.g. "G-13 Islamabad" or "DHA Lahore"',
            style: GoogleFonts.dmSans(color: AppConstants.textLow, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
