import 'package:flutter/material.dart';

const kProductFallback = 'assets/images/shirt.jpg';

List<String> imageUrls(Map row) {
  final raw = row['product_images'];
  if (raw is List) {
    final list = [for (final e in raw) if (e is Map) Map<String, dynamic>.from(e)];
    list.sort((a, b) => (int.tryParse('${a['position']}') ?? 0).compareTo(int.tryParse('${b['position']}') ?? 0));
    final urls = [for (final m in list) if ('${m['url'] ?? ''}'.startsWith('http')) '${m['url']}'];
    if (urls.isNotEmpty) return urls;
  }
  final one = '${row['image'] ?? ''}';
  final saved = '${row['images'] ?? ''}';
  if (saved.contains('http')) return saved.split('|').where((s) => s.startsWith('http')).toList();
  return one.startsWith('http') ? [one] : const [];
}

String coverOf(Map row) {
  final urls = imageUrls(row);
  if (urls.isNotEmpty) return urls.first;
  final image = '${row['image'] ?? ''}';
  if (image.startsWith('assets/')) return image;
  return kProductFallback;
}

class ProductPhoto extends StatelessWidget {
  final String? src;
  final double? width;
  final double? height;
  final BoxFit fit;
  const ProductPhoto(this.src, {super.key, this.width, this.height, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(kProductFallback, width: width, height: height, fit: fit);
    final s = src ?? '';
    if (s.startsWith('http')) {
      return Image.network(s, width: width, height: height, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    if (s.startsWith('assets/')) {
      return Image.asset(s, width: width, height: height, fit: fit, errorBuilder: (_, _, _) => fallback);
    }
    return fallback;
  }
}
