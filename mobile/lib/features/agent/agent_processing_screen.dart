import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';
import '../../services/api_service.dart';
import '../../services/socket_service.dart';
import '../../services/booking_repository.dart';

class AgentProcessingScreen extends StatefulWidget {
  final String userInput;
  final String? userLocation;
  const AgentProcessingScreen({super.key, required this.userInput, this.userLocation});

  @override
  State<AgentProcessingScreen> createState() => _AgentProcessingScreenState();
}

class _AgentProcessingScreenState extends State<AgentProcessingScreen> {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();
  final BookingRepository _repo = BookingRepository();

  // Must match backend agentName values exactly
  final List<String> _agentOrder = [
    'IntentAgent',
    'DiscoveryAgent',
    'RankingAgent',
    'BookingAgent',
    'FollowUpAgent',
  ];

  // Display labels for the UI
  final List<String> _agentLabels = [
    'Intent Agent',
    'Discovery Agent',
    'Ranking Agent',
    'Booking Agent',
    'Follow-Up Agent',
  ];

  List<Map<String, dynamic>> _traces = [];
  String _activeAgent = 'IntentAgent';
  bool _isPipelineComplete = false;
  bool _hasError = false;
  String _errorMsg = '';
  final Stopwatch _sw = Stopwatch();

  StreamSubscription? _stepSub;
  StreamSubscription? _completeSub;

  @override
  void initState() {
    super.initState();
    _repo.reset();
    _sw.start();
    _initPipeline();
  }

  void _initPipeline() {
    _socket.connect();

    _stepSub = _socket.agentStepStream.listen((event) {
      if (!mounted) return;
      setState(() {
        if (event['type'] == 'start') {
          final data = event['data'];
          _activeAgent = (data is Map ? data['agentName'] : null) ?? _activeAgent;
        } else if (event['type'] == 'complete') {
          final data = event['data'];
          if (data is Map<String, dynamic>) {
            _traces.add(data);
            _repo.agentTraces = List.from(_traces);
          }
        } else if (event['type'] == 'error') {
          _hasError = true;
          _errorMsg = event['data']?.toString() ?? 'Unknown error';
        }
      });
    });

    _completeSub = _socket.pipelineCompleteStream.listen((event) {
      if (!mounted) return;
      _sw.stop();
      _repo.totalDurationSec = _sw.elapsedMilliseconds / 1000;

      // Parse booking + providers from event
      if (event['booking'] is Map<String, dynamic>) {
        _repo.lastBooking = Map<String, dynamic>.from(event['booking']);
      }
      if (event['providers'] is List) {
        _repo.providers = List<Map<String, dynamic>>.from(
          (event['providers'] as List).map((p) => Map<String, dynamic>.from(p)),
        );
      }
      // Also capture traces from the pipeline:complete event if present
      if (event['traces'] is List && (event['traces'] as List).isNotEmpty) {
        final tracesRaw = event['traces'] as List;
        _traces = tracesRaw
            .map((t) => t is Map<String, dynamic> ? t : Map<String, dynamic>.from(t as Map))
            .toList();
        _repo.agentTraces = List.from(_traces);
      }

      setState(() => _isPipelineComplete = true);

      // Navigate to provider results if we have providers, else straight to booking
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted) return;
        if (_repo.providers.isNotEmpty) {
          Navigator.pushReplacementNamed(context, '/providers');
        } else {
          Navigator.pushReplacementNamed(context, '/booking');
        }
      });
    });

    // Fire the request
    _api.processAgentRequest(widget.userInput, userLocation: widget.userLocation).then((data) {
      // If socket already completed, skip
      if (_isPipelineComplete) return;

      // Backend returns: { success: true, data: { status, result: { booking, providers, ... }, traces } }
      final outer = data;
      final innerData = outer['data'] ?? outer; // handle both wrapped & unwrapped
      final result = innerData['result'] ?? innerData;
      final tracesList = innerData['traces'] ?? result['traces'];

      if (innerData['status'] == 'SUCCESS' || outer['success'] == true) {
        if (!mounted) return;
        _sw.stop();
        _repo.totalDurationSec = _sw.elapsedMilliseconds / 1000;

        // Extract booking
        final bookingRaw = result['booking'];
        if (bookingRaw is Map<String, dynamic>) {
          _repo.lastBooking = bookingRaw;
        } else if (bookingRaw is Map) {
          _repo.lastBooking = Map<String, dynamic>.from(bookingRaw);
        }

        // Extract providers (from result.providers or result.discovery.providers)
        final providersRaw = result['providers'] ??
            (result['discovery'] is Map ? result['discovery']['providers'] : null);
        if (providersRaw is List) {
          _repo.providers = providersRaw
              .map((p) => p is Map<String, dynamic> ? p : Map<String, dynamic>.from(p as Map))
              .toList();
        }

        // Extract traces
        if (tracesList is List) {
          setState(() {
            _traces = tracesList
                .map((t) => t is Map<String, dynamic> ? t : Map<String, dynamic>.from(t as Map))
                .toList();
            _isPipelineComplete = true;
          });
          _repo.agentTraces = List.from(_traces);
        } else {
          setState(() => _isPipelineComplete = true);
        }

        Future.delayed(const Duration(milliseconds: 800), () {
          if (!mounted) return;
          if (_repo.providers.isNotEmpty) {
            Navigator.pushReplacementNamed(context, '/providers');
          } else {
            Navigator.pushReplacementNamed(context, '/booking');
          }
        });
      }
    }).catchError((e) {
      if (mounted) setState(() { _hasError = true; _errorMsg = e.toString(); });
    });
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    _completeSub?.cancel();
    super.dispose();
  }

  String _stepState(String agent) {
    if (_traces.any((t) => t['agentName'] == agent)) return 'done';
    if (_activeAgent == agent && !_isPipelineComplete) return 'act';
    return 'wait';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.ink,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildUserBubble(),
            if (_hasError)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppConstants.redMid,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppConstants.primaryRed),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 14, color: AppConstants.redHi),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMsg.isEmpty ? 'Pipeline error occurred' : _errorMsg,
                        style: GoogleFonts.dmSans(color: AppConstants.redPale, fontSize: 9),
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            _buildPipelineHeader(),
            _buildStepsTracker(),
            Expanded(child: _buildAgentCards()),
          ],
        ),
      ),
    );
  }


  // ── Top bar ─────────────────────────────────────────────────────────────────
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
                Text('Processing',
                    style: Theme.of(context).textTheme.bodyLarge),
                Text('5 agents · live pipeline',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (_isPipelineComplete)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppConstants.okPale,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppConstants.ok),
              ),
              child: Text(
                '${_repo.totalDurationSec.toStringAsFixed(1)}s total',
                style: GoogleFonts.dmMono(color: AppConstants.ok, fontSize: 9),
              ),
            )
          else
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppConstants.ink3, borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppConstants.line),
              ),
              child: const Icon(Icons.timer_outlined, size: 14, color: AppConstants.textMid),
            ),
        ],
      ),
    );
  }

  // ── User request bubble ──────────────────────────────────────────────────────
  Widget _buildUserBubble() {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppConstants.redMid,
        border: Border.all(color: AppConstants.primaryRed),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12), topRight: Radius.circular(12),
          bottomLeft: Radius.circular(4), bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle, border: Border.all(color: AppConstants.redHi),
                ),
              ),
              const SizedBox(width: 4),
              Text('Roman Urdu detected',
                  style: GoogleFonts.dmMono(color: AppConstants.redPale, fontSize: 8)),
            ],
          ),
          const SizedBox(height: 5),
          Text(widget.userInput,
              style: GoogleFonts.dmSans(color: AppConstants.textHi, fontSize: 11)),
        ],
      ),
    );
  }

  // ── Pipeline header ─────────────────────────────────────────────────────────
  Widget _buildPipelineHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('PIPELINE',
              style: GoogleFonts.dmMono(
                  color: AppConstants.textLow, fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 0.6)),
          Text('${_traces.length} / 5 complete',
              style: GoogleFonts.dmMono(color: AppConstants.textMute, fontSize: 9)),
        ],
      ),
    );
  }

  // ── 5-step horizontal tracker ────────────────────────────────────────────────
  Widget _buildStepsTracker() {
    final labels = ['Intent', 'Discover', 'Rank', 'Book', 'Follow'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        children: List.generate(5, (i) {
          final state = _stepState(_agentOrder[i]);
          return _buildStep(labels[i], state, i + 1, isFirst: i == 0, isLast: i == 4);
        }),
      ),
    );
  }

  Widget _buildStep(String label, String state, int num,
      {bool isFirst = false, bool isLast = false}) {
    Color dotColor;
    Color textColor;
    Widget dotChild;

    if (state == 'done') {
      dotColor = AppConstants.primaryRed;
      textColor = AppConstants.textLow;
      dotChild = const Icon(Icons.check, size: 10, color: Colors.white);
    } else if (state == 'act') {
      dotColor = AppConstants.ink3;
      textColor = AppConstants.redHi;
      dotChild = _pulseDot(num.toString());
    } else {
      dotColor = AppConstants.ink3;
      textColor = AppConstants.textMute;
      dotChild = Text(num.toString(),
          style: GoogleFonts.dmMono(color: AppConstants.textMute, fontSize: 7));
    }

    return Expanded(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 1,
                  color: isFirst ? Colors.transparent
                      : (state == 'wait' ? AppConstants.line : AppConstants.primaryRed),
                ),
              ),
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                  border: state != 'done'
                      ? Border.all(
                          color: state == 'act' ? AppConstants.redHi : AppConstants.line)
                      : null,
                ),
                child: Center(child: dotChild),
              ),
              Expanded(
                child: Container(
                  height: 1,
                  color: isLast ? Colors.transparent
                      : (state == 'done' ? AppConstants.primaryRed : AppConstants.line),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(label,
              style: GoogleFonts.dmSans(
                  color: textColor, fontSize: 7.5, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _pulseDot(String label) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.5, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: Text(label,
          style: GoogleFonts.dmMono(color: AppConstants.redHi, fontSize: 7)),
    );
  }

  // ── Agent cards ─────────────────────────────────────────────────────────────
  Widget _buildAgentCards() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      itemCount: _agentOrder.length,
      separatorBuilder: (_, __) => const SizedBox(height: 5),
      itemBuilder: (_, i) => _buildAgentCard(_agentOrder[i], _agentLabels[i]),
    );
  }

  Widget _buildAgentCard(String name, String displayName) {
    final trace = _traces.where((t) => t['agentName'] == name).firstOrNull;
    final state = _stepState(name);

    final leftBar = state == 'done'
        ? AppConstants.primaryRed
        : (state == 'act' ? AppConstants.redHi : AppConstants.line);
    final border = state == 'act' ? AppConstants.redMid : AppConstants.lineSoft;
    final nameColor = state == 'wait'
        ? AppConstants.textLow
        : (state == 'act' ? AppConstants.redHi : AppConstants.textHi);

    return Container(
      decoration: BoxDecoration(
        color: AppConstants.ink3,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: leftBar,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12), bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6, height: 6,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: leftBar),
                          ),
                          const SizedBox(width: 6),
                          Text(displayName,
                              style: GoogleFonts.dmSans(
                                  color: nameColor, fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      if (trace != null)
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppConstants.ink4, borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppConstants.line),
                              ),
                              child: Text('${trace['durationMs']}ms',
                                  style: GoogleFonts.dmMono(
                                      color: AppConstants.textLow, fontSize: 8)),
                            ),
                            const SizedBox(width: 5),
                            const Icon(Icons.check_circle_outline,
                                size: 14, color: AppConstants.primaryRed),
                          ],
                        )
                      else if (state == 'act')
                        const Icon(Icons.access_time, size: 14, color: AppConstants.redHi),
                    ],
                  ),
                  if (trace != null && trace['output'] is Map) ...[
                    const SizedBox(height: 6),
                    ...(trace['output'] as Map).entries.take(4).map(
                          (e) => _jsonRow(e.key.toString(), e.value.toString(),
                              isNum: e.value is num),
                        ),
                  ] else if (state == 'act') ...[
                    const SizedBox(height: 6),
                    Container(width: 180, height: 7,
                        decoration: BoxDecoration(color: AppConstants.ink4, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 4),
                    Container(width: 120, height: 7,
                        decoration: BoxDecoration(color: AppConstants.ink4, borderRadius: BorderRadius.circular(2))),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _jsonRow(String key, String value, {bool isNum = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        text: TextSpan(
          style: GoogleFonts.dmMono(fontSize: 8.5, height: 1.7),
          children: [
            TextSpan(text: '$key: ', style: const TextStyle(color: AppConstants.redHi)),
            TextSpan(
              text: '"$value"',
              style: TextStyle(
                  color: isNum ? AppConstants.gold : AppConstants.textMid),
            ),
          ],
        ),
      ),
    );
  }
}
