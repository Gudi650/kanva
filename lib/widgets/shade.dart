import 'package:flutter/material.dart';
import '../theme/theme.dart';

List<String> splitShades(String raw) => raw
    .replaceAll(RegExp(r'[\[\]{}]'), '')
    .split(',')
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .toList();

Color? namedShade(String name) {
  switch (name.trim().toLowerCase()) {
    case 'white':
      return Colors.white;
    case 'black':
      return Colors.black;
    case 'red':
      return Colors.red;
    case 'blue':
    case 'navy':
      return KanvaColors.primary;
    case 'cream':
      return KanvaColors.cream;
    case 'green':
      return KanvaColors.success;
    case 'grey':
    case 'gray':
      return Colors.grey;
    case 'yellow':
    case 'gold':
      return KanvaColors.starYellow;
    case 'brown':
    case 'khaki':
      return Colors.brown;
    case 'pink':
      return Colors.pink;
    case 'orange':
      return Colors.orange;
    case 'purple':
      return Colors.purple;
    case 'maroon':
      return const Color(0xFF800000);
    case 'beige':
      return const Color(0xFFF5F5DC);
    default:
      return null;
  }
}

String hexOf(Color color) => '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';

Color? shadeOf(String hex) {
  var s = hex.trim().replaceFirst('#', '');
  if (s.length == 6) s = 'ff$s';
  if (s.length != 8) return null;
  final n = int.tryParse(s, radix: 16);
  return n == null ? null : Color(n);
}

List<String> alignShades(List<String> previousNames, List<String> previousCodes, List<String> names) {
  final next = <String>[];
  for (var i = 0; i < names.length; i++) {
    final same = i < previousNames.length && previousNames[i].toLowerCase() == names[i].toLowerCase();
    if (same && i < previousCodes.length && previousCodes[i].isNotEmpty) {
      next.add(previousCodes[i]);
    } else {
      final known = namedShade(names[i]);
      next.add(known == null ? '' : hexOf(known));
    }
  }
  return next;
}

Future<Color?> pickShade(BuildContext context, Color start) {
  var color = start;
  return showDialog<Color>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF2A2A2A),
      contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      content: _ShadeBoard(start: start, onChanged: (c) => color = c),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
        TextButton(onPressed: () => Navigator.pop(ctx, color), child: const Text('Use', style: TextStyle(color: KanvaColors.cream))),
      ],
    ),
  );
}

class _ShadeBoard extends StatefulWidget {
  final Color start;
  final ValueChanged<Color> onChanged;
  const _ShadeBoard({required this.start, required this.onChanged});

  @override
  State<_ShadeBoard> createState() => _ShadeBoardState();
}

class _ShadeBoardState extends State<_ShadeBoard> {
  late HSVColor hsv = HSVColor.fromColor(widget.start);

  void _set(HSVColor next) {
    setState(() => hsv = next);
    widget.onChanged(next.toColor());
  }

  void _square(Offset local, Size size) {
    final s = (local.dx / size.width).clamp(0.0, 1.0);
    final v = (1 - local.dy / size.height).clamp(0.0, 1.0);
    _set(hsv.withSaturation(s).withValue(v));
  }

  void _hue(Offset local, double width) {
    _set(hsv.withHue((local.dx / width).clamp(0.0, 1.0) * 360));
  }

  @override
  Widget build(BuildContext context) {
    const square = Size(190, 150);
    const bar = 260.0;
    final hue = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    return SizedBox(
      width: bar,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: square.height,
            child: Row(
              children: [
                Container(width: 64, height: square.height, color: hsv.toColor()),
                const SizedBox(width: 6),
                GestureDetector(
                  onPanDown: (d) => _square(d.localPosition, square),
                  onPanUpdate: (d) => _square(d.localPosition, square),
                  child: SizedBox(
                    width: square.width,
                    height: square.height,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white, hue])),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Colors.black],
                              ),
                            ),
                            child: SizedBox(width: 190, height: 150),
                          ),
                        ),
                        Positioned(
                          left: hsv.saturation * square.width - 8,
                          top: (1 - hsv.value) * square.height - 8,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onPanDown: (d) => _hue(d.localPosition, bar),
            onPanUpdate: (d) => _hue(d.localPosition, bar),
            child: SizedBox(
              width: bar,
              height: 22,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: LinearGradient(
                        colors: [for (var i = 0; i <= 12; i++) HSVColor.fromAHSV(1, i * 30.0, 1, 1).toColor()],
                      ),
                    ),
                  ),
                  Positioned(
                    left: (hsv.hue / 360) * bar - 11,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hue,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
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

class ShadeDots extends StatelessWidget {
  final List<String> names;
  final List<String> codes;
  final ValueChanged<int>? onTap;

  const ShadeDots({super.key, required this.names, required this.codes, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (names.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (var i = 0; i < names.length; i++)
          GestureDetector(
            onTap: onTap == null ? null : () => onTap!(i),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: i < codes.length ? (shadeOf(codes[i]) ?? KanvaColors.inputBg) : KanvaColors.inputBg,
                  child: (i >= codes.length || codes[i].isEmpty)
                      ? const Icon(Icons.add, size: 16, color: KanvaColors.primary)
                      : null,
                ),
                const SizedBox(height: 4),
                Text(names[i], style: const TextStyle(fontSize: 11, color: KanvaColors.textMid)),
              ],
            ),
          ),
      ],
    );
  }
}
