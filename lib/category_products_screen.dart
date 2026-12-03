import 'package:flutter/material.dart';
import 'constants.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String lang;
  final String categoryKey;
  final String categoryTitle;
  final List<dynamic> allProducts;
  final double cartTotal;
  final int cartCount;
  final VoidCallback onBack;
  final VoidCallback onOpenCart;
  final Function(Map<String, dynamic>) onAddToCart;

  const CategoryProductsScreen({
    super.key,
    required this.lang,
    required this.categoryKey,
    required this.categoryTitle,
    required this.allProducts,
    required this.cartTotal,
    required this.cartCount,
    required this.onBack,
    required this.onOpenCart,
    required this.onAddToCart,
  });

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String _selectedSubCat = 'all';
  String _selectedBrand = '';

  static const Map<String, String> _imgHeaders = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Referer': '$kBaseUrl/',
  };

  List<dynamic> get _filteredProducts {
    return widget.allProducts.where((p) {
      final cat = (p['category'] ?? '').toString();
      final nameAr = (p['name_ar'] ?? '').toString().toLowerCase();
      final nameFr = (p['name_fr'] ?? '').toString().toLowerCase();
      final descAr = (p['desc_ar'] ?? '').toString().toLowerCase();
      final descFr = (p['desc_fr'] ?? '').toString().toLowerCase();
      final badge = (p['badge_text'] ?? '').toString().trim();
      final oldPrice = double.tryParse((p['old_price'] ?? '0').toString()) ?? 0;

      if (widget.categoryKey == 'offers') {
        if (oldPrice <= 0 && badge.isEmpty && cat != 'packs') return false;
      } else {
        if (cat != widget.categoryKey) return false;
      }

      if (_selectedBrand.isNotEmpty) {
        final b = _selectedBrand.toLowerCase();
        if (!nameAr.contains(b) && !nameFr.contains(b) && !descAr.contains(b) && !descFr.contains(b)) {
          return false;
        }
      }

      if (_selectedSubCat != 'all') {
        final combined = '$nameAr $nameFr $descAr $descFr';
        if (_selectedSubCat == 'powder' && !combined.contains('مسحوق') && !combined.contains('poudre')) return false;
        if (_selectedSubCat == 'liquid' && !combined.contains('سائل') && !combined.contains('liquide')) return false;
        if (_selectedSubCat == 'softener' && !combined.contains('منعم') && !combined.contains('adoucissant')) return false;
        if (_selectedSubCat == 'floor' && !combined.contains('أرض') && !combined.contains('sol')) return false;
        if (_selectedSubCat == 'dishes' && !combined.contains('أواني') && !combined.contains('vaisselle')) return false;
        if (_selectedSubCat == 'bleach' && !combined.contains('جافيل') && !combined.contains('javel')) return false;
        if (_selectedSubCat == 'shower' && !combined.contains('دوش') && !combined.contains('صابون') && !combined.contains('douche')) return false;
        if (_selectedSubCat == 'scrub' && !combined.contains('مقشر') && !combined.contains('كريم') && !combined.contains('gommage')) return false;
        if (_selectedSubCat == 'deo' && !combined.contains('مزيل') && !combined.contains('déodorant')) return false;
        if (_selectedSubCat == 'shampoo' && !combined.contains('شامبو') && !combined.contains('shampoing')) return false;
        if (_selectedSubCat == 'mask' && !combined.contains('ماسك') && !combined.contains('بلسم') && !combined.contains('masque')) return false;
        if (_selectedSubCat == 'oils' && !combined.contains('زيت') && !combined.contains('سيروم') && !combined.contains('huile')) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final subCats = kSubCategories[widget.categoryKey] ?? [];
    final items = _filteredProducts;

    return Column(
      children: [
        // 🔙 شريط عنوان القسم والعودة
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: kBorderColor)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: widget.onBack,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: kBgLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kBorderColor),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: kTextDark),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.categoryTitle,
                  style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: kTextDark),
                ),
              ),
              if (widget.cartCount > 0)
                InkWell(
                  onTap: widget.onOpenCart,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: kTealPrimary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${widget.cartTotal.toStringAsFixed(0)} DH (${widget.cartCount})',
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // 🏷️ أزرار التصنيفات الفرعية (إن وجدت)
        if (subCats.isNotEmpty)
          Container(
            height: 46,
            color: Colors.white,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              itemCount: subCats.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final sc = subCats[index];
                final isSelected = _selectedSubCat == sc['key'];
                return ChoiceChip(
                  label: Text(sc[widget.lang] ?? sc['ar']!),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedSubCat = sc['key']!),
                  selectedColor: kTealPrimary,
                  backgroundColor: kBgLight,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : kTextDark,
                  ),
                );
              },
            ),
          ),

        // 🏭 شريط الفلترة السريعة بالماركات
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: kBrandsList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final brand = kBrandsList[index];
              final active = _selectedBrand == brand;
              return FilterChip(
                label: Text(brand),
                selected: active,
                onSelected: (val) => setState(() => _selectedBrand = val ? brand : ''),
                selectedColor: kGoldAccent,
                backgroundColor: Colors.white,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: active ? Colors.white : kTextMuted,
                ),
              );
            },
          ),
        ),

        // 📦 شبكة المنتجات
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    tr(widget.lang, 'no_products'),
                    style: const TextStyle(color: kTextMuted, fontSize: 14),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.70,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final p = Map<String, dynamic>.from(items[index]);
                    final name = widget.lang == 'fr' && (p['name_fr'] ?? '').toString().isNotEmpty
                        ? p['name_fr']
                        : p['name_ar'];
                    final imgUrl = (p['image_url'] ?? '').toString().trim();
                    final price = double.tryParse(p['price'].toString()) ?? 0;
                    final oldPrice = double.tryParse((p['old_price'] ?? '0').toString()) ?? 0;
                    final badge = (p['badge_text'] ?? '').toString().trim();

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Center(
                                    child: imgUrl.isNotEmpty
                                        ? Image.network(
                                            '$kBaseUrl/$imgUrl',
                                            headers: _imgHeaders,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, __, ___) => const Icon(
                                              Icons.cleaning_services_outlined,
                                              size: 46,
                                              color: kTextMuted,
                                            ),
                                          )
                                        : const Icon(Icons.cleaning_services_outlined, size: 46, color: kTextMuted),
                                  ),
                                ),
                                if (badge.isNotEmpty)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: kGoldAccent,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        badge,
                                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: kTextDark, height: 1.2),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      '${price.toStringAsFixed(0)} DH',
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: kTealPrimary),
                                    ),
                                    if (oldPrice > price) ...[
                                      const SizedBox(width: 6),
                                      Text(
                                        '${oldPrice.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: kTextMuted,
                                          decoration: TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                    const Spacer(),
                                    InkWell(
                                      onTap: () => widget.onAddToCart(p),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: kTealPrimary,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.add_shopping_cart_rounded, color: Colors.white, size: 18),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
