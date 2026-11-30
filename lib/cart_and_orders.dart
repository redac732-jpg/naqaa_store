import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';

// 🛒 شاشة السلة وتأكيد الطلبية (التوصيل المجاني بالرباط)
class CartScreen extends StatefulWidget {
  final String lang;
  final List<Map<String, dynamic>> cartItems;
  final Function(int) onRemoveItem;
  final Function(int, int) onUpdateQty;
  final VoidCallback onClearCart;

  const CartScreen({
    super.key,
    required this.lang,
    required this.cartItems,
    required this.onRemoveItem,
    required this.onUpdateQty,
    required this.onClearCart,
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedNeighborhood = kRabatNeighborhoods.first;
  bool _submitting = false;

  double get _totalAmount {
    double sum = 0;
    for (var item in widget.cartItems) {
      final price = double.tryParse(item['price'].toString()) ?? 0;
      final qty = item['qty'] as int;
      sum += price * qty;
    }
    return sum;
  }

  Future<void> _submitOrder() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _phoneCtrl.text.trim().isEmpty ||
        _addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(widget.lang, 'fill_err'))),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final itemsPayload = widget.cartItems
          .map((e) => {
                'id': e['id'],
                'name': e['name_ar'],
                'price': e['price'],
                'qty': e['qty'],
              })
          .toList();

      final response = await http.post(
        Uri.parse('$kBaseUrl/api.php?action=create_order'),
        body: {
          'customer_name': _nameCtrl.text.trim(),
          'customer_phone': _phoneCtrl.text.trim(),
          'city': 'الرباط',
          'neighborhood': _selectedNeighborhood,
          'address': _addressCtrl.text.trim(),
          'items_json': jsonEncode(itemsPayload),
          'total_amount': _totalAmount.toStringAsFixed(2),
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success' && mounted) {
          final orderCode = data['order_code'] ?? '';
          widget.onClearCart();
          _nameCtrl.clear();
          _phoneCtrl.clear();
          _addressCtrl.clear();
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              title: const Icon(Icons.check_circle, color: kTealPrimary, size: 48),
              content: Text(
                '${tr(widget.lang, 'order_success')}\n$orderCode',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              actions: [
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: kTealPrimary, foregroundColor: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('OK'),
                  ),
                ),
              ],
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
  @override
  Widget build(BuildContext context) {
    if (widget.cartItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 54, color: kTextMuted),
            const SizedBox(height: 12),
            Text(tr(widget.lang, 'empty_cart'),
                style: const TextStyle(fontSize: 15, color: kTextMuted, fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...List.generate(widget.cartItems.length, (i) {
            final item = widget.cartItems[i];
            final name = item['name_${widget.lang}'] ?? item['name_ar'] ?? '';
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kBorderColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        Text('${item['price']} DH',
                            style: const TextStyle(color: kTealPrimary, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 20, color: kTextMuted),
                        onPressed: () => widget.onUpdateQty(i, (item['qty'] as int) - 1),
                      ),
                      Text('${item['qty']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 20, color: kTealPrimary),
                        onPressed: () => widget.onUpdateQty(i, (item['qty'] as int) + 1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                        onPressed: () => widget.onRemoveItem(i),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF99F6E4)),
            ),
            child: Column(
              children: [
                Text(tr(widget.lang, 'free_delivery_note'),
                    style: const TextStyle(color: kTealPrimary, fontWeight: FontWeight.bold, fontSize: 12.5)),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(tr(widget.lang, 'total'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('${_totalAmount.toStringAsFixed(2)} DH',
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: kGoldAccent)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr(widget.lang, 'checkout_title'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kTealPrimary)),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: tr(widget.lang, 'full_name'), isDense: true),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: tr(widget.lang, 'phone'), isDense: true),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedNeighborhood,
                  isDense: true,
                  decoration: InputDecoration(labelText: tr(widget.lang, 'neighborhood'), isDense: true),
                  items: kRabatNeighborhoods
                      .map((n) => DropdownMenuItem(value: n, child: Text(n, style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedNeighborhood = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _addressCtrl,
                  decoration: InputDecoration(labelText: tr(widget.lang, 'address'), isDense: true),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTealPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _submitting ? null : _submitOrder,
                  child: _submitting
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text(tr(widget.lang, 'confirm_order'),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
// 📦 شاشة تتبع طلبيات الزبون برقم الهاتف
class TrackOrdersScreen extends StatefulWidget {
  final String lang;
  const TrackOrdersScreen({super.key, required this.lang});

  @override
  State<TrackOrdersScreen> createState() => _TrackOrdersScreenState();
}

class _TrackOrdersScreenState extends State<TrackOrdersScreen> {
  final _phoneCtrl = TextEditingController();
  List<dynamic> _orders = [];
  bool _loading = false;
  bool _searched = false;

  Future<void> _searchOrders() async {
    if (_phoneCtrl.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
    });
    try {
      final res = await http.get(
        Uri.parse('$kBaseUrl/api.php?action=track_orders&phone=${_phoneCtrl.text.trim()}'),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (mounted) setState(() => _orders = data['orders'] ?? []);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _statusLabel(String st) {
    return tr(widget.lang, 'st_$st');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kBorderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tr(widget.lang, 'orders_title'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kTealPrimary)),
                const SizedBox(height: 4),
                Text(tr(widget.lang, 'enter_phone'), style: const TextStyle(fontSize: 12, color: kTextMuted)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: tr(widget.lang, 'phone'), isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kTealPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      onPressed: _searchOrders,
                      child: Text(tr(widget.lang, 'search_btn')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: kTealPrimary))
                : (_searched && _orders.isEmpty)
                    ? Center(child: Text(tr(widget.lang, 'no_orders'), style: const TextStyle(color: kTextMuted)))
                    : ListView.builder(
                        itemCount: _orders.length,
                        itemBuilder: (ctx, i) {
                          final o = _orders[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: kBorderColor),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(o['order_code'] ?? '',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: kTealPrimary)),
                                    Text('${o['neighborhood']} • ${o['total_amount']} DH',
                                        style: const TextStyle(fontSize: 12.5, color: kTextMuted)),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: kBgLight,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: kBorderColor),
                                  ),
                                  child: Text(_statusLabel(o['status'] ?? 'new'),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
