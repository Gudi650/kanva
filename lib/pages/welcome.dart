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
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
      ..addListener(tick)
      ..forward();
    _pages.addListener(() {
      final page = _pages.page;
      if (page == null || page == _page) return;
      setState(() => _page = page);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final path in _PhotoScene.frames) {
      precacheImage(AssetImage(path), context);
    }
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
                  child: _PhotoScene(page: _page, motion: Curves.easeInOut.transform(_motion.value)),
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


class _PhotoScene extends StatelessWidget {
  static const frames = [
    'assets/welcome/seq00.jpg',
    'assets/welcome/seq01.jpg',
    'assets/welcome/seq02.jpg',
    'assets/welcome/seq03.jpg',
    'assets/welcome/seq04.jpg',
    'assets/welcome/seq05.jpg',
    'assets/welcome/seq06.jpg',
    'assets/welcome/seq07.jpg',
    'assets/welcome/seq08.jpg',
    'assets/welcome/seq09.jpg',
    'assets/welcome/seq10.jpg',
    'assets/welcome/seq11.jpg',
    'assets/welcome/seq12.jpg',
    'assets/welcome/seq13.jpg',
    'assets/welcome/seq14.jpg',
    'assets/welcome/seq15.jpg',
  ];

  static const _ends = [4, 11, 15];

  final double page;
  final double motion;
  const _PhotoScene({required this.page, required this.motion});

  int _index() {
    final nearest = page.round().clamp(0, 2);
    if ((page - nearest).abs() > 0.08) {
      final pos = (page / 2).clamp(0.0, 1.0) * (frames.length - 1);
      return pos.round().clamp(0, frames.length - 1);
    }
    final start = nearest == 0 ? 0 : _ends[nearest - 1] + 1;
    final end = _ends[nearest];
    final t = motion.clamp(0.0, 1.0);
    if (t >= 1) return end;
    return start + ((end - start) * t).floor();
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(frames[_index()], fit: BoxFit.contain);
  }
}
