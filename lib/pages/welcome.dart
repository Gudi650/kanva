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
    ('Design it.', 'Pick a piece. Make it yours.'),
    ('We send it.', 'Printed and on its way.'),
    ('Wear it.', 'Made for creators.'),
  ];

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..addListener(() => setState(() {}))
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

  @override
  Widget build(BuildContext context) {
    final title = GoogleFonts.inknutAntiqua(fontSize: 32, color: KanvaColors.cream);
    final line = GoogleFonts.inknutAntiqua(fontSize: 15, color: KanvaColors.cream, letterSpacing: 0.3);

    return Scaffold(
      backgroundColor: KanvaColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: Opacity(
                  opacity: (2 - _page).clamp(0, 1),
                  child: TextButton(
                    onPressed: _page > 1.5 ? null : _done,
                    child: Text('Skip', style: GoogleFonts.inknutAntiqua(color: KanvaColors.cream, fontSize: 15)),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 250,
              child: Center(
                child: CustomPaint(
                  size: const Size(230, 230),
                  painter: _ScenePainter(_page, _motion.value),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final on = (_page - i).abs() < 0.5;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: on ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: KanvaColors.cream.withValues(alpha: on ? 1 : 0.4),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 36, 32, 24),
                      child: Column(
                        children: [
                          Text(_copy[i].$1, textAlign: TextAlign.center, style: title),
                          const SizedBox(height: 10),
                          Text(_copy[i].$2, textAlign: TextAlign.center, style: line),
                          const Spacer(),
                          SizedBox(
                            height: 52,
                            width: double.infinity,
                            child: i == 2
                                ? ElevatedButton(
                                    onPressed: _done,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: KanvaColors.cream,
                                      foregroundColor: KanvaColors.primary,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                                    ),
                                    child: Text('Get started', style: GoogleFonts.inknutAntiqua(fontSize: 18)),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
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
    final breathe = page >= 1.85 ? 1 + 0.04 * math.sin(motion * math.pi) : 1.0;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(breathe);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawCircle(center, size.width / 2, Paint()..color = KanvaColors.cream);
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: size.width / 2)));

    final toBox = page.clamp(0.0, 1.0);
    final toWear = (page - 1).clamp(0.0, 1.0);

    if (toBox < 1) {
      _tee(canvas, center, 1 - toBox * 0.35, 1 - toBox, toBox < 0.08 ? motion : 1);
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
      ..moveTo(-34, 50)
      ..lineTo(-34, -6)
      ..lineTo(-58, -8)
      ..lineTo(-58, -30)
      ..quadraticBezierTo(-36, -20, -16, -40)
      ..quadraticBezierTo(0, -26, 16, -40)
      ..quadraticBezierTo(36, -20, 58, -30)
      ..lineTo(58, -8)
      ..lineTo(34, -6)
      ..lineTo(34, 50)
      ..quadraticBezierTo(0, 62, -34, 50)
      ..close();
  }

  void _mark(Canvas canvas, double trim, Color color) {
    final path = Path()
      ..moveTo(-16, 6)
      ..quadraticBezierTo(-2, 26, 16, -4);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * trim.clamp(0, 1)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _tee(Canvas canvas, Offset c, double scale, double opacity, double trim) {
    canvas.save();
    canvas.translate(c.dx, c.dy + 8);
    canvas.scale(scale);
    canvas.drawPath(_shirt(), Paint()..color = KanvaColors.primary.withValues(alpha: opacity));
    _mark(canvas, trim, KanvaColors.cream.withValues(alpha: opacity));
    canvas.restore();
  }

  void _parcel(Canvas canvas, Offset c, double opacity, double dot) {
    final ink = KanvaColors.primary.withValues(alpha: opacity);
    final tape = KanvaColors.cream.withValues(alpha: opacity);
    canvas.save();
    canvas.translate(c.dx, c.dy + 6);
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-44, -34, 88, 70), const Radius.circular(8)), Paint()..color = ink);
    final band = Paint()
      ..color = tape
      ..strokeWidth = 8;
    canvas.drawLine(const Offset(0, -34), const Offset(0, 36), band);
    canvas.drawLine(const Offset(-44, -2), const Offset(44, -2), band);
    canvas.restore();

    final angle = -2.5 + dot * 2.3;
    canvas.drawCircle(c + Offset(math.cos(angle) * 74, math.sin(angle) * 42), 6, Paint()..color = ink);
  }

  void _wear(Canvas canvas, Offset c, double t) {
    canvas.save();
    canvas.translate(c.dx, c.dy + 16);
    canvas.scale(0.82 + 0.18 * t);
    final ink = KanvaColors.primary.withValues(alpha: t);
    canvas.drawCircle(const Offset(0, -70), 15, Paint()..color = ink);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -58, 12, 14), const Radius.circular(4)),
      Paint()..color = ink,
    );
    canvas.drawPath(_shirt(), Paint()..color = ink);
    _mark(canvas, 1, KanvaColors.cream.withValues(alpha: t));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.page != page || old.motion != motion;
}
