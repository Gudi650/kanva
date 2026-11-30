import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  int _chapter = 0;

  static const _copy = [
    ('01', 'Design it.', 'Pick a piece. Make it yours.'),
    ('02', 'We send it.', 'Printed and on its way.'),
    ('03', 'Wear it.', 'Made for creators.'),
  ];

  @override
  void initState() {
    super.initState();
    _motion =
        AnimationController(
            vsync: this,
            duration: Duration(milliseconds: _PhotoScene.frames.length * 340),
          )
          ..addListener(_onFilm)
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

  void _done() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_welcome', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => widget.next),
    );
  }

  int _frame() {
    final count = _PhotoScene.frames.length;
    return (_motion.value.clamp(0.0, 1.0) * count).floor().clamp(0, count - 1);
  }

  void _onFilm() {
    final chapter = _PhotoScene.chapterOf(_frame());
    if (chapter != _chapter && _pages.hasClients) {
      _chapter = chapter;
      if ((_pages.page ?? 0).round() != chapter) {
        _pages.animateToPage(
          chapter,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        );
      }
    }
    setState(() {});
  }

  void _advance() {
    if (_chapter >= 2) {
      _done();
      return;
    }
    final start = _PhotoScene.ends[_chapter] + 1;
    _chapter += 1;
    _motion.value = start / _PhotoScene.frames.length;
    _pages.animateToPage(
      _chapter,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final last = _chapter >= 2;
    final word = GoogleFonts.inknutAntiqua(
      fontSize: 20,
      fontWeight: FontWeight.w300,
      color: KanvaColors.cream,
      letterSpacing: 3,
    );
    final index = GoogleFonts.inknutAntiqua(
      fontSize: 12,
      color: KanvaColors.cream.withValues(alpha: 0.7),
      letterSpacing: 4,
    );
    final title = GoogleFonts.inknutAntiqua(
      fontSize: 34,
      color: KanvaColors.cream,
    );
    final line = GoogleFonts.inknutAntiqua(
      fontSize: 15,
      height: 1.45,
      color: KanvaColors.cream.withValues(alpha: 0.9),
    );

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
                            child: Text(
                              'Skip',
                              style: GoogleFonts.inknutAntiqua(
                                color: KanvaColors.cream,
                                fontSize: 14,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: _PhotoScene(index: _frame()),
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
                        color: KanvaColors.cream.withValues(
                          alpha: on ? 1 : 0.35,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  }),
                ),
                Expanded(
                  flex: 2,
                  child: PageView(
                    controller: _pages,
                    physics: const NeverScrollableScrollPhysics(),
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
                                Text(
                                  _copy[i].$2,
                                  textAlign: TextAlign.center,
                                  style: title,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _copy[i].$3,
                                  textAlign: TextAlign.center,
                                  style: line,
                                ),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Row(
                          key: ValueKey(last),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              last ? 'Get started' : 'Next',
                              style: GoogleFonts.inknutAntiqua(fontSize: 18),
                            ),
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _PhotoScene extends StatelessWidget {
  static const frames = [
    'assets/welcome/pen0.jpg',
    'assets/welcome/pen1.jpg',
    'assets/welcome/pen2.jpg',
    'assets/welcome/pen3.jpg',
    'assets/welcome/film00.jpg',
    'assets/welcome/film01.jpg',
    'assets/welcome/film02.jpg',
    'assets/welcome/film03.jpg',
    'assets/welcome/film04.jpg',
    'assets/welcome/film05.jpg',
    'assets/welcome/film06.jpg',
    'assets/welcome/film07.jpg',
    'assets/welcome/film08.jpg',
    'assets/welcome/film09.jpg',
    'assets/welcome/film10.jpg',
    'assets/welcome/film11.jpg',
    'assets/welcome/film12.jpg',
    'assets/welcome/film13.jpg',
    'assets/welcome/film14.jpg',
    'assets/welcome/film15.jpg',
    'assets/welcome/film16.jpg',
    'assets/welcome/film17.jpg',
    'assets/welcome/film19.jpg',
    'assets/welcome/film21.jpg',
    'assets/welcome/film23.jpg',
    'assets/welcome/film24.jpg',
    'assets/welcome/film25.jpg',
  ];

  static const ends = [11, 21, 26];
  static const bikeStart = 17;
  static const bikeEnd = 21;

  static int chapterOf(int frame) {
    for (var i = 0; i < ends.length; i++) {
      if (frame <= ends[i]) return i;
    }
    return 2;
  }

  final int index;
  const _PhotoScene({required this.index});

  @override
  Widget build(BuildContext context) {
    final riding = index >= bikeStart && index <= bikeEnd;
    final dx = riding ? (index - bikeStart) * 36.0 : 0.0;
    return Transform.translate(
      offset: Offset(dx, 0),
      child: Image.asset(frames[index], fit: BoxFit.contain),
    );
  }
}
