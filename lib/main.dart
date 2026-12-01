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
  int _navIndex = 0; // 0: الرئيسية، 1: العروض، 2: السلة، 3: طلباتي، 4: تواصل معنا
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

      ),
    );
  }
}
