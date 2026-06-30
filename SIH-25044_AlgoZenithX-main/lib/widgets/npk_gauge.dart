import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/agricultural_colors.dart';

class NPKGaugeWidget extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final double optimalLow;
  final double optimalHigh;

  const NPKGaugeWidget({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.optimalLow,
    required this.optimalHigh,
  });

  Color _getColor() {
    if (value < optimalLow) {
      return AgriculturalColors.criticalRed; // Low - Critical
    } else if (value > optimalHigh) {
      return AgriculturalColors.warningOrange; // High - Warning
    } else {
      return AgriculturalColors.healthyGreen; // Optimal
    }
  }

  String _getStatus() {
    if (value < optimalLow) {
      return "Low";
    } else if (value > optimalHigh) {
      return "High";
    } else {
      return "Optimal";
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalizedValue = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final color = _getColor();
    final status = _getStatus();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AgriculturalColors.warmOffWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AgriculturalColors.soilGrey,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Gauge background
                SizedBox(
                  height: 100,
                  width: 100,
                  child: CircularProgressIndicator(
                    value: normalizedValue,
                    strokeWidth: 12,
                    backgroundColor: AgriculturalColors.lightGrey,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                // Value display
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      value.toStringAsFixed(0),
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      status,
                      style: GoogleFonts.openSans(
                        fontSize: 11,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Optimal range indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AgriculturalColors.healthyGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                "Optimal: ${optimalLow.toStringAsFixed(0)}-${optimalHigh.toStringAsFixed(0)}",
                style: GoogleFonts.openSans(
                  fontSize: 10,
                  color: AgriculturalColors.mediumGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

