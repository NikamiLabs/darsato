import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'persian_digits.dart';

/// Renders a diagram from a chapter's visualSpec. Interactive answers remain
/// in the practice screen, which uses the same question's type and answer data.
class QuestionDiagram extends StatelessWidget {
  const QuestionDiagram({required this.spec, super.key});

  final Map<String, dynamic> spec;

  int _int(String key, int fallback, int min, int max) {
    final value = spec[key];
    return value is int ? value.clamp(min, max) : fallback;
  }

  @override
  Widget build(BuildContext context) {
    switch (spec['type']) {
      case 'reflection':
        return AspectRatio(
          aspectRatio: 2.5,
          child: CustomPaint(
            painter: _ReflectionDiagram(
              _points(spec['source']),
              _points(spec['candidate']),
            ),
          ),
        );
      case 'clock':
        return Center(
          child: CustomPaint(
            size: const Size.square(150),
            painter: _ClockDiagram(
              _int('hour', 12, 1, 12),
              _int('minute', 0, 0, 59),
            ),
          ),
        );
      case 'pie':
        final parts = _int('parts', 4, 2, 24);
        return Center(
          child: CustomPaint(
            size: const Size.square(150),
            painter: _PieDiagram(parts, _int('filled', 1, 0, parts)),
          ),
        );
      case 'pieCompare':
        final pies = spec['pies'] as List? ?? [];
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final pie in pies.whereType<Map<String, dynamic>>())
              SizedBox.square(
                dimension: 90,
                child: QuestionDiagram(spec: {...pie, 'type': 'pie'}),
              ),
          ],
        );
      case 'array':
        return _array(
          _int('rows', 1, 1, 12),
          _int('columns', 1, 1, 12),
          spec['symbol'] as String? ?? 'dot',
        );
      case 'pattern':
        final values = (spec['values'] as List? ?? []).cast<String>();
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [for (final value in values) _box(value)],
        );
      case 'machine':
        return Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            _box('${spec['input']}'),
            const Icon(Icons.arrow_forward_rounded, color: Color(0xFF1FA6A0)),
            _box('${spec['operation']}'),
            const Icon(Icons.arrow_forward_rounded, color: Color(0xFF1FA6A0)),
            _box('؟'),
          ],
        );
      case 'rectangle':
        final width = _int('width', 4, 1, 20);
        final height = _int('height', 3, 1, 20);
        final grid = spec['grid'] == true;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: width / height,
              child: CustomPaint(
                painter: _RectangleDiagram(width, height, grid),
              ),
            ),
            if (!grid)
              Text(
                '${_fa(width)} × ${_fa(height)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
          ],
        );
      case 'symmetry':
        if (spec['distance'] is int) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final distance = _int('distance', 3, 1, 8);
              final width = math.min(300.0, constraints.maxWidth);
              final cell = math.min(32.0, width / (2 * (distance + 1)));
              return Center(
                child: CustomPaint(
                  size: Size(cell * 2 * (distance + 1), cell * 3),
                  painter: _SymmetryGridDiagram(distance),
                ),
              );
            },
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(
              child: CustomPaint(
                size: Size(160, 90),
                painter: _SymmetryDiagram(),
              ),
            ),
            if (spec['caption'] is String)
              Text(
                persianDigits(spec['caption'] as String),
                textAlign: TextAlign.center,
              ),
          ],
        );
      case 'text':
        return Text(
          persianDigits(spec['text'] as String? ?? ''),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        );
      case 'assortment':
        final groups = spec['groups'] as List<dynamic>? ?? [];
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            for (final group in groups.whereType<Map<String, dynamic>>())
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (group['label'] is String)
                    Text(
                      persianDigits(group['label'] as String),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (var i = 0; i < _count(group['count']); i++)
                        _symbol(group['symbol'] as String? ?? 'dot'),
                    ],
                  ),
                ],
              ),
          ],
        );
      case 'connectors':
        return _connectors(context);
      default:
        return const SizedBox.shrink();
    }
  }

  List<Offset> _points(dynamic value) {
    if (value is! List) return const [];
    return [
      for (final point in value)
        if (point is List &&
            point.length == 2 &&
            point[0] is num &&
            point[1] is num)
          Offset((point[0] as num).toDouble(), (point[1] as num).toDouble()),
    ];
  }

  int _count(dynamic value) => value is int ? value.clamp(0, 48) : 0;

  Widget _box(String value) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFF1FA6A0), width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      persianDigits(value),
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
    ),
  );

  Widget _array(int rows, int columns, String symbol) => LayoutBuilder(
    builder: (context, constraints) {
      final size = math
          .min(20.0, (constraints.maxWidth - (columns - 1) * 5) / columns)
          .clamp(8.0, 20.0);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var row = 0; row < rows; row++)
            Padding(
              padding: EdgeInsets.only(bottom: row == rows - 1 ? 0 : 5),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var col = 0; col < columns; col++)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: col == columns - 1 ? 0 : 5,
                      ),
                      child: _symbol(symbol, size: size),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _symbol(String symbol, {double size = 20}) {
    switch (symbol) {
      case 'star':
        return Icon(
          Icons.star_rounded,
          size: size,
          color: const Color(0xFFF6B73C),
        );
      case 'blue':
        return _dot(size, const Color(0xFF1FA6A0));
      case 'apple':
      case 'red':
        return _dot(size, const Color(0xFFD9493F));
      default:
        return _dot(size, const Color(0xFF8A6FD1));
    }
  }

  Widget _dot(double size, Color color) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );

  Widget _connectors(BuildContext context) {
    final left = (spec['left'] as List? ?? []).cast<String>();
    final right = (spec['right'] as List? ?? []).cast<String>();
    final links = spec['links'] as List? ?? [];
    final count = math.max(left.length, right.length);
    if (count == 0) return const SizedBox.shrink();
    return SizedBox(
      height: count * 56.0,
      child: CustomPaint(
        painter: _ConnectorDiagram(links, count, Directionality.of(context)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [for (final label in left) _connectorLabel(label)],
              ),
            ),
            const SizedBox(width: 56),
            Expanded(
              child: Column(
                children: [for (final label in right) _connectorLabel(label)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _connectorLabel(String text) => SizedBox(
    height: 56,
    child: Center(
      child: Text(
        persianDigits(text),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

String _fa(int number) => persianDigits(number);

class _ClockDiagram extends CustomPainter {
  const _ClockDiagram(this.hour, this.minute);
  final int hour;
  final int minute;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final ink = Paint()..color = const Color(0xFF17324D);
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFF4D9));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFFC9853B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    Offset point(double angle, double distance) =>
        c + Offset(math.sin(angle), -math.cos(angle)) * distance;
    for (var n = 1; n <= 12; n++) {
      final p = point(n * math.pi / 6, r * .76);
      final text = TextPainter(
        text: TextSpan(
          text: _fa(n),
          style: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF17324D),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
    }
    ink
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5;
    canvas.drawLine(
      c,
      point((hour % 12 + minute / 60) * math.pi / 6, r * .42),
      ink,
    );
    ink.strokeWidth = 3;
    canvas.drawLine(c, point(minute * math.pi / 30, r * .62), ink);
    canvas.drawCircle(c, 4, ink);
  }

  @override
  bool shouldRepaint(covariant _ClockDiagram oldDelegate) =>
      hour != oldDelegate.hour || minute != oldDelegate.minute;
}

class _PieDiagram extends CustomPainter {
  const _PieDiagram(this.parts, this.filled);
  final int parts;
  final int filled;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final rect = Rect.fromCircle(center: c, radius: r);
    final slice = 2 * math.pi / parts;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFF4D9));
    for (var i = 0; i < filled; i++) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + i * slice,
        slice,
        true,
        Paint()..color = const Color(0xFFF6B73C),
      );
    }
    final line = Paint()
      ..color = const Color(0xFF8A5A2B)
      ..strokeWidth = 1;
    for (var i = 0; i < parts; i++) {
      final a = -math.pi / 2 + i * slice;
      canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r, line);
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = const Color(0xFFC9853B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(covariant _PieDiagram oldDelegate) =>
      parts != oldDelegate.parts || filled != oldDelegate.filled;
}

class _ConnectorDiagram extends CustomPainter {
  const _ConnectorDiagram(this.links, this.count, this.direction);
  final List<dynamic> links;
  final int count;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFF1FA6A0),
      const Color(0xFF8A6FD1),
      const Color(0xFFE4578A),
    ];
    final start = (size.width - 56) / 2;
    final end = (size.width + 56) / 2;
    for (var i = 0; i < links.length; i++) {
      final link = links[i];
      if (link is! List ||
          link.length != 2 ||
          link[0] is! int ||
          link[1] is! int) {
        continue;
      }
      final a = link[0] as int, b = link[1] as int;
      if (a < 0 || b < 0 || a >= count || b >= count) continue;
      canvas.drawLine(
        Offset(direction == TextDirection.rtl ? end : start, a * 56 + 28),
        Offset(direction == TextDirection.rtl ? start : end, b * 56 + 28),
        Paint()
          ..color = colors[i % colors.length]
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorDiagram oldDelegate) => true;
}

class _RectangleDiagram extends CustomPainter {
  const _RectangleDiagram(this.width, this.height, this.grid);
  final int width;
  final int height;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFFFF4D9));
    final line = Paint()
      ..color = const Color(0xFFC9853B)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    if (grid) {
      for (var x = 1; x < width; x++) {
        final dx = size.width * x / width;
        canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), line);
      }
      for (var y = 1; y < height; y++) {
        final dy = size.height * y / height;
        canvas.drawLine(Offset(0, dy), Offset(size.width, dy), line);
      }
    }
    canvas.drawRect(rect.deflate(1), line);
  }

  @override
  bool shouldRepaint(covariant _RectangleDiagram oldDelegate) =>
      width != oldDelegate.width ||
      height != oldDelegate.height ||
      grid != oldDelegate.grid;
}

class _ReflectionDiagram extends CustomPainter {
  const _ReflectionDiagram(this.source, this.candidate);
  final List<Offset> source;
  final List<Offset> candidate;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = math.min((size.width - 8) / 10, (size.height - 8) / 4);
    if (cell <= 0) return;
    final center = size.width / 2;
    final top = (size.height - 4 * cell) / 2;
    Offset position(Offset p) =>
        Offset(center + p.dx * cell, top + p.dy * cell);
    final grid = Paint()
      ..color = const Color(0xFFC5DDE8)
      ..strokeWidth = 0.8;
    for (var x = -5; x <= 5; x++) {
      canvas.drawLine(
        position(Offset(x.toDouble(), 0)),
        position(Offset(x.toDouble(), 4)),
        grid,
      );
    }
    for (var y = 0; y <= 4; y++) {
      canvas.drawLine(
        position(Offset(-5, y.toDouble())),
        position(Offset(5, y.toDouble())),
        grid,
      );
    }
    final fill = Paint()..color = const Color(0xFF1FA6A0);
    for (final points in [source, candidate]) {
      if (points.length < 3) continue;
      final path = Path()
        ..moveTo(position(points.first).dx, position(points.first).dy);
      for (final point in points.skip(1)) {
        final p = position(point);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), fill);
    }
    canvas.drawLine(
      position(Offset.zero),
      position(const Offset(0, 4)),
      Paint()
        ..color = const Color(0xFF17324D)
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(covariant _ReflectionDiagram oldDelegate) => true;
}

class _SymmetryDiagram extends CustomPainter {
  const _SymmetryDiagram();

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.width / 2;
    final path = Path()
      ..moveTo(middle - 8, 8)
      ..lineTo(12, size.height - 8)
      ..lineTo(middle - 8, size.height - 8)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFF1FA6A0));
    canvas.drawLine(
      Offset(middle, 0),
      Offset(middle, size.height),
      Paint()
        ..color = const Color(0xFF17324D)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _SymmetryDiagram oldDelegate) => false;
}

class _SymmetryGridDiagram extends CustomPainter {
  const _SymmetryGridDiagram(this.distance);
  final int distance;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = 2 * (distance + 1);
    final cell = size.width / columns;
    final middle = size.width / 2;
    final y = size.height / 2;
    final grid = Paint()
      ..color = const Color(0xFFC5DDE8)
      ..strokeWidth = 1;
    for (var i = 0; i <= columns; i++) {
      final x = i * cell;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var i = 0; i <= 3; i++) {
      final lineY = i * cell;
      canvas.drawLine(Offset(0, lineY), Offset(size.width, lineY), grid);
    }
    canvas.drawLine(
      Offset(middle, 0),
      Offset(middle, size.height),
      Paint()
        ..color = const Color(0xFF17324D)
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      Offset(middle + distance * cell, y),
      math.min(6.0, cell * .35),
      Paint()..color = const Color(0xFF1FA6A0),
    );
    final question = TextPainter(
      text: TextSpan(
        text: '؟',
        style: TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: math.min(20.0, cell * 1.2),
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1FA6A0),
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    question.paint(
      canvas,
      Offset(
        middle - distance * cell - question.width / 2,
        y - question.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _SymmetryGridDiagram oldDelegate) =>
      distance != oldDelegate.distance;
}
