import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants.dart';

class AgentStepCard extends StatelessWidget {
  final String agentName;
  final String status; // 'processing', 'complete', 'error'
  final Map<String, dynamic>? output;

  const AgentStepCard({
    super.key,
    required this.agentName,
    required this.status,
    this.output,
  });

  @override
  Widget build(BuildContext context) {
    final isComplete = status == 'complete';
    final isError = status == 'error';
    final barColor = isComplete ? AppConstants.primaryRed : (isError ? AppConstants.redHi : AppConstants.line);
    final nameColor = isComplete ? AppConstants.textHi : (isError ? AppConstants.redHi : AppConstants.textLow);

    return Container(
      decoration: BoxDecoration(
        color: AppConstants.ink3,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: status == 'processing' ? AppConstants.redMid : AppConstants.lineSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 3,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12), bottomLeft: Radius.circular(12),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isComplete ? Icons.check_circle_outline : isError ? Icons.error_outline : Icons.sync,
                        color: isComplete ? AppConstants.primaryRed : (isError ? AppConstants.redHi : AppConstants.textMid),
                        size: 14,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        agentName,
                        style: GoogleFonts.dmSans(color: nameColor, fontSize: 10, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  if (output != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      output.toString(),
                      style: GoogleFonts.dmMono(color: AppConstants.textLow, fontSize: 8.5),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
