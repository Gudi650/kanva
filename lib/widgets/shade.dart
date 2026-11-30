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
      backgroundColor: KanvaColors.background,
      content: StatefulBuilder(
        builder: (ctx, setLocal) {
          final hsv = HSVColor.fromColor(color);
          void paint(HSVColor next) => setLocal(() => color = next.toColor());
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(radius: 28, backgroundColor: color),
              const SizedBox(height: 12),
              Slider(value: hsv.hue, max: 360, activeColor: KanvaColors.primary, onChanged: (v) => paint(hsv.withHue(v))),
              Slider(value: hsv.saturation, activeColor: KanvaColors.primary, onChanged: (v) => paint(hsv.withSaturation(v))),
              Slider(value: hsv.value, activeColor: KanvaColors.primary, onChanged: (v) => paint(hsv.withValue(v))),
            ],
          );
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, color), child: const Text('Use')),
      ],
    ),
  );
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
