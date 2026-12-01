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

  List<dynamic> get _filteredItems {
    return widget.allProducts.where((p) {
      if (widget.categoryKey != 'offers' && p['category'] != widget.categoryKey) {
        return false;
      }
      if (widget.categoryKey == 'offers') {
        final oldP = p['old_price'];
        if (oldP == null || oldP.toString().isEmpty) return false;
      }
      if (_selectedBrand.isNotEmpty) {
        final name = (p['name_ar'] ?? '').toString().toLowerCase();
        final nameFr = (p['name_fr'] ?? '').toString().toLowerCase();
        if (!name.contains(_selectedBrand.toLowerCase()) &&
            !nameFr.contains(_selectedBrand.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final subCats = kSubCategories[widget.categoryKey] ??
        [
          {'key': 'all', 'ar': 'الكل', 'fr': 'Tout'},
        ];

    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 🔙 شريط عنوان القسم وزر الرجوع
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: kTextDark),
                    onPressed: widget.onBack,
                  ),
                  Text(
                    widget.categoryTitle,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: kTextDark),
                  ),
                ],
              ),
            ),

            // 🏷️ شريط التصنيفات الفرعية (Tabs / Pills)
            Container(
              color: Colors.white,
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subCats.length,
                itemBuilder: (ctx, i) {
                  final sc = subCats[i];
                  final isSel = _selectedSubCat == sc['key'];
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(
                        sc[widget.lang] ?? sc['ar']!,
                        style: TextStyle(
                          color: isSel ? Colors.white : kTextDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                      selected: isSel,
                      selectedColor: kTealPrimary,
                      backgroundColor: kBgLight,
                      side: BorderSide(color: isSel ? kTealPrimary : kBorderColor),
                      onSelected: (_) => setState(() => _selectedSubCat = sc['key']!),
                    ),
                  );
                },
              ),
            ),

            // 🏭 قسم "الماركات" (Brands) بنفس الشكل المطلوب
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Text(
                tr(widget.lang, 'brands'),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: kTextDark),
              ),
            ),
            SizedBox(
              height: 46,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: kBrandsList.length,
                itemBuilder: (ctx, i) {
                  final brand = kBrandsList[i];
                  final isSel = _selectedBrand == brand;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedBrand = isSel ? '' : brand),
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSel ? kTealPrimary.withOpacity(0.12) : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSel ? kTealPrimary : kBorderColor,
                          width: isSel ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        brand,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: isSel ? kTealPrimary : kTextDark,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            // 🛍️ شبكة بطاقات المنتجات (بنفس الشكل: شارة تخفيض الفوق + سعرين + زر + دائري)
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        tr(widget.lang, 'no_products'),
                        style: const TextStyle(color: kTextMuted, fontSize: 14),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 85),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.66,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final p = items[index];
                        final name = p['name_${widget.lang}'] ?? p['name_ar'] ?? '';
                        final badge = (p['badge_text'] ?? '').toString().trim();
                        final oldPrice = p['old_price'];
                        final imgUrl = '$kBaseUrl/${p['image_url']}';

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
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                                      child: Image.network(
                                        imgUrl,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          color: kBgLight,
                                          child: const Center(
                                            child: Icon(Icons.inventory_2_outlined, size: 36, color: kTextMuted),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (badge.isNotEmpty)
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: kTealPrimary,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            badge,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: kTextDark,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      tr(widget.lang, 'unit_price'),
                                      style: const TextStyle(fontSize: 10.5, color: kTextMuted),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${p['price']} د.م',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14.5,
                                                color: kTealPrimary,
                                              ),
                                            ),
                                            if (oldPrice != null && oldPrice.toString().isNotEmpty)
                                              Text(
                                                '$oldPrice د.م',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: kTextMuted,
                                                  decoration: TextDecoration.lineThrough,
                                                ),
                                              ),
                                          ],
                                        ),
                                        InkWell(
                                          onTap: () => widget.onAddToCart(p),
                                          borderRadius: BorderRadius.circular(20),
                                          child: Container(
                                            width: 34,
                                            height: 34,
                                            decoration: const BoxDecoration(
                                              color: kTealPrimary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.add, color: Colors.white, size: 20),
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
        ),
        // 🛒 شريط المجموع المباشر العائم في الأسفل (يظهر بمجرد إضافة منتج للسلة)
        if (widget.cartCount > 0)
          Positioned(
            bottom: 12,
            left: 14,
            right: 14,
            child: GestureDetector(
              onTap: widget.onOpenCart,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kTealPrimary, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: kTealPrimary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${widget.cartCount} ${tr(widget.lang, 'tab_cart')}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: kTextDark),
                        ),
                      ],
                    ),
                    Text(
                      '${widget.cartTotal.toStringAsFixed(2)} د.م',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: kTealPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
