import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/theme.dart';
import '../../services/products_service.dart';
import '../../services/shop_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/shade.dart';

class PostProduct extends StatefulWidget {
  const PostProduct({super.key});

  @override
  State<PostProduct> createState() => _PostProductState();
}

class _PostProductState extends State<PostProduct> {
  static const _categories = ['Men', 'Women', 'Kids', 'Accessories'];
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _sizes = TextEditingController();
  final _colors = TextEditingController();
  final _desc = TextEditingController();
  String _category = 'Men';
  String _typeId = '';
  List<Map<String, dynamic>> _types = [];
  List<String> _colorNames = [];
  List<String> _colorCodes = [];
  bool _busy = false;
  final List<Uint8List> _photos = [];

  @override
  void initState() {
    super.initState();
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    final rows = await ProductsService().typesFor(_category);
    if (!mounted) return;
    setState(() {
      _types = rows;
      if (!rows.any((t) => t['id'] == _typeId)) _typeId = '';
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _sizes.dispose();
    _colors.dispose();
    _desc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Post product'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottom + 24),
        children: [
          _field(_name, 'Product name', Icons.checkroom_outlined),
          const SizedBox(height: 12),
          _field(_price, 'Price', Icons.local_offer_outlined, TextInputType.number),
          const SizedBox(height: 12),
          _field(_stock, 'Stock', Icons.inventory_2_outlined, TextInputType.number),
          const SizedBox(height: 16),
          Text('Category', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textMid)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in _categories)
              GestureDetector(
                onTap: () {
                  setState(() => _category = c);
                  _loadTypes();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _category == c ? KanvaColors.primary : KanvaColors.inputBg,
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Text(c, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: _category == c ? KanvaColors.cream : KanvaColors.textDark)),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Text('Type', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textMid)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in _types)
              GestureDetector(
                onTap: () => setState(() => _typeId = '${t['id']}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _typeId == '${t['id']}' ? KanvaColors.primary : KanvaColors.inputBg,
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Text('${t['name']}', style: GoogleFonts.inknutAntiqua(fontSize: 12, color: _typeId == '${t['id']}' ? KanvaColors.cream : KanvaColors.textDark)),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          _field(_sizes, 'Sizes, separated by commas', Icons.straighten),
          const SizedBox(height: 12),
          _field(_colors, 'Colors, separated by commas', Icons.palette_outlined, null, _onColors),
          const SizedBox(height: 8),
          ShadeDots(names: _colorNames, codes: _colorCodes, onTap: _pickColor),
          const SizedBox(height: 12),
          _field(_desc, 'Description', Icons.notes_outlined),
          const SizedBox(height: 16),
          Text('Photos', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textMid)),
          const SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(_photos[i], width: 72, height: 72, fit: BoxFit.cover),
                    ),
                  ),
                GestureDetector(
                  onTap: _addPhotos,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: KanvaColors.inputBg, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.add_a_photo_outlined, color: KanvaColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          KButton(
            label: 'Post product',
            color: KanvaColors.primary,
            busy: _busy,
            onTap: () async {
              final name = _name.text.trim();
              final price = double.tryParse(_price.text.trim());
              if (_busy) return;
              if (name.isEmpty) {
                showAppError(context, 'Enter a product name');
                return;
              }
              if (price == null) {
                showAppError(context, 'Enter a valid price');
                return;
              }
              if (_types.isNotEmpty && _typeId.isEmpty) {
                showAppError(context, 'Choose a type');
                return;
              }
              if (_colorCodes.any((c) => c.isEmpty)) {
                showAppError(context, 'Pick a shade for each color');
                return;
              }
              setState(() => _busy = true);
              try {
                await ShopService().postProduct(
                  name: name,
                  price: price,
                  stock: int.tryParse(_stock.text.trim()) ?? 0,
                  category: _category,
                  typeId: _typeId,
                  sizes: _sizes.text,
                  colors: _colors.text,
                  colorCodes: _colorCodes.join(', '),
                  description: _desc.text.trim(),
                  images: _photos,
                );
                if (mounted) Navigator.pop(context, true);
              } catch (e) {
                if (mounted) showAppError(context, e);
              } finally {
                if (mounted) setState(() => _busy = false);
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _addPhotos() async {
    final picked = await ImagePicker().pickMultiImage(maxWidth: 1200, maxHeight: 1200, imageQuality: 60);
    if (picked.isEmpty || !mounted) return;
    final bytes = <Uint8List>[for (final f in picked) await f.readAsBytes()];
    setState(() => _photos.addAll(bytes));
  }

  void _onColors(String raw) {
    final names = splitShades(raw);
    setState(() {
      _colorCodes = alignShades(_colorNames, _colorCodes, names);
      _colorNames = names;
    });
  }

  Future<void> _pickColor(int i) async {
    final start = i < _colorCodes.length ? (shadeOf(_colorCodes[i]) ?? Colors.grey) : Colors.grey;
    final picked = await pickShade(context, start);
    if (picked == null || !mounted) return;
    setState(() => _colorCodes[i] = hexOf(picked));
  }

  Widget _field(TextEditingController c, String hint, IconData icon, [TextInputType? type, ValueChanged<String>? onChanged]) => TextField(
    controller: c,
    keyboardType: type,
    onChanged: onChanged,
    style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textLight),
      prefixIcon: Icon(icon, color: KanvaColors.primary),
      filled: true,
      fillColor: KanvaColors.inputBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(60), borderSide: BorderSide.none),
    ),
  );
}
