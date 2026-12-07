// Анимированные диаграммы на CustomPainter и TweenAnimationBuilder:
// столбчатая диаграмма распределения оценок, кольцевая диаграмма
// уровней успеваемости и мини-график оценок одного студента.

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Столбчатая диаграмма: значения по категориям, столбцы растут
/// с анимацией при появлении и при изменении данных.
class AnimatedBarChart extends StatelessWidget {
  final Map<String, int> data;
  final List<Color> colors;

  const AnimatedBarChart({
    super.key,
    required this.data,
    this.colors = const [
      AppColors.green,
      AppColors.tealLight,
      AppColors.amber,
      AppColors.red,
    ],
  });

  @override
  Widget build(BuildContext context) {
    final entries = data.entries.toList();
    final maxValue = entries.map((e) => e.value).fold(0, math.max);
    return SizedBox(
      height: 190,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < entries.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0,
                        end: maxValue == 0
                            ? 0
                            : entries[i].value / maxValue,
                      ),
                      duration: Duration(milliseconds: 600 + i * 120),
                      curve: Curves.easeOutCubic,
                      builder: (context, fraction, _) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${entries[i].value}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 120 * fraction,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    colors[i % colors.length]
                                        .withValues(alpha: 0.65),
                                    colors[i % colors.length],
                                  ],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entries[i].key,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Кольцевая диаграмма уровней успеваемости с анимированной
/// отрисовкой дуг и легендой.
class AnimatedDonutChart extends StatelessWidget {
  final Map<String, int> data;

  const AnimatedDonutChart({super.key, required this.data});

  static const _colors = <String, Color>{
    'отлично': AppColors.green,
    'хорошо': AppColors.tealLight,
    'удовлетворительно': AppColors.amber,
    'нужно подтянуть': AppColors.red,
  };

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0, (a, b) => a + b);
    return Row(
      children: [
        SizedBox(
          width: 150,
          height: 150,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return CustomPaint(
                painter: _DonutPainter(
                  data: data,
                  colors: _colors,
                  progress: progress,
                  trackColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$total',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text('студентов', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in data.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _colors[entry.key] ?? Colors.grey,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.key)),
                      Text(
                        total == 0
                            ? '0'
                            : '${entry.value} · ${(entry.value / total * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final Map<String, int> data;
  final Map<String, Color> colors;
  final double progress;
  final Color trackColor;

  const _DonutPainter({
    required this.data,
    required this.colors,
    required this.progress,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold(0, (a, b) => a + b);
    final stroke = size.width * 0.14;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (total == 0) return;

    var startAngle = -math.pi / 2;
    for (final entry in data.entries) {
      if (entry.value == 0) continue;
      final sweep = entry.value / total * math.pi * 2 * progress;
      final paint = Paint()
        ..color = colors[entry.key] ?? Colors.grey
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += entry.value / total * math.pi * 2;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.data != data || oldDelegate.progress != progress;
}

/// Мини-график оценок студента: линия с точками, анимированная
/// отрисовка слева направо.
class GradesLineChart extends StatelessWidget {
  final List<int> grades;

  const GradesLineChart({super.key, required this.grades});

  @override
  Widget build(BuildContext context) {
    if (grades.isEmpty) {
      return const SizedBox(
        height: 120,
        child: Center(child: Text('Оценок пока нет')),
      );
    }
    return SizedBox(
      height: 150,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return CustomPaint(
            size: Size.infinite,
            painter: _LinePainter(
              grades: grades,
              progress: progress,
              lineColor: Theme.of(context).colorScheme.primary,
              gridColor: Theme.of(context)
                  .colorScheme
                  .outlineVariant
                  .withValues(alpha: 0.6),
              labelStyle: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontFamily: 'Roboto',
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<int> grades;
  final double progress;
  final Color lineColor;
  final Color gridColor;
  final TextStyle labelStyle;

  const _LinePainter({
    required this.grades,
    required this.progress,
    required this.lineColor,
    required this.gridColor,
    required this.labelStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 28.0;
    const bottomPad = 18.0;
    const topPad = 10.0;
    final chartW = size.width - leftPad - 8;
    final chartH = size.height - topPad - bottomPad;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final value in [0, 50, 100]) {
      final y = topPad + chartH * (1 - value / 100);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(text: '$value', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    Offset pointAt(int i) {
      final x = grades.length == 1
          ? leftPad + chartW / 2
          : leftPad + chartW * i / (grades.length - 1);
      final y = topPad + chartH * (1 - grades[i] / 100);
      return Offset(x, y);
    }

    final visibleCount = (grades.length * progress).ceil().clamp(1, grades.length);
    final path = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i < visibleCount; i++) {
      path.lineTo(pointAt(i).dx, pointAt(i).dy);
    }
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < visibleCount; i++) {
      canvas.drawCircle(pointAt(i), 4, dotPaint);
      final tp = TextPainter(
        text: TextSpan(text: '${grades[i]}', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(pointAt(i).dx - tp.width / 2, size.height - bottomPad + 2),
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.grades != grades || oldDelegate.progress != progress;
}
