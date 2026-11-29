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

    final toBox = page.clamp(0.0, 1.0);
    final toWear = (page - 1).clamp(0.0, 1.0);

    if (toBox < 1) {
      _tee(canvas, center, 1 - toBox * 0.25, 1 - toBox, toBox < 0.08 ? motion : 1);
    }
    if (toBox > 0 && toWear < 1) {
      final visible = toBox < 1 ? toBox : 1 - toWear;
      _parcel(canvas, center, visible, (page - 1).abs() < 0.55 ? motion : 1);
    }
    if (toWear > 0) _wear(canvas, center, toWear);

    canvas.restore();
  }

  Path _shirt() {
    return Path()
      ..moveTo(-32, 48)
      ..lineTo(-32, -2)
      ..lineTo(-56, -6)
      ..quadraticBezierTo(-60, -28, -34, -24)
      ..quadraticBezierTo(-20, -36, -12, -30)
      ..quadraticBezierTo(0, -18, 12, -30)
      ..quadraticBezierTo(20, -36, 34, -24)
      ..quadraticBezierTo(60, -28, 56, -6)
      ..lineTo(32, -2)
      ..lineTo(32, 48)
      ..quadraticBezierTo(0, 58, -32, 48)
      ..close();
  }

  void _mark(Canvas canvas, double trim, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    const arms = [
      [Offset(-8, -8), Offset(-8, 16)],
      [Offset(-8, 4), Offset(9, -8)],
      [Offset(-8, 4), Offset(9, 16)],
    ];
    for (var i = 0; i < arms.length; i++) {
      final local = (trim * arms.length - i).clamp(0.0, 1.0);
      if (local == 0) continue;
      canvas.drawLine(arms[i][0], Offset.lerp(arms[i][0], arms[i][1], local)!, paint);
    }
  }

  void _tee(Canvas canvas, Offset c, double scale, double opacity, double trim) {
    canvas.save();
    canvas.translate(c.dx, c.dy + 6);
    canvas.scale(scale);
    canvas.drawPath(_shirt(), Paint()..color = KanvaColors.primary.withValues(alpha: opacity));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -24), width: 18, height: 11),
      Paint()..color = KanvaColors.cream.withValues(alpha: opacity),
    );
    _mark(canvas, trim, KanvaColors.cream.withValues(alpha: opacity));
    canvas.restore();
  }

  void _parcel(Canvas canvas, Offset c, double opacity, double dot) {
    final ink = KanvaColors.primary.withValues(alpha: opacity);
    final tape = KanvaColors.cream.withValues(alpha: opacity);
    canvas.save();
    canvas.translate(c.dx, c.dy + 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-40, -16, 80, 18), const Radius.circular(5)),
      Paint()..color = KanvaColors.primaryDark.withValues(alpha: opacity),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-46, -8, 92, 58), const Radius.circular(8)),
      Paint()..color = ink,
    );
    final band = Paint()
      ..color = tape
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(const Offset(0, -16), const Offset(0, 50), band);
    canvas.drawLine(const Offset(-46, 16), const Offset(46, 16), band);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(10, 26, 22, 14), const Radius.circular(3)),
      Paint()..color = tape,
    );
    canvas.restore();

    final arc = Path()..addArc(Rect.fromCircle(center: c.translate(0, 6), radius: 84), -2.35, 2.15);
    final guide = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final metric in arc.computeMetrics()) {
      final end = metric.length * dot.clamp(0, 1);
      var at = 0.0;
      while (at < end) {
        canvas.drawPath(metric.extractPath(at, math.min(at + 6, end)), guide);
        at += 12;
      }
      final tangent = metric.getTangentForOffset(end);
      if (tangent == null) continue;
      canvas.drawCircle(tangent.position, 6, Paint()..color = ink);
      canvas.drawCircle(tangent.position, 2.4, Paint()..color = KanvaColors.cream.withValues(alpha: opacity));
    }
  }

  void _wear(Canvas canvas, Offset c, double t) {
    canvas.save();
    canvas.translate(c.dx, c.dy + 14);
    canvas.scale(0.84 + 0.16 * t);
    final ink = Paint()..color = KanvaColors.primary.withValues(alpha: t);
    final cream = Paint()..color = KanvaColors.cream.withValues(alpha: t);
    canvas.drawCircle(const Offset(0, -68), 17, cream);
    canvas.drawArc(Rect.fromCircle(center: const Offset(0, -70), radius: 17), math.pi, -math.pi, true, ink);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -54, 10, 12), const Radius.circular(4)), cream);
    canvas.drawPath(_shirt(), ink);
    canvas.drawOval(Rect.fromCenter(center: const Offset(0, -24), width: 18, height: 11), cream);
    _mark(canvas, 1, KanvaColors.cream.withValues(alpha: t));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.page != page || old.motion != motion;
}
