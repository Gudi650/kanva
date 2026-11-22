import 'package:flutter/material.dart';
import 'shop_hub.dart';
import 'shop_products.dart';
import 'shop_orders.dart';

class ShopNav extends StatefulWidget {
  const ShopNav({super.key});

  @override
  State<ShopNav> createState() => _ShopNavState();
}

class _ShopNavState extends State<ShopNav> {
  int _index = 0;

  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.receipt_long_outlined, 'Orders'),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index = 0);
      },
      child: Scaffold(
        backgroundColor: const Color.fromRGBO(228, 235, 255, 1),
        body: Stack(children: [
          IndexedStack(
            index: _index,
            children: const [ShopHub(), ShopProducts(), ShopOrders()],
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: const Color.fromRGBO(245, 245, 245, 1),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < _items.length; i++)
                    GestureDetector(
                      onTap: () => setState(() => _index = i),
                      child: Container(
                        height: _index == i ? 48 : 44,
                        width: _index == i ? 118 : 44,
                        margin: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: _index == i ? const Color.fromRGBO(85, 101, 175, 1) : Colors.white,
                          shape: _index == i ? BoxShape.rectangle : BoxShape.circle,
                          borderRadius: _index == i ? BorderRadius.circular(40) : null,
                        ),
                        child: _index == i
                            ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(_items[i].$1, color: Colors.white, size: 18),
                                const SizedBox(width: 4),
                                Text(_items[i].$2, style: const TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'Inknut Antiqua')),
                              ])
                            : Icon(_items[i].$1, color: Colors.black),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
