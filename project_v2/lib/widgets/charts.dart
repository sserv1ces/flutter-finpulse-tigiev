import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/finance_models.dart';

class ExpenseDonutChart extends StatelessWidget {
  final List<CategoryStat> stats;
  final double totalExpense;

  const ExpenseDonutChart({
    required this.stats,
    required this.totalExpense,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'Недостаточно данных по расходам',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SizedBox(
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(190, 190),
            painter: _DonutPainter(stats: stats),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Расходы',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 2),
              Text(
                formatRub(totalExpense),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<CategoryStat> stats;

  _DonutPainter({required this.stats});

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 26;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);

    double startAngle = -math.pi / 2;
    const double gap = 0.035;

    for (final stat in stats) {
      final sweep = math.max(0.02, stat.share * 2 * math.pi - gap);
      final paint = Paint()
        ..color = stat.category.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(arcRect, startAngle, sweep, false, paint);
      startAngle += stat.share * 2 * math.pi;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.stats != stats;
}

class WeeklyBarChart extends StatelessWidget {
  final List<DailySpendingPoint> points;

  const WeeklyBarChart({required this.points, super.key});

  @override
  Widget build(BuildContext context) {
    final maxVal = points.fold<double>(
      0,
      (prev, p) => p.amount > prev ? p.amount : prev,
    );
    final primary = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 165,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: points.map((p) {
          final ratio = maxVal <= 0 ? 0.0 : (p.amount / maxVal);
          final barHeight = 14.0 + ratio * 96.0;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  p.amount > 0 ? '${(p.amount / 1000).toStringAsFixed(1)}k' : '',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  width: 20,
                  height: p.amount > 0 ? barHeight : 6,
                  decoration: BoxDecoration(
                    color: p.amount > 0 ? primary : Colors.grey.withAlpha(70),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  shortWeekday(p.day.weekday),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
