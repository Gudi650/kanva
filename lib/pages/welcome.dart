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

class _WelcomeState extends State<Welcome> with TickerProviderStateMixin {
  final _pages = PageController();
  late final AnimationController _motion;
  late final AnimationController _float;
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
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
      ..addListener(tick)
      ..forward();
    _float = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
      ..addListener(tick)
      ..repeat(reverse: true);
    _pages.addListener(() {
      final page = _pages.page;
      if (page == null || page == _page) return;
      setState(() => _page = page);
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    _float.dispose();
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
                const SizedBox(height: 8),
                Transform.translate(
                  offset: Offset(0, math.sin(_float.value * math.pi) * 7),
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _ring(280, 0.18),
                        _ring(248, 0.4),
                        Container(
                          width: 214,
                          height: 214,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF24306A).withValues(alpha: 0.35),
                                blurRadius: 28,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: CustomPaint(
                            painter: _ScenePainter(_page, Curves.easeInOut.transform(_motion.value)),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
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
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (_) => _motion.forward(from: 0),
                    children: [
                      for (var i = 0; i < _copy.length; i++)
                        Opacity(
                          opacity: (1 - (_page - i).abs()).clamp(0, 1),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(36, 28, 36, 8),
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

  Widget _ring(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: KanvaColors.cream.withValues(alpha: alpha)),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.page, this.motion);
  final double page;
  final double motion;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final breathe = page >= 1.85 ? 1 + 0.035 * math.sin(motion * math.pi) : 1.0;
    final disc = Rect.fromCircle(center: center, radius: radius);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(breathe);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFFFDE4), KanvaColors.cream, Color(0xFFE4D98A)],
          stops: [0.2, 0.72, 1],
        ).createShader(disc),
    );
    canvas.clipPath(Path()..addOval(disc));
    canvas.drawOval(
      Rect.fromCenter(center: center + const Offset(0, 74), width: 108, height: 16),
      Paint()..color = KanvaColors.primary.withValues(alpha: 0.08),
    );

    final ride = page <= 1 ? page : (2 - page).clamp(0.0, 1.0);
    if (ride > 0.02) _bike(canvas, center, ride, page > 0.55 && page < 1.45 ? motion : 0);
    if (page < 1.25) {
      _foldingShirt(
        canvas,
        center,
        page < 0.08 ? motion : 1,
        page.clamp(0, 1),
        page < 1 ? 1 : (1.25 - page) / 0.25,
      );
    }
    if (page > 1) _person(canvas, center, page - 1);

    canvas.restore();
  }

  Path _shirtPath() {
    return Path()
      ..moveTo(0, -34)
      ..quadraticBezierTo(-16, -26, -20, -6)
      ..lineTo(-42, -12)
      ..lineTo(-36, 6)
      ..lineTo(-20, 2)
      ..lineTo(-20, 36)
      ..quadraticBezierTo(0, 44, 20, 36)
      ..lineTo(20, 2)
      ..lineTo(36, 6)
      ..lineTo(42, -12)
      ..lineTo(20, -6)
      ..quadraticBezierTo(16, -26, 0, -34)
      ..close();
  }

  void _pen(Canvas canvas, Offset at, double angle) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle - math.pi / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-3, -30, 6, 24), const Radius.circular(2)),
      Paint()..color = KanvaColors.primaryDark,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-3.2, -6)
        ..lineTo(3.2, -6)
        ..lineTo(0, 1)
        ..close(),
      Paint()..color = const Color(0xFF1E2A5A),
    );
    canvas.restore();
  }

  void _foldingShirt(Canvas canvas, Offset c, double draw, double fold, double alpha) {
    final first = (fold / 0.5).clamp(0.0, 1.0);
    final second = ((fold - 0.5) / 0.5).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(c.dx - 38 * second, c.dy + 6 + 14 * second);
    canvas.scale((1 - 0.72 * second) * 0.82, (1 - 0.5 * first) * 0.82);
    final ink = KanvaColors.primary.withValues(alpha: alpha);
    final path = _shirtPath();
    final stroke = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      final end = metric.length * draw.clamp(0.0, 1.0);
      canvas.drawPath(metric.extractPath(0, end), stroke);
      if (draw < 0.98 && fold < 0.04) {
        final tip = metric.getTangentForOffset(end);
        if (tip != null) _pen(canvas, tip.position, tip.angle);
      }
    }
    if (draw > 0.9) {
      canvas.drawPath(path, Paint()..color = ink.withValues(alpha: alpha * ((draw - 0.9) / 0.1)));
    }
    canvas.restore();
  }

  void _bike(Canvas canvas, Offset c, double alpha, double roll) {
    canvas.save();
    canvas.translate(c.dx - 6 + roll * 16, c.dy + 16);
    final ink = Paint()..color = KanvaColors.primary.withValues(alpha: alpha);
    final cream = Paint()..color = KanvaColors.cream.withValues(alpha: alpha);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-46, -10, 24, 28), const Radius.circular(4)),
      Paint()..color = KanvaColors.primaryDark.withValues(alpha: alpha),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-30, 16)
        ..lineTo(6, 16)
        ..lineTo(18, 4)
        ..lineTo(34, 4)
        ..lineTo(40, 14)
        ..lineTo(22, 18)
        ..lineTo(-22, 18)
        ..close(),
      ink,
    );
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-16, -4, 24, 9), const Radius.circular(4)), ink);
    for (final x in [-32.0, 30.0]) {
      canvas.drawCircle(Offset(x, 20), 13, ink);
      canvas.drawCircle(Offset(x, 20), 5, cream);
      canvas.save();
      canvas.translate(x, 20);
      canvas.rotate(roll * 5);
      canvas.drawLine(const Offset(-7, 0), const Offset(7, 0), cream);
      canvas.restore();
    }
    canvas.restore();
  }

  void _person(Canvas canvas, Offset c, double t) {
    final a = t.clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(c.dx, c.dy + 18);
    final ink = Paint()..color = KanvaColors.primary.withValues(alpha: a);
    final cream = Paint()..color = KanvaColors.cream.withValues(alpha: a);
    canvas.drawCircle(const Offset(0, -58), 13, cream);
    canvas.drawArc(Rect.fromCircle(center: const Offset(0, -60), radius: 13), math.pi, -math.pi, true, ink);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -46, 8, 10), const Radius.circular(3)), cream);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-14, 16, 10, 34), const Radius.circular(4)), ink);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(4, 16, 10, 34), const Radius.circular(4)), ink);
    canvas.save();
    canvas.translate(-18 * (1 - a), -2);
    canvas.scale(0.2 + 0.62 * a, 0.16 + 0.66 * a);
    canvas.drawPath(_shirtPath(), ink);
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.page != page || old.motion != motion;
}
