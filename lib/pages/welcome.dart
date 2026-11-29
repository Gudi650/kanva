import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled1/theme/theme.dart';

class Welcome extends StatefulWidget {
  final Widget next;
  const Welcome({super.key, required this.next});

  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> with SingleTickerProviderStateMixin {
  final _pages = PageController();
  late final AnimationController _motion;
  double _page = 0;

  static const _copy = [
    ('01', 'Design it.', 'Pick a piece. Make it yours.'),
    ('02', 'We send it.', 'Printed and on its way.'),
    ('03', 'Wear it.', 'Made for creators.'),
  ];

  @override
  void initState() {
    super.initState();
    void tick() => setState(() {});
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
      ..addListener(tick)
      ..forward();
    _pages.addListener(() {
      final page = _pages.page;
      if (page == null || page == _page) return;
      setState(() => _page = page);
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _done() {
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => widget.next));
  }

  void _advance() {
    if (_page.round() >= 2) {
      _done();
      return;
    }
    _pages.nextPage(duration: const Duration(milliseconds: 480), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page.round() >= 2;
    final word = GoogleFonts.inknutAntiqua(fontSize: 20, fontWeight: FontWeight.w300, color: KanvaColors.cream, letterSpacing: 3);
    final index = GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.cream.withValues(alpha: 0.7), letterSpacing: 4);
    final title = GoogleFonts.inknutAntiqua(fontSize: 34, color: KanvaColors.cream);
    final line = GoogleFonts.inknutAntiqua(fontSize: 15, height: 1.45, color: KanvaColors.cream.withValues(alpha: 0.9));

    return Scaffold(
      backgroundColor: KanvaColors.primary,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            right: -70,
            child: _blob(240, KanvaColors.primaryLight.withValues(alpha: 0.45)),
          ),
          Positioned(
            bottom: 80,
            left: -100,
            child: _blob(220, KanvaColors.cream.withValues(alpha: 0.08)),
          ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 52,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text('Kanva', style: word),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Opacity(
                          opacity: (2 - _page).clamp(0, 1),
                          child: TextButton(
                            onPressed: last ? null : _done,
                            child: Text('Skip', style: GoogleFonts.inknutAntiqua(color: KanvaColors.cream, fontSize: 14, letterSpacing: 0.6)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: CustomPaint(
                    painter: _ScenePainter(_page, Curves.easeInOut.transform(_motion.value)),
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    final on = (_page - i).abs() < 0.5;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: on ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: KanvaColors.cream.withValues(alpha: on ? 1 : 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),
                Expanded(
                  flex: 2,
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (_) => _motion.forward(from: 0),
                    children: [
                      for (var i = 0; i < _copy.length; i++)
                        Opacity(
                          opacity: (1 - (_page - i).abs()).clamp(0, 1),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(36, 12, 36, 8),
                            child: Column(
                              children: [
                                Text(_copy[i].$1, style: index),
                                const SizedBox(height: 8),
                                Text(_copy[i].$2, textAlign: TextAlign.center, style: title),
                                const SizedBox(height: 8),
                                Text(_copy[i].$3, textAlign: TextAlign.center, style: line),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 0, 28, 18),
                  child: SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _advance,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KanvaColors.cream,
                        foregroundColor: KanvaColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Row(
                          key: ValueKey(last),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(last ? 'Get started' : 'Next', style: GoogleFonts.inknutAntiqua(fontSize: 18)),
                            if (!last) ...[
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
  }

}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.page, this.motion);
  final double page;
  final double motion;

  static const _deep = Color(0xFF1E2A5A);

  Color _tone(Color color, double alpha) => color.withValues(alpha: alpha.clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final u = (size.width / 400).clamp(0.72, 1.2);
    canvas.save();
    canvas.translate(size.width / 2, size.height * 0.56);
    canvas.scale(u);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 108), width: 240, height: 18),
      Paint()..color = _tone(_deep, 0.2),
    );

    final ride = page <= 1 ? page : (2 - page).clamp(0.0, 1.0);
    if (ride > 0.02) _bike(canvas, Offset.zero, ride, page > 0.55 && page < 1.45 ? motion : 0, page > 0.72);
    if (page < 1.2) {
      _foldingShirt(canvas, Offset.zero, page < 0.08 ? motion : 1, page.clamp(0, 1), page < 1 ? 1 : (1.2 - page) / 0.2);
    }
    if (page > 1) _person(canvas, Offset.zero, page - 1);
    canvas.restore();
  }

  Path _shirtPath() {
    return Path()
      ..moveTo(0, -50)
      ..quadraticBezierTo(-22, -36, -26, -8)
      ..lineTo(-64, -18)
      ..lineTo(-54, 10)
      ..lineTo(-28, 2)
      ..lineTo(-28, 50)
      ..quadraticBezierTo(0, 62, 28, 50)
      ..lineTo(28, 2)
      ..lineTo(54, 10)
      ..lineTo(64, -18)
      ..lineTo(26, -8)
      ..quadraticBezierTo(22, -36, 0, -50)
      ..close();
  }

  void _pen(Canvas canvas, Offset at, double angle) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle - math.pi / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -88, 10, 64), const Radius.circular(4)),
      Paint()..color = _deep,
    );
    canvas.drawLine(const Offset(-2, -80), const Offset(-2, -32), Paint()..color = KanvaColors.cream.withValues(alpha: 0.7)..strokeWidth = 1.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -30, 12, 16), const Radius.circular(2)),
      Paint()..color = const Color(0xFF141B3A),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4.5, -14)
        ..lineTo(4.5, -14)
        ..lineTo(0, 2)
        ..close(),
      Paint()..color = KanvaColors.cream,
    );
    canvas.drawLine(const Offset(0, -10), const Offset(0, 1), Paint()..color = _deep..strokeWidth = 1.2);
    canvas.restore();
  }

  void _shirt(Canvas canvas, double draw, double alpha, {int creases = 0, bool pen = false}) {
    final shown = draw.clamp(0.0, 1.0);
    final path = _shirtPath();
    if (shown > 0.84) {
      canvas.drawPath(path, Paint()..color = _tone(KanvaColors.cream, alpha * ((shown - 0.84) / 0.16)));
    }
    final seam = Paint()
      ..color = _tone(shown > 0.84 ? _deep : KanvaColors.cream, alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      final end = metric.length * shown;
      canvas.drawPath(metric.extractPath(0, end), seam);
      if (pen && shown < 0.98) {
        final tip = metric.getTangentForOffset(end);
        if (tip != null) _pen(canvas, tip.position, tip.angle);
      }
    }
    if (shown < 0.9) return;
    final ink = _tone(_deep, alpha);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -34), width: 18, height: 12), Paint()..color = _tone(KanvaColors.primary, alpha));
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -30), width: 30, height: 20),
      0,
      math.pi,
      false,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4,
    );
    final cuff = Paint()..color = ink;
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-62, -6, 16, 12), const Radius.circular(3)), cuff);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(46, -6, 16, 12), const Radius.circular(3)), cuff);
    canvas.drawLine(const Offset(-24, 48), const Offset(24, 48), Paint()..color = ink..strokeWidth = 2);
    final crease = Paint()..color = _tone(_deep, alpha * 0.45)..strokeWidth = 1.7;
    if (creases >= 1) canvas.drawLine(const Offset(-22, 8), const Offset(22, 8), crease);
    if (creases >= 2) canvas.drawLine(const Offset(-20, 28), const Offset(20, 28), crease);
  }

  void _foldingShirt(Canvas canvas, Offset c, double draw, double fold, double alpha) {
    final first = (fold / 0.5).clamp(0.0, 1.0);
    final second = ((fold - 0.5) / 0.5).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(c.dx - 108 * second, c.dy + 6 + 20 * second);
    canvas.scale((1 - 0.7 * second) * 1.02, (1 - 0.5 * first) * 1.02);
    _shirt(canvas, draw, alpha, creases: first < 0.3 ? 0 : (second < 0.2 ? 1 : 2), pen: fold < 0.04);
    canvas.restore();
  }

  void _wheel(Canvas canvas, Offset p, double roll, double alpha) {
    canvas.drawCircle(p, 26, Paint()..color = _tone(_deep, alpha));
    canvas.drawCircle(p, 15, Paint()..color = _tone(KanvaColors.cream, alpha));
    canvas.drawCircle(p, 5, Paint()..color = _tone(_deep, alpha));
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(roll * 7);
    final spoke = Paint()..color = _tone(_deep, alpha)..strokeWidth = 1.6;
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(const Offset(-13, 0), const Offset(13, 0), spoke);
      canvas.rotate(math.pi / 3);
    }
    canvas.restore();
  }

  void _bike(Canvas canvas, Offset c, double alpha, double roll, bool cloth) {
    canvas.save();
    canvas.translate(c.dx - 4 + roll * 42, c.dy + 22);
    final deep = Paint()..color = _tone(_deep, alpha);
    final mid = Paint()..color = _tone(KanvaColors.primaryDark, alpha);
    final cream = Paint()..color = _tone(KanvaColors.cream, alpha);
    final frame = Paint()
      ..color = _tone(KanvaColors.primaryDark, alpha)
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    _wheel(canvas, const Offset(-82, 42), roll, alpha);
    _wheel(canvas, const Offset(82, 42), roll, alpha);
    canvas.drawLine(const Offset(-82, 36), const Offset(-16, 0), frame);
    canvas.drawLine(const Offset(-16, 0), const Offset(50, 4), frame);
    canvas.drawLine(const Offset(50, 4), const Offset(82, 36), frame);
    canvas.drawLine(const Offset(54, 0), const Offset(54, -34), frame);
    canvas.drawLine(const Offset(36, -34), const Offset(74, -38), frame);
    canvas.drawCircle(const Offset(78, -12), 10, cream);
    canvas.drawCircle(const Offset(78, -12), 5.5, mid);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-42, -12, 48, 14), const Radius.circular(7)), deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-136, -14, 50, 56), const Radius.circular(6)), deep);
    if (cloth) {
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-122, 8, 24, 16), const Radius.circular(3)), mid);
      canvas.drawLine(const Offset(-118, 16), const Offset(-102, 16), Paint()..color = _tone(KanvaColors.cream, alpha)..strokeWidth = 1.5);
    }
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-140, -28, 56, 18), const Radius.circular(5)), mid);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-118, -18, 14, 8), const Radius.circular(2)), cream);
    canvas.restore();
  }

  void _person(Canvas canvas, Offset c, double t) {
    final a = t.clamp(0.0, 1.0);
    final deep = Paint()..color = _tone(_deep, a);
    final cream = Paint()..color = _tone(KanvaColors.cream, a);
    final shoe = Paint()..color = _tone(const Color(0xFF141B3A), a);
    canvas.save();
    canvas.translate(c.dx, c.dy + 8);
    canvas.drawCircle(const Offset(0, -92), 20, cream);
    canvas.drawArc(Rect.fromCircle(center: const Offset(0, -94), radius: 20), math.pi, -math.pi, true, deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -74, 12, 14), const Radius.circular(4)), cream);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-60, -42, 14, 54), const Radius.circular(7)), deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(46, -42, 14, 54), const Radius.circular(7)), deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-22, 30, 16, 60), const Radius.circular(6)), deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(8, 30, 16, 60), const Radius.circular(6)), deep);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-28, 84, 26, 11), const Radius.circular(4)), shoe);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 84, 26, 11), const Radius.circular(4)), shoe);
    canvas.save();
    canvas.translate(-26 * (1 - a), -6 + 12 * (1 - a));
    canvas.scale(0.28 + 0.78 * a, 0.2 + 0.82 * a);
    _shirt(canvas, 1, a, creases: a > 0.7 ? 0 : 2);
    canvas.restore();
    canvas.drawCircle(const Offset(-53, 16), 6.5, cream);
    canvas.drawCircle(const Offset(53, 16), 6.5, cream);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.page != page || old.motion != motion;
}
