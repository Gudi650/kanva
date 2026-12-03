import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/theme.dart';
import '../widgets/app_error.dart';
import 'logout.dart';
import 'shop/create_shop.dart';
import 'shop/shop_nav.dart';
import '../services/shop_service.dart';
import '../services/profile_service.dart';
import '../services/order_service.dart';
import '../services/favourite_service.dart';
import 'order_details.dart';
import 'orders.dart';
import '../widgets/skeleton.dart';

class AccountActivity extends StatefulWidget {
  const AccountActivity({super.key});

  @override
  State<AccountActivity> createState() => _AccountActivityState();
}

class _AccountActivityState extends State<AccountActivity> {

  Map<String, dynamic> _profile = {};
  List<Map<String, dynamic>> _orders = [];
  Uint8List? _avatar;
  bool _loading = true;
  bool _avatarBusy = false;
  bool _edit = false;
  bool _saving = false;
  int _saved = 0;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _place = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  //pick a photo, crop it to a square, then save it
  Future<void> _pickAvatar() async {

    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null) return;
    
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      maxWidth: 400,
      maxHeight: 400,
      compressQuality: 60,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(toolbarTitle: 'Crop photo', lockAspectRatio: true),
        IOSUiSettings(title: 'Crop photo', aspectRatioLockEnabled: true),
      ],
    );
    if (cropped == null || !mounted) return;
    final bytes = await cropped.readAsBytes();
    final previous = _avatar;
    setState(() { _avatarBusy = true; _avatar = bytes; });
    try {
      await ProfileService().setAvatar(bytes);
    } catch (e) {
      if (!mounted) return;
      setState(() => _avatar = previous);
      showAppError(context, e);
    } finally {
      if (mounted) setState(() => _avatarBusy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _place.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_edit) {
      _name.text = '${_profile['full_name'] ?? ''}';
      _phone.text = '${_profile['phone'] ?? ''}';
      _place.text = '${_profile['location'] ?? ''}';
      setState(() => _edit = true);
      return;
    }
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final name = _name.text.trim();
      final phone = _phone.text.trim();
      final place = _place.text.trim();
      await ProfileService().updateProfile(name: name, phone: phone, location: place);
      if (!mounted) return;
      setState(() {
        _profile['full_name'] = name;
        _profile['phone'] = phone;
        _profile['location'] = place;
        _edit = false;
      });
    } catch (e) {
      if (mounted) showAppError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _load() async {
    final row = await ProfileService().getProfile();

    var orders = <Map<String, dynamic>>[];

    try {
      orders = await OrderService().getMyOrders();
    } catch (_) {}
    final photo = await ProfileService().loadAvatar();
    var saved = 0;
    try {
      saved = (await FavouriteService().getLoggedInUserFavourites()).length;
    } catch (_) {}
    if (mounted) setState(() { _profile = row; _orders = orders; _avatar = photo; _saved = saved; _loading = false; });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KanvaColors.background,
      appBar: const KAppBar(title: 'Kanva'),
      body: RefreshIndicator(
        color: KanvaColors.primary,
        onRefresh: _load,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // Profile header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              decoration: const BoxDecoration(
                color: KanvaColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: KanvaColors.accent,
                        backgroundImage: _avatar == null ? null : MemoryImage(_avatar!),
                        child: _avatar == null
                            ? const Icon(Icons.person, size: 48, color: KanvaColors.primary)
                            : null,
                      ),
                      if (_avatarBusy)
                        Container(
                          width: 92,
                          height: 92,
                          decoration: const BoxDecoration(color: Colors.black38, shape: BoxShape.circle),
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                        ),
                      Positioned(
                        bottom: 0, right: 0,
                        child: GestureDetector(
                          onTap: _avatarBusy ? null : _pickAvatar,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: const Icon(Icons.edit, size: 14, color: KanvaColors.primary),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_loading) ...[
                    const SkeletonBar(width: 160, height: 18, color: KanvaColors.cream),
                    const SizedBox(height: 8),
                    const SkeletonBar(width: 120, height: 12, color: KanvaColors.cream),
                  ] else ...[
                    Text('${_profile['full_name'] ?? ''}',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('${_profile['email'] ?? ''}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _StatChip(label: 'Orders', value: _loading ? '–' : '${_orders.length}'),
                      SizedBox(width: 24),
                      _StatChip(label: 'Saved', value: _loading ? '–' : '$_saved'),
                      SizedBox(width: 24),
                      _StatChip(label: 'Reviews', value: '0'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Personal Info',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
                  const SizedBox(height: 12),
                  KCard(
                    padding: EdgeInsets.zero,
                    child: _loading
                        ? Column(children: [
                            for (var i = 0; i < 4; i++) ...[
                              const ListTile(
                                leading: CircleAvatar(radius: 11, backgroundColor: KanvaColors.divider),
                                title: Align(alignment: Alignment.centerLeft, child: SkeletonBar(width: 150, height: 14)),
                              ),
                              if (i < 3) const Divider(height: 1, color: KanvaColors.divider),
                            ],
                          ])
                        : Column(children: [
                      _InfoTile(icon: Icons.person_outline, label: 'Full Name', value: '${_profile['full_name'] ?? ''}', field: _edit ? _name : null),
                      const Divider(height: 1, color: KanvaColors.divider),
                      _InfoTile(icon: Icons.email_outlined, label: 'Email', value: '${_profile['email'] ?? ''}'),
                      const Divider(height: 1, color: KanvaColors.divider),
                      _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: '${_profile['phone'] ?? ''}', field: _edit ? _phone : null),
                      const Divider(height: 1, color: KanvaColors.divider),
                      _InfoTile(icon: Icons.location_on_outlined, label: 'Location', value: '${_profile['location'] ?? ''}'.isEmpty ? 'Location Adress' : '${_profile['location']}', field: _edit ? _place : null),
                    ]),
                  ),

                  const SizedBox(height: 20),
                  const Text('Shop',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
                  const SizedBox(height: 12),
                  KCard(
                    padding: EdgeInsets.zero,
                    onTap: () async {
                      final shop = await ShopService().getMine();
                      if (!context.mounted) return;
                      Navigator.push(context, MaterialPageRoute(
                        builder: (_) => shop == null ? const CreateShop() : const ShopNav(),
                      ));
                    },
                    child: const ListTile(
                      leading: Icon(Icons.storefront_outlined, color: KanvaColors.primary),
                      title: Text('My shop', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: KanvaColors.textDark)),
                      subtitle: Text('Post products and track sales', style: TextStyle(fontSize: 12, color: KanvaColors.textLight)),
                      trailing: Icon(Icons.chevron_right, color: KanvaColors.textLight, size: 20),
                    ),
                  ),

                  const SizedBox(height: 20),
                  
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Order History',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: KanvaColors.textDark)),
                    GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Orders())),
                      child: const Text('See all', style: TextStyle(fontSize: 13, color: KanvaColors.primary)),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  if (_loading)
                    KCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        for (var i = 0; i < 2; i++) ...[
                          const ListTile(
                            leading: CircleAvatar(radius: 11, backgroundColor: KanvaColors.divider),
                            title: Align(alignment: Alignment.centerLeft, child: SkeletonBar(width: 150, height: 14)),
                          ),
                          if (i < 1) const Divider(height: 1, color: KanvaColors.divider),
                        ],
                      ]),
                    )
                  else if (_orders.isEmpty)
                    const Text('No orders yet', style: TextStyle(fontSize: 13, color: KanvaColors.textLight))
                  else
                    ..._orders.take(2).map((o) {
                      final status = '${o['status'] ?? 'pending'}';
                      final color = orderStageColor(status);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: KCard(
                          onTap: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => OrderDetails(order: o),
                          )),
                          child: Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: KanvaColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.receipt_long_outlined, color: KanvaColors.primary),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(orderShopName(o),
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: KanvaColors.textDark)),
                              Text('${orderDate(o['created_at'])} · ${orderTsh(o['total'])}',
                                  style: const TextStyle(fontSize: 12, color: KanvaColors.textLight)),
                            ])),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(orderStageLabel(status),
                                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ]),
                        ),
                      );
                    }),

                  const SizedBox(height: 12),
                  KButton(label: _edit ? 'Save' : 'Edit', busy: _saving, onTap: _saveProfile),
                  const SizedBox(height: 12),
                  KButton(
                    label: 'Log Out',
                    color: KanvaColors.error,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Logout())),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
  ]);
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final TextEditingController? field;

  const _InfoTile({required this.icon, required this.label, this.value, this.field});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: KanvaColors.primary, size: 22),
    title: Text(label, style: const TextStyle(fontSize: 12, color: KanvaColors.textMid)),
    subtitle: field != null
        ? TextField(
            controller: field,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: KanvaColors.textDark),
            decoration: const InputDecoration(isDense: true, border: InputBorder.none, contentPadding: EdgeInsets.zero),
          )
        : value != null
            ? Text(value!, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: KanvaColors.textDark))
            : null,
    trailing: field == null ? const Icon(Icons.chevron_right, color: KanvaColors.textLight, size: 20) : null,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
  );
}