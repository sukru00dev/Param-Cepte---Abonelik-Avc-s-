import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/category.dart';

class PieChartWidget extends StatelessWidget {
  final Map<SubscriptionCategory, double> expensesByCategory;

  const PieChartWidget({super.key, required this.expensesByCategory});

  @override
  Widget build(BuildContext context) {
    if (expensesByCategory.isEmpty) {
      return SizedBox.shrink();
    }

    final total = expensesByCategory.values.reduce((a, b) => a + b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF16213E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: _buildSections(total),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ..._buildLegend(context),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildSections(double total) {
    return expensesByCategory.entries.map((entry) {
      final category = entry.key;
      final percentage = (entry.value / total * 100);
      final color = category.gradientColors.first;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  List<Widget> _buildLegend(BuildContext context) {
    return expensesByCategory.entries.map((entry) {
      final category = entry.key;
      final color = category.gradientColors.first;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                category.getLocalizedName(context),
                style: GoogleFonts.poppins(color: Colors.white70),
              ),
            ),
            Text(
              '₺${entry.value.toStringAsFixed(2)}',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
