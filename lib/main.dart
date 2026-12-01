import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'home_grid_screen.dart';
import 'category_products_screen.dart';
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
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kBorderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: kTealPrimary, width: 1.5),
          ),
        ),
      ),
      home: Directionality(
        textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: MainNavigationShell(lang: _lang, onLangChanged: _changeLang),
      ),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final String lang;
  final Function(String) onLangChanged;
  const MainNavigationShell({super.key, required this.lang, required this.onLangChanged});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _navIndex = 0;
  String? _activeCatKey;
  String _activeCatTitle = '';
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
        duration: const Duration(milliseconds: 900),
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

  void _removeItem(int index) => setState(() => _cart.removeAt(index));
  void _clearCart() => setState(() => _cart.clear());

  int get _cartCount {
    int c = 0;
    for (var item in _cart) {
      c += (item['qty'] as int);
    }
    return c;
  }

  double get _cartTotal {
    double sum = 0;
    for (var item in _cart) {
      sum += (double.tryParse(item['price'].toString()) ?? 0) * (item['qty'] as int);
    }
    return sum;
  }
  Widget _buildContactTab() {
    final contactText = (_settings['contact_${widget.lang}'] ?? '').toString().trim().isNotEmpty
        ? _settings['contact_${widget.lang}']
        : 'الرباط - التوصيل المجاني لجميع الأحياء\nالهاتف / واتساب: 06.00.00.00.00';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBorderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.support_agent_rounded, size: 52, color: kTealPrimary),
              const SizedBox(height: 12),
              Text(
                tr(widget.lang, 'tab_contact'),
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: kTextDark),
              ),
              const SizedBox(height: 8),
              Text(
                contactText,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: kTextMuted, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSel = _navIndex == index && _activeCatKey == null;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() {
          _navIndex = index;
          _activeCatKey = null;
        }),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: isSel ? kTealPrimary : kTextMuted),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                color: isSel ? kTealPrimary : kTextMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeName = (_settings['store_name_${widget.lang}'] ?? '').toString().trim().isNotEmpty
        ? _settings['store_name_${widget.lang}']
        : tr(widget.lang, 'store_name');

    Widget bodyContent;
    if (_activeCatKey != null) {
      bodyContent = CategoryProductsScreen(
        lang: widget.lang,
        categoryKey: _activeCatKey!,
        categoryTitle: _activeCatTitle,
        allProducts: _products,
        cartTotal: _cartTotal,
        cartCount: _cartCount,
        onBack: () => setState(() => _activeCatKey = null),
        onOpenCart: () => setState(() {
          _activeCatKey = null;
          _navIndex = 2;
        }),
        onAddToCart: _addToCart,
      );
    } else if (_navIndex == 0) {
      bodyContent = _isLoading
          ? const Center(child: CircularProgressIndicator(color: kTealPrimary))
          : HomeGridScreen(
              lang: widget.lang,
              settings: _settings,
              onSelectCategory: (key, title) => setState(() {
                _activeCatKey = key;
                _activeCatTitle = title;
              }),
            );
    } else if (_navIndex == 1) {
      bodyContent = CategoryProductsScreen(
        lang: widget.lang,
        categoryKey: 'offers',
        categoryTitle: tr(widget.lang, 'offers'),
        allProducts: _products,
        cartTotal: _cartTotal,
        cartCount: _cartCount,
        onBack: () => setState(() => _navIndex = 0),
        onOpenCart: () => setState(() => _navIndex = 2),
        onAddToCart: _addToCart,
      );
    } else if (_navIndex == 2) {
      bodyContent = CartScreen(
        lang: widget.lang,
        cartItems: _cart,
        onRemoveItem: _removeItem,
        onUpdateQty: _updateQty,
        onClearCart: _clearCart,
      );
    } else if (_navIndex == 3) {
      bodyContent = TrackOrdersScreen(lang: widget.lang);
    } else {
      bodyContent = _buildContactTab();
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.spa_outlined, color: Color(0xFFFDE68A), size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                storeName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
            onPressed: _fetchStoreData,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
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
      body: bodyContent,
      bottomNavigationBar: Container(
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: kBorderColor)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            _buildNavItem(0, Icons.home_rounded, tr(widget.lang, 'tab_home')),
            _buildNavItem(1, Icons.local_offer_outlined, tr(widget.lang, 'tab_offers')),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() {
                  _activeCatKey = null;
                  _navIndex = 2;
                }),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: kTealPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 22),
                        ),
                        if (_cartCount > 0)
                          Positioned(
                            top: -3,
                            right: -3,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$_cartCount',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            _buildNavItem(3, Icons.receipt_long_outlined, tr(widget.lang, 'tab_orders')),
            _buildNavItem(4, Icons.support_agent_outlined, tr(widget.lang, 'tab_contact')),
          ],
        ),
      ),
    );
  }
}
