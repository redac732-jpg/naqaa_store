import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'store_screen.dart';
import 'cart_and_orders.dart';

void main() => runApp(const NaqaaStoreApp());

class NaqaaStoreApp extends StatefulWidget {
  const NaqaaStoreApp({super.key});

  @override
  State<NaqaaStoreApp> createState() => _NaqaaStoreAppState();
}

class _NaqaaStoreAppState extends State<NaqaaStoreApp> {
  String _lang = 'ar';
  void _changeLang(String newLang) => setState(() => _lang = newLang);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NAQAA STORE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kTealPrimary,
        scaffoldBackgroundColor: kBgLight,
        appBarTheme: const AppBarTheme(
          backgroundColor: kTealPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: kTealPrimary,
          primary: kTealPrimary,
          secondary: kGoldAccent,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: kTealPrimary, width: 1.5),
          ),
        ),
      ),
      home: Directionality(
        textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: MainStoreNavigation(lang: _lang, onLangChanged: _changeLang),
      ),
    );
  }
}

class MainStoreNavigation extends StatefulWidget {
  final String lang;
  final Function(String) onLangChanged;
  const MainStoreNavigation({super.key, required this.lang, required this.onLangChanged});

  @override
  State<MainStoreNavigation> createState() => _MainStoreNavigationState();
}

class _MainStoreNavigationState extends State<MainStoreNavigation> {
  int _selectedIndex = 0;
  List<dynamic> _products = [];
  Map<String, dynamic> _settings = {};
  bool _isLoading = true;
  final List<Map<String, dynamic>> _cart = [];

  @override
  void initState() {
    super.initState();
    _fetchStoreData();
  }

  Future<void> _fetchStoreData() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse('$kBaseUrl/api.php?action=get_store_data'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) {
          setState(() {
            _products = data['products'] ?? [];
            _settings = data['settings'] ?? {};
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      final idx = _cart.indexWhere((e) => e['id'] == product['id']);
      if (idx >= 0) {
        _cart[idx]['qty'] = (_cart[idx]['qty'] as int) + 1;
      } else {
        final item = Map<String, dynamic>.from(product);
        item['qty'] = 1;
        _cart.add(item);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(widget.lang, 'added_msg')),
        duration: const Duration(seconds: 1),
        backgroundColor: kTealPrimary,
      ),
    );
  }

  void _updateQty(int index, int newQty) {
    setState(() {
      if (newQty <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index]['qty'] = newQty;
      }
    });
  }

  void _removeItem(int index) {
    setState(() => _cart.removeAt(index));
  }

  void _clearCart() {
    setState(() => _cart.clear());
  }

  int get _totalCartCount {
    int count = 0;
    for (var item in _cart) {
      count += (item['qty'] as int);
    }
    return count;
  }
  @override
  Widget build(BuildContext context) {
    final deliveryBadge = _settings['delivery_badge_${widget.lang}'] ??
        _settings['delivery_badge_ar'] ??
        (widget.lang == 'ar' ? 'توصيل مجاني - الرباط' : 'Livraison Gratuite - Rabat');

    final List<Widget> pages = [
      StoreScreen(
        lang: widget.lang,
        products: _products,
        settings: _settings,
        isLoading: _isLoading,
        packsOnly: false,
        onRefresh: _fetchStoreData,
        onAddToCart: _addToCart,
      ),
      StoreScreen(
        lang: widget.lang,
        products: _products,
        settings: _settings,
        isLoading: _isLoading,
        packsOnly: true,
        onRefresh: _fetchStoreData,
        onAddToCart: _addToCart,
      ),
      CartScreen(
        lang: widget.lang,
        cartItems: _cart,
        onRemoveItem: _removeItem,
        onUpdateQty: _updateQty,
        onClearCart: _clearCart,
      ),
      TrackOrdersScreen(lang: widget.lang),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.spa_outlined, color: Color(0xFFFDE68A), size: 22),
            const SizedBox(width: 6),
            Text(
              tr(widget.lang, 'store_name'),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: kGoldAccent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '🚚 $deliveryBadge',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 40),
              onSelected: widget.onLangChanged,
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'ar', child: Text('🇲🇦 العربية')),
                PopupMenuItem(value: 'fr', child: Text('🇫🇷 Français')),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white54),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.lang.toUpperCase(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) => setState(() => _selectedIndex = i),
        selectedItemColor: kTealPrimary,
        unselectedItemColor: kTextMuted,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11.5,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.storefront_outlined),
            activeIcon: const Icon(Icons.storefront),
            label: tr(widget.lang, 'tab_store'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.card_giftcard_outlined),
            activeIcon: const Icon(Icons.card_giftcard),
            label: tr(widget.lang, 'tab_packs'),
          ),
          BottomNavigationBarItem(
            icon: Badge(
              isLabelVisible: _totalCartCount > 0,
              label: Text('$_totalCartCount'),
              backgroundColor: kGoldAccent,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            activeIcon: const Icon(Icons.shopping_cart),
            label: tr(widget.lang, 'tab_cart'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.local_shipping_outlined),
            activeIcon: const Icon(Icons.local_shipping),
            label: tr(widget.lang, 'tab_orders'),
          ),
        ],
      ),
    );
  }
}
