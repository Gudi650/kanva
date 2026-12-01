import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/theme.dart';
import '../../services/products_service.dart';
import '../../services/shop_service.dart';
import '../../widgets/app_error.dart';
import '../../widgets/shade.dart';
import '../../widgets/add_item.dart';
import '../product_details.dart';
import '../../widgets/product_photo.dart';

class ShopProductDetails extends StatefulWidget {
  final Map<String, String> product;
  const ShopProductDetails({super.key, required this.product});

  @override
  State<ShopProductDetails> createState() => _ShopProductDetailsState();
}

class _ShopProductDetailsState extends State<ShopProductDetails> {
  late final _name = TextEditingController(text: widget.product['name']);
  late final _price = TextEditingController(text: widget.product['price']);
  late final _desc = TextEditingController(text: widget.product['description']);
  late final _sizes = TextEditingController(text: widget.product['sizes']);
  late final _colors = TextEditingController(text: widget.product['colors']);
  late int _stock = int.tryParse(widget.product['stock'] ?? '') ?? 0;
  late bool _hidden;
  String _typeId = '';
  List<Map<String, dynamic>> _types = [];
  List<String> _colorNames = [];
  List<String> _colorCodes = [];
  bool _edit = false;
  bool _busy = false;
  late List<String> _urls;
  final List<Uint8List> _new = [];
  int _shot = 0;
  final _page = PageController();

  @override
  void initState() {
    super.initState();
    _urls = imageUrls(widget.product);
    _hidden = widget.product['hidden'] == 'true';
    _typeId = widget.product['type_id'] ?? '';
    _colorNames = splitShades(widget.product['colors'] ?? '');
    _colorCodes = alignShades(const [], const [], _colorNames);
    final saved = splitShades(widget.product['color_codes'] ?? '');
    for (var i = 0; i < saved.length && i < _colorCodes.length; i++) {
      if (saved[i].isNotEmpty) _colorCodes[i] = saved[i];
    }
    _loadTypes();
  }

  Future<void> _loadTypes() async {
    final rows = await ProductsService().typesFor(widget.product['category'] ?? '');
    if (mounted) setState(() => _types = rows);
  }

  String get _typeName {
    for (final t in _types) {
      if ('${t['id']}' == _typeId) return '${t['name']}';
    }
    return widget.product['type'] ?? '';
  }

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _price.dispose();
    _desc.dispose();
    _sizes.dispose();
    _colors.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Product'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, bottom + 24),
        children: [
          Stack(
            children: [
              SizedBox(
                height: 200,
                child: PageView(
                  controller: _page,
                  onPageChanged: (i) => setState(() => _shot = i),
                  children: [
                    if (_urls.isEmpty && _new.isEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: const ProductPhoto('', height: 200, width: double.infinity),
                      ),
                    for (final src in _urls)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: ProductPhoto(src, height: 200, width: double.infinity),
                      ),
                    for (final bytes in _new)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.memory(bytes, height: 200, width: double.infinity, fit: BoxFit.cover),
                      ),
                  ],
                ),
              ),
              if (_edit && (_urls.isNotEmpty || _new.isNotEmpty))
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_shot < _urls.length) {
                          _urls.removeAt(_shot);
                        } else {
                          _new.removeAt(_shot - _urls.length);
                        }
                        final last = _urls.length + _new.length - 1;
                        if (_shot > last) _shot = last < 0 ? 0 : last;
                      });
                      if (_page.hasClients && _urls.length + _new.length > 0) _page.jumpToPage(_shot);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close, size: 18, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _urls.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: ProductPhoto(_urls[i], width: 72, height: 72)),
                      if (_edit) Positioned(top: 2, right: 2, child: GestureDetector(onTap: () => setState(() => _urls.removeAt(i)), child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), child: const Icon(Icons.close, size: 14, color: Colors.white)))),
                    ]),
                  ),
                for (var i = 0; i < _new.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(children: [
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.memory(_new[i], width: 72, height: 72, fit: BoxFit.cover)),
                      if (_edit) Positioned(top: 2, right: 2, child: GestureDetector(onTap: () => setState(() => _new.removeAt(i)), child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), child: const Icon(Icons.close, size: 14, color: Colors.white)))),
                    ]),
                  ),
                if (_edit)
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
          const SizedBox(height: 16),
          if (_hidden) ...[
            Text('Hidden from buyers', style: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.error)),
            const SizedBox(height: 8),
          ],
          _edit ? _field(_name, 'Name') : Text(_name.text, style: GoogleFonts.inknutAntiqua(fontSize: 20, color: KanvaColors.textDark)),
          const SizedBox(height: 12),
          _row('Price', _edit
              ? SizedBox(width: 110, child: _field(_price, 'Price'))
              : Text('Tsh ${_price.text}', style: GoogleFonts.inknutAntiqua(fontSize: 16, color: KanvaColors.primary))),
          const SizedBox(height: 12),
          _row('Stock', _edit
              ? AddItem(count: _stock, min: _stock, onChanged: (n) => setState(() => _stock = n))
              : Text(_stock == 0 ? 'Out of stock' : '$_stock in stock', style: GoogleFonts.inknutAntiqua(fontSize: 16, color: _stock == 0 ? KanvaColors.error : KanvaColors.textDark))),
          const SizedBox(height: 12),
          KCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Type', style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
            const SizedBox(height: 6),
            _edit
                ? Wrap(spacing: 8, runSpacing: 8, children: [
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
                  ])
                : Text(_typeName.isEmpty ? 'Not set' : _typeName, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
          ])),
          const SizedBox(height: 12),
          _block('Description', _desc, 'Description'),
          const SizedBox(height: 12),
          _block('Sizes', _sizes, 'S, M, L'),
          const SizedBox(height: 12),
          KCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Colors', style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
            const SizedBox(height: 6),
            if (_edit) ...[
              _field(_colors, 'White, Black', onChanged: _onColors),
              const SizedBox(height: 8),
            ],
            ShadeDots(names: _colorNames, codes: _colorCodes, onTap: _edit ? _pickColor : null),
            if (!_edit && _colorNames.isEmpty) Text('Not set', style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
          ])),
          const SizedBox(height: 16),
          KButton(
            label: _edit ? 'Save' : 'Edit',
            color: KanvaColors.primary,
            busy: _busy,
            onTap: _save,
          ),
          const SizedBox(height: 12),
          KButton(label: _hidden ? 'Show in shop' : 'Hide from shop', busy: _busy, onTap: _toggleHidden),
          const SizedBox(height: 12),
          KButton(
            label: 'Preview',
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetails(preview: true, product: {
              'id': widget.product['id'] ?? '',
              'name': _name.text,
              'price': _price.text,
              'description': _desc.text,
              'sizes': _sizes.text,
              'colors': _colors.text,
              'color_codes': _colorCodes.join(', '),
              'image': _urls.isEmpty ? '' : _urls.first,
              'images': _urls.join('|'),
              'shop_id': 'shop',
            }))),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_edit) {
      setState(() => _edit = true);
      return;
    }
    final price = double.tryParse(_price.text.trim());
    if (_name.text.trim().isEmpty || price == null || _busy) return;
    if (_types.isNotEmpty && _typeId.isEmpty) return;
    if (_colorCodes.any((c) => c.isEmpty)) {
      showAppError(context, 'Pick a shade for each color');
      return;
    }
    setState(() => _busy = true);
    try {
      final urls = await ShopService().setImages(widget.product['id'] ?? '', _urls, _new);
      await ShopService().updateProduct(
        id: widget.product['id'] ?? '',
        name: _name.text.trim(),
        price: price,
        stock: _stock,
        sizes: _sizes.text,
        colors: _colors.text,
        colorCodes: _colorCodes.join(', '),
        description: _desc.text.trim(),
        typeId: _typeId,
      );
      if (mounted) setState(() { _edit = false; _urls = urls; _new.clear(); });
    } catch (e) {
      if (mounted) showAppError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleHidden() async {
    if (_busy) return;
    final next = !_hidden;
    setState(() => _busy = true);
    try {
      await ShopService().setHidden(widget.product['id'] ?? '', next);
      if (mounted) setState(() => _hidden = next);
    } catch (e) {
      if (mounted) showAppError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _row(String label, Widget value) => KCard(child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textMid)),
      value,
    ],
  ));

  Widget _block(String label, TextEditingController c, String hint) => KCard(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textLight)),
      const SizedBox(height: 6),
      _edit ? _field(c, hint) : Text(c.text, style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark)),
    ],
  ));

  Future<void> _addPhotos() async {
    final picked = await ImagePicker().pickMultiImage(maxWidth: 1200, maxHeight: 1200, imageQuality: 60);
    if (picked.isEmpty || !mounted) return;
    final bytes = <Uint8List>[for (final f in picked) await f.readAsBytes()];
    setState(() => _new.addAll(bytes));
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

  Widget _field(TextEditingController c, String hint, {ValueChanged<String>? onChanged}) => TextField(
    controller: c,
    onChanged: onChanged,
    style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark),
    decoration: InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: GoogleFonts.inknutAntiqua(fontSize: 13, color: KanvaColors.textLight),
      filled: true,
      fillColor: KanvaColors.inputBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
    ),
  );
}
