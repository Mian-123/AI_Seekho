import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants.dart';
import '../../services/booking_repository.dart';

class AgentTraceScreen extends StatefulWidget {
  final bool isTab;
  const AgentTraceScreen({super.key, this.isTab = false});

  @override
  State<AgentTraceScreen> createState() => _AgentTraceScreenState();
}

class _AgentTraceScreenState extends State<AgentTraceScreen> {
  final Set<int> _expanded = {0, 1, 2, 3, 4}; // all expanded by default

  @override
  Widget build(BuildContext context) {
    final repo = BookingRepository();
    final traces = repo.agentTraces;
    final totalSec = repo.totalDurationSec;

    final body = SafeArea(
      child: Column(
        children: [
          _buildTopBar(context, totalSec),
          _buildSummaryBadge(traces.length, totalSec),
          Expanded(
            child: traces.isEmpty
                ? _buildEmpty(context)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                    itemCount: traces.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) => _buildTraceCard(context, i, traces[i]),
                  ),
          ),
        ],
      ),
    );

    if (widget.isTab) return body;
    return Scaffold(backgroundColor: AppConstants.ink, body: body);
  }

  Widget _buildTopBar(BuildContext context, double totalSec) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  if (widget.isTab) {
                    Scaffold.of(context).openDrawer();
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppConstants.ink3, borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppConstants.line),
                  ),
                  child: Icon(
                    widget.isTab ? Icons.menu : Icons.arrow_back_ios_new, 
                    size: widget.isTab ? 16 : 13, 
                    color: AppConstants.textMid,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Agent Trace', style: Theme.of(context).textTheme.bodyLarge),
                    Text('Full pipeline log', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppConstants.goldPale,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppConstants.gold),
                ),
                child: Text(
                  '${totalSec.toStringAsFixed(1)}s total',
                  style: GoogleFonts.dmMono(color: AppConstants.gold, fontSize: 9, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: AppConstants.lineSoft, height: 1),
      ],
    );
  }

  Widget _buildSummaryBadge(int agentCount, double totalSec) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$agentCount agents · pipeline complete',
            style: GoogleFonts.dmSans(
                color: AppConstants.textHi, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppConstants.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppConstants.gold),
            ),
            child: Text(
              '${totalSec.toStringAsFixed(1)}s total',
              style: GoogleFonts.dmMono(
                  color: AppConstants.gold, fontSize: 10, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraceCard(BuildContext context, int index, Map<String, dynamic> trace) {
    final agentName = trace['agentName'] ?? trace['agent_name'] ?? 'Agent ${index + 1}';
    final durationMs = trace['durationMs'] ?? trace['duration_ms'] ?? 0;
    final output = trace['output'];
    final isExpanded = _expanded.contains(index);

    return Container(
      decoration: BoxDecoration(
        color: AppConstants.ink2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppConstants.line),
      ),
      child: Column(
        children: [
          // Card header
          GestureDetector(
            onTap: () {
              setState(() {
                if (isExpanded) _expanded.remove(index);
                else _expanded.add(index);
              });
            },
            child: Container(
              color: Colors.transparent,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Row(
                children: [
                  // Number badge
                  Container(
                    width: 22, height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppConstants.primaryRed,
                    ),
                    child: Center(
                      child: Text('${index + 1}',
                          style: GoogleFonts.dmMono(
                              color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Agent name
                  Expanded(
                    child: Text(agentName,
                        style: GoogleFonts.dmSans(
                            color: AppConstants.textHi, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),

                  // Duration
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppConstants.ink4, borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppConstants.line),
                    ),
                    child: Text('${durationMs}ms',
                        style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 8)),
                  ),
                  const SizedBox(width: 8),

                  // Expand/collapse
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 16, color: AppConstants.textLow,
                  ),
                ],
              ),
            ),
          ),

          // Expanded output
          if (isExpanded && output != null) ...[
            const Divider(color: AppConstants.lineSoft, height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _buildOutputRows(output),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildOutputRows(dynamic output) {
    if (output is! Map) {
      return [
        Text(output.toString(),
            style: GoogleFonts.dmMono(color: AppConstants.textMid, fontSize: 9)),
      ];
    }

    return (output as Map<Object?, Object?>).entries.map((e) {
      final key = e.key.toString();
      final value = e.value;
      final isNum = value is num;
      final isMap = value is Map;
      final isList = value is List;

      String displayVal;
      if (isMap) {
        displayVal = '{ ${(value).entries.take(2).map((x) => '${x.key}: ${x.value}').join(', ')} }';
      } else if (isList) {
        displayVal = '[${(value).take(2).join(', ')}...]';
      } else {
        displayVal = value.toString();
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: RichText(
          text: TextSpan(
            style: GoogleFonts.dmMono(fontSize: 9, height: 1.6),
            children: [
              TextSpan(text: '$key: ', style: const TextStyle(color: AppConstants.redHi)),
              TextSpan(
                text: isNum ? displayVal : '"$displayVal"',
                style: TextStyle(
                    color: isNum ? AppConstants.gold : AppConstants.textMid),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.analytics_outlined, size: 36, color: AppConstants.textLow),
          const SizedBox(height: 12),
          Text('No trace data yet', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          Text('Run a booking first to see agent traces.',
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () =>
                Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false),
            child: const Text('Go Home'),
          ),
        ],
      ),
    );
  }
}
