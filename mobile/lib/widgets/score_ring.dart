import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'package:moneymap_mobile/core/theme/app_theme.dart';
import 'package:moneymap_mobile/models/personal_finance_models.dart';

class ScoreRingCard extends StatelessWidget {
  final String title;
  final double? score;
  final String rankLabel;
  final String confidenceLabel;
  final bool isBusiness;

  const ScoreRingCard({
    super.key,
    required this.title,
    required this.score,
    required this.rankLabel,
    required this.confidenceLabel,
    this.isBusiness = false,
  });

  void _showInfo(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(
          'Calculated deterministically from a rolling 90-day window of your manual financial records. MoneyMap scores are personal/business discipline indicators and are not official credit scores.',
          style: TextStyle(color: p.secondaryText, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final badgeColor = isBusiness ? p.emerald : p.purple;

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.border),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.primaryText,
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _showInfo(context),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(
                    Icons.info_outline,
                    size: 18,
                    color: p.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 158,
            height: 158,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _ScoreRingPainter(
                  score: score,
                  palette: p,
                ),
                child: Center(
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: score == null ? '—' : score!.round().toString(),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: p.primaryText,
                        ),
                      ),
                      TextSpan(
                        text: ' /100',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: p.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: badgeColor.withValues(alpha: 0.35)),
            ),
            child: Text(
              rankLabel,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: badgeColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: p.warningBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.warningBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.warning_amber_rounded, size: 15, color: p.warningText),
                const SizedBox(width: 6),
                Text(
                  'Data Confidence: $confidenceLabel',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: p.warningText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Record transactions to calculate your financial score',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: p.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double? score;
  final MoneyMapPalette palette;

  _ScoreRingPainter({required this.score, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 18) / 2;
    const strokeWidth = 9.5;

    final trackPaint = Paint()
      ..color = palette.isDark
          ? palette.border
          : const Color(0xFFE5EAF3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Inner precision dial ticks
    final tickPaint = Paint()
      ..color = palette.isDark
          ? palette.border.withValues(alpha: 0.9)
          : const Color(0xFFCBD5E1)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    const tickCount = 36;
    final innerStart = radius - 14;
    final innerEnd = radius - 9;
    for (var i = 0; i < tickCount; i++) {
      final angle = (i / tickCount) * math.pi * 2 - math.pi / 2;
      final p1 = Offset(
        center.dx + math.cos(angle) * innerStart,
        center.dy + math.sin(angle) * innerStart,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * innerEnd,
        center.dy + math.sin(angle) * innerEnd,
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Inner thin ring
    final innerRingPaint = Paint()
      ..color = palette.isDark
          ? palette.border.withValues(alpha: 0.5)
          : const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, radius - 18, innerRingPaint);

    final sweepAngle = score == null
        ? math.pi * 1.48
        : (score!.clamp(0, 100) / 100.0) * math.pi * 2;

    final gradientPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [
          Color(0xFF4F46E5),
          Color(0xFF0EA5E9),
          Color(0xFF10B981),
          Color(0xFF8B5CF6),
          Color(0xFF4F46E5),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (score == null) {
      gradientPaint.colorFilter = null;
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      gradientPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.score != score || oldDelegate.palette.isDark != palette.isDark;
}

class FinancialLevelCard extends StatelessWidget {
  final FinancialLevelTier tier;
  final bool isBusiness;

  const FinancialLevelCard({
    super.key,
    required this.tier,
    this.isBusiness = false,
  });

  static Color _tierColor(int index) {
    return switch (index) {
      0 => const Color(0xFFCD7F32), // Bronze
      1 => const Color(0xFF94A3B8), // Silver
      2 => const Color(0xFFEAB308), // Gold
      3 => const Color(0xFF38BDF8), // Platinum
      _ => const Color(0xFF8B5CF6), // Diamond
    };
  }

  static IconData _tierIcon(int index) {
    return switch (index) {
      0 => Icons.shield_outlined,
      1 => Icons.workspace_premium_outlined,
      2 => Icons.workspace_premium_rounded,
      3 => Icons.auto_awesome_rounded,
      _ => Icons.diamond_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = MoneyMapPalette.of(context);
    final accent = _tierColor(tier.tierIndex);
    final icon = _tierIcon(tier.tierIndex);

    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
        boxShadow: p.isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBusiness ? 'Business Financial Level' : 'Personal Financial Level',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: p.primaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Based on Net Worth, Expenses & Budget',
                      style: TextStyle(fontSize: 11.5, color: p.secondaryText),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: accent.withValues(alpha: 0.55)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: accent),
                    const SizedBox(width: 5),
                    Text(
                      tier.name,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 5-Step Tier Progress Bar (Bronze -> Silver -> Gold -> Platinum -> Diamond)
          Row(
            children: [
              for (var i = 0; i < FinancialLevelEvaluator.tierNames.length; i++) ...[
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: i <= tier.tierIndex
                              ? _tierColor(i)
                              : p.elevated,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        FinancialLevelEvaluator.tierNames[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: i == tier.tierIndex
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: i == tier.tierIndex
                              ? _tierColor(i)
                              : p.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < FinancialLevelEvaluator.tierNames.length - 1)
                  const SizedBox(width: 4),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tier.summary,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: p.primaryText,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            tier.nextHint,
            style: TextStyle(fontSize: 11.5, color: p.secondaryText),
          ),
        ],
      ),
    );
  }
}
