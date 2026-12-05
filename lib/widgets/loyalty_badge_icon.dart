import 'dart:math' as math;
import 'package:flutter/material.dart';

enum LoyaltyBadgeSize {
  small,
  medium,
  large,
}

enum _BadgeTier {
  starter,
  bronze,
  silver,
  gold,
  platinum,
}

class _BadgePalette {
  final List<Color> coreGradient;
  final List<Color> bezelGradient;
  final Color innerHairline;
  final Color emblemColor;
  final Color emblemAccent;

  const _BadgePalette({
    required this.coreGradient,
    required this.bezelGradient,
    required this.innerHairline,
    required this.emblemColor,
    required this.emblemAccent,
  });
}

/// Self-contained executive metallic crest emblem for Wimalasooriya Farms
/// Loyalty tiers (`Starter`/`None`, `Bronze`, `Silver`, `Gold`, `Platinum`).
///
/// Built purely in Flutter via [CustomPainter] with brushed/satin metallic
/// gradients, double-rim bezel detail, top-left facet sheen, and mathematically
/// scaled geometric emblems. Copy-paste portable across Customer & Admin apps.
class LoyaltyBadgeIcon extends StatelessWidget {
  final String? tierName;
  final LoyaltyBadgeSize size;
  final bool isLocked;
  final double? customSize;

  const LoyaltyBadgeIcon({
    super.key,
    this.tierName,
    this.size = LoyaltyBadgeSize.medium,
    this.isLocked = false,
    this.customSize,
  });

  double get _dimension {
    if (customSize != null && customSize! > 0) return customSize!;
    switch (size) {
      case LoyaltyBadgeSize.small:
        return 26;
      case LoyaltyBadgeSize.medium:
        return 48;
      case LoyaltyBadgeSize.large:
        return 58;
    }
  }

  static _BadgeTier _parseTier(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'bronze':
        return _BadgeTier.bronze;
      case 'silver':
        return _BadgeTier.silver;
      case 'gold':
        return _BadgeTier.gold;
      case 'platinum':
        return _BadgeTier.platinum;
      case 'none':
      case 'starter':
      default:
        return _BadgeTier.starter;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tier = _parseTier(tierName);
    final dim = _dimension;

    return Opacity(
      opacity: isLocked ? 0.48 : 1.0,
      child: Container(
        width: dim,
        height: dim,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: dim <= 28 ? 4 : 7,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: CustomPaint(
          size: Size(dim, dim),
          painter: _ExecutiveCrestPainter(tier: tier),
        ),
      ),
    );
  }
}

class _ExecutiveCrestPainter extends CustomPainter {
  final _BadgeTier tier;

  const _ExecutiveCrestPainter({required this.tier});

  static const Map<_BadgeTier, _BadgePalette> _palettes = {
    // Starter: Minimalist Slate & Deep Forest
    _BadgeTier.starter: _BadgePalette(
      coreGradient: [Color(0xFF1E293B), Color(0xFF162A27), Color(0xFF0F172A)],
      bezelGradient: [Color(0xFF94A3B8), Color(0xFF166534), Color(0xFF475569)],
      innerHairline: Color(0x55CBD5E1),
      emblemColor: Color(0xFFE2E8F0),
      emblemAccent: Color(0xFF4ADE80),
    ),
    // Bronze: Satin Antique Bronze
    _BadgeTier.bronze: _BadgePalette(
      coreGradient: [Color(0xFF6E3F24), Color(0xFFC18A5E), Color(0xFF7C4829)],
      bezelGradient: [Color(0xFFE0B28B), Color(0xFF8B5230), Color(0xFFD5A177)],
      innerHairline: Color(0x66FFF3E6),
      emblemColor: Color(0xFFFFF8F1),
      emblemAccent: Color(0xFF542B14),
    ),
    // Silver: Brushed Sterling Silver
    _BadgeTier.silver: _BadgePalette(
      coreGradient: [Color(0xFF5B687A), Color(0xFFE2E8F0), Color(0xFF8A99AD)],
      bezelGradient: [Color(0xFFF8FAFC), Color(0xFF64748B), Color(0xFFCBD5E1)],
      innerHairline: Color(0x88FFFFFF),
      emblemColor: Color(0xFF1E293B),
      emblemAccent: Color(0xFF334155),
    ),
    // Gold: Executive Champagne Gold
    _BadgeTier.gold: _BadgePalette(
      coreGradient: [Color(0xFF8A611C), Color(0xFFECCE74), Color(0xFFA87B22)],
      bezelGradient: [Color(0xFFFAF0C5), Color(0xFF9A6F1F), Color(0xFFE4C062)],
      innerHairline: Color(0x77FFFBEB),
      emblemColor: Color(0xFF3F2706),
      emblemAccent: Color(0xFF5C3A0A),
    ),
    // Platinum: Obsidian faceted core + Brushed Platinum bezel
    _BadgeTier.platinum: _BadgePalette(
      coreGradient: [Color(0xFF0F172A), Color(0xFF263244), Color(0xFF151F2E)],
      bezelGradient: [Color(0xFFCBD5E1), Color(0xFFF8FAFC), Color(0xFF64748B)],
      innerHairline: Color(0x66E2E8F0),
      emblemColor: Color(0xFFF8FAFC),
      emblemAccent: Color(0xFF94A3B8),
    ),
  };

  Path _buildCrestPath(Size size, {double inset = 0}) {
    final w = size.width;
    final h = size.height;

    if (tier == _BadgeTier.starter) {
      // Precision octagonal medallion for Starter
      final cx = w * 0.5;
      final cy = h * 0.5;
      final r = (math.min(w, h) * 0.46) - inset;
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final angle = -math.pi / 2 + (math.pi / 8) + i * (math.pi / 4);
        final x = cx + math.cos(angle) * r;
        final y = cy + math.sin(angle) * r;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      return path;
    }

    // Architectural faceted crest shield for Bronze -> Platinum
    final sx = (w - inset * 2) / w;
    final sy = (h - inset * 2) / h;
    double px(double nx) => inset + nx * w * sx;
    double py(double ny) => inset + ny * h * sy;

    return Path()
      ..moveTo(px(0.50), py(0.04))
      ..lineTo(px(0.86), py(0.15))
      ..lineTo(px(0.95), py(0.45))
      ..lineTo(px(0.84), py(0.77))
      ..lineTo(px(0.50), py(0.96))
      ..lineTo(px(0.16), py(0.77))
      ..lineTo(px(0.05), py(0.45))
      ..lineTo(px(0.14), py(0.15))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final palette = _palettes[tier]!;
    final dim = math.min(size.width, size.height);
    final bounds = Offset.zero & size;

    final outerPath = _buildCrestPath(size, inset: 0);
    final bezelWidth = math.max(1.4, dim * 0.068);
    final innerFieldPath = _buildCrestPath(size, inset: bezelWidth);
    final hairlinePath = _buildCrestPath(size, inset: bezelWidth + math.max(0.8, dim * 0.032));

    // 1. Outer satin metallic bezel
    final bezelPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: palette.bezelGradient,
        stops: const [0.0, 0.50, 1.0],
      ).createShader(bounds);
    canvas.drawPath(outerPath, bezelPaint);

    // 2. Inner brushed metallic core field
    final corePaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: palette.coreGradient,
        stops: const [0.0, 0.48, 1.0],
      ).createShader(bounds);
    canvas.drawPath(innerFieldPath, corePaint);

    // 3. Subtle top-left diagonal light sheen clipped inside inner core
    canvas.save();
    canvas.clipPath(innerFieldPath);
    final sheenPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.85, 0)
      ..lineTo(size.width * 0.25, size.height * 0.72)
      ..lineTo(0, size.height * 0.72)
      ..close();
    final sheenPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.16),
          Colors.white.withValues(alpha: 0.03),
        ],
      ).createShader(bounds);
    canvas.drawPath(sheenPath, sheenPaint);
    canvas.restore();

    // 4. Delicate double-rim hairline border
    final outerHairline = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, dim * 0.018)
      ..color = Colors.black.withValues(alpha: 0.18);
    canvas.drawPath(outerPath, outerHairline);

    final innerHairline = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.75, dim * 0.020)
      ..color = palette.innerHairline;
    canvas.drawPath(hairlinePath, innerHairline);

    // 5. Tailored vector center emblem
    _drawEmblem(canvas, size, palette);
  }

  void _drawEmblem(Canvas canvas, Size size, _BadgePalette palette) {
    final dim = math.min(size.width, size.height);
    final cx = size.width * 0.5;
    final cy = size.height * 0.5;
    final r = dim * 0.21;

    final fillPaint = Paint()
      ..isAntiAlias = true
      ..color = palette.emblemColor
      ..style = PaintingStyle.fill;

    final strokeWidth = math.max(1.25, dim * 0.044);
    final strokePaint = Paint()
      ..isAntiAlias = true
      ..color = palette.emblemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (tier) {
      case _BadgeTier.starter:
        // Crisp geometric egg silhouette + subtle forest leaf accent
        final eggPath = Path()
          ..moveTo(cx, cy - r * 0.88)
          ..cubicTo(
            cx + r * 0.62, cy - r * 0.88,
            cx + r * 0.74, cy + r * 0.05,
            cx + r * 0.60, cy + r * 0.56,
          )
          ..quadraticBezierTo(cx, cy + r * 1.02, cx - r * 0.60, cy + r * 0.56)
          ..cubicTo(
            cx - r * 0.74, cy + r * 0.05,
            cx - r * 0.62, cy - r * 0.88,
            cx, cy - r * 0.88,
          )
          ..close();
        canvas.drawPath(eggPath, strokePaint);

        final leafPaint = Paint()
          ..isAntiAlias = true
          ..color = palette.emblemAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.1, dim * 0.038)
          ..strokeCap = StrokeCap.round;
        final leaf = Path()
          ..moveTo(cx - r * 0.05, cy + r * 0.36)
          ..quadraticBezierTo(cx + r * 0.02, cy - r * 0.05, cx + r * 0.32, cy - r * 0.25)
          ..moveTo(cx - r * 0.05, cy + r * 0.36)
          ..quadraticBezierTo(cx - r * 0.24, cy + r * 0.08, cx - r * 0.30, cy - r * 0.14);
        canvas.drawPath(leaf, leafPaint);
        break;

      case _BadgeTier.bronze:
        // Sharp single-point geometric emblem: precision 4-point crest star + base chevron
        final chevron = Path()
          ..moveTo(cx - r * 0.70, cy + r * 0.42)
          ..lineTo(cx, cy + r * 0.78)
          ..lineTo(cx + r * 0.70, cy + r * 0.42);
        canvas.drawPath(chevron, strokePaint);
        _drawCrispStar(canvas, Offset(cx, cy - r * 0.18), r * 0.74, r * 0.32, 5, fillPaint);
        break;

      case _BadgeTier.silver:
        // Refined double-chevron + precision north star center mark
        final upperChevron = Path()
          ..moveTo(cx - r * 0.74, cy + r * 0.32)
          ..lineTo(cx, cy - r * 0.08)
          ..lineTo(cx + r * 0.74, cy + r * 0.32);
        final lowerChevron = Path()
          ..moveTo(cx - r * 0.74, cy + r * 0.74)
          ..lineTo(cx, cy + r * 0.34)
          ..lineTo(cx + r * 0.74, cy + r * 0.74);
        canvas.drawPath(upperChevron, strokePaint);
        canvas.drawPath(lowerChevron, strokePaint);
        _drawCrispStar(canvas, Offset(cx, cy - r * 0.56), r * 0.46, r * 0.18, 4, fillPaint);
        break;

      case _BadgeTier.gold:
        // Minimalist razor-sharp 3-peak royal crown with clean base bar
        final crownOutline = Path()
          ..moveTo(cx - r * 0.84, cy + r * 0.40)
          ..lineTo(cx - r * 0.94, cy - r * 0.34)
          ..lineTo(cx - r * 0.40, cy + r * 0.06)
          ..lineTo(cx, cy - r * 0.68)
          ..lineTo(cx + r * 0.40, cy + r * 0.06)
          ..lineTo(cx + r * 0.94, cy - r * 0.34)
          ..lineTo(cx + r * 0.84, cy + r * 0.40)
          ..close();
        canvas.drawPath(crownOutline, fillPaint);
        canvas.drawLine(
          Offset(cx - r * 0.78, cy + r * 0.68),
          Offset(cx + r * 0.78, cy + r * 0.68),
          strokePaint,
        );
        break;

      case _BadgeTier.platinum:
        // Crisp multi-facet geometric diamond prism
        final outerDiamond = Path()
          ..moveTo(cx - r * 0.54, cy - r * 0.66)
          ..lineTo(cx + r * 0.54, cy - r * 0.66)
          ..lineTo(cx + r * 0.96, cy - r * 0.14)
          ..lineTo(cx, cy + r * 0.86)
          ..lineTo(cx - r * 0.96, cy - r * 0.14)
          ..close();
        canvas.drawPath(outerDiamond, fillPaint);

        final facetStroke = Paint()
          ..isAntiAlias = true
          ..color = const Color(0xFF1E293B).withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.85, dim * 0.026)
          ..strokeJoin = StrokeJoin.round;
        final facetLines = Path()
          ..moveTo(cx - r * 0.94, cy - r * 0.14)
          ..lineTo(cx + r * 0.94, cy - r * 0.14)
          ..moveTo(cx - r * 0.34, cy - r * 0.14)
          ..lineTo(cx, cy + r * 0.84)
          ..lineTo(cx + r * 0.34, cy - r * 0.14)
          ..moveTo(cx - r * 0.52, cy - r * 0.65)
          ..lineTo(cx - r * 0.34, cy - r * 0.14)
          ..lineTo(cx, cy - r * 0.65)
          ..lineTo(cx + r * 0.34, cy - r * 0.14)
          ..lineTo(cx + r * 0.52, cy - r * 0.65);
        canvas.drawPath(facetLines, facetStroke);
        break;
    }
  }

  void _drawCrispStar(
    Canvas canvas,
    Offset center,
    double outerRadius,
    double innerRadius,
    int points,
    Paint paint,
  ) {
    final path = Path();
    final step = math.pi / points;
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + i * step;
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ExecutiveCrestPainter oldDelegate) {
    return oldDelegate.tier != tier;
  }
}
