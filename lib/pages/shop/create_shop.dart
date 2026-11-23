import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/shop_service.dart';
import 'shop_nav.dart';

class CreateShop extends StatefulWidget {
  const CreateShop({super.key});

  @override
  State<CreateShop> createState() => _CreateShopState();
}

class _CreateShopState extends State<CreateShop> {
  final _name = TextEditingController();
  final _location = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Create shop'),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, bottom + 24),
        children: [
          const Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: KanvaColors.cream,
              child: Icon(Icons.storefront, size: 36, color: KanvaColors.primary),
            ),
          ),
          const SizedBox(height: 16),
          Text('Open your shop', textAlign: TextAlign.center, style: GoogleFonts.inknutAntiqua(fontSize: 18, color: KanvaColors.textDark)),
          const SizedBox(height: 6),
          Text('Buyers will see this name and location.', textAlign: TextAlign.center, style: GoogleFonts.inknutAntiqua(fontSize: 12, color: KanvaColors.textMid)),
          const SizedBox(height: 24),
          _field(_name, 'Shop name', Icons.storefront_outlined),
          const SizedBox(height: 12),
          _field(_location, 'Location', Icons.location_on_outlined),
          const SizedBox(height: 24),
          KButton(
            label: 'Create shop',
            color: KanvaColors.primary,
            busy: _busy,
            onTap: () async {
              final name = _name.text.trim();
              final location = _location.text.trim();
              if (name.isEmpty || location.isEmpty || _busy) return;
              setState(() => _busy = true);
              try {
                
                await ShopService().createShop(name, location);

                if (mounted) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ShopNav()));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                }
              } finally {
                if (mounted) setState(() => _busy = false);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, IconData icon) => TextField(
    controller: controller,
    style: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textDark),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inknutAntiqua(fontSize: 14, color: KanvaColors.textLight),
      prefixIcon: Icon(icon, color: KanvaColors.primary),
      filled: true,
      fillColor: KanvaColors.inputBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(60), borderSide: BorderSide.none),
    ),
  );
}
