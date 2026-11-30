
import 'package:flutter/material.dart';
import 'constants.dart';

class StoreScreen extends StatefulWidget {
  final String lang;
  final List<dynamic> products;
  final Map<String, dynamic> settings;
  final bool isLoading;
  final bool packsOnly;
  final VoidCallback onRefresh;
  final Function(Map<String, dynamic>) onAddToCart;

  const StoreScreen({
    super.key,
    required this.lang,
    required this.products,
    required this.settings,
    required this.isLoading,
    this.packsOnly = false,
    required this.onRefresh,
    required this.onAddToCart,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  String _searchQuery = '';
  String _selectedCat = 'all';

  List<dynamic> get _filteredProducts {
    return widget.products.where((p) {
      if (widget.packsOnly && p['category'] != 'packs') return false;
      if (!widget.packsOnly && _selectedCat != 'all' && p['category'] != _selectedCat) {
        return false;
      }
      final name = (p['name_${widget.lang}'] ?? p['name_ar'] ?? '').toString().toLowerCase();
      final desc = (p['desc_${widget.lang}'] ?? p['desc_ar'] ?? '').toString().toLowerCase();
      final q = _searchQuery.toLowerCase().trim();
      return q.isEmpty || name.contains(q) || desc.contains(q);
    }).toList();
  }

  Widget _buildCatChip(String catKey, String label) {
    final isSelected = _selectedCat == catKey;
    return Padding(
      padding: const EdgeInsets.only(left: 6, right: 2),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : kTextDark,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
        ),
        selected: isSelected,
        selectedColor: kTealPrimary,
        backgroundColor: Colors.white,
        side: BorderSide(color: isSelected ? kTealPrimary : kBorderColor),
        onSelected: (_) => setState(() => _selectedCat = catKey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredProducts;
    final bannerTitle = widget.settings['banner_title_${widget.lang}'] ??
        widget.settings['banner_title_ar'] ??
        '';
    final bannerSub = widget.settings['banner_sub_${widget.lang}'] ??
        widget.settings['banner_sub_ar'] ??
        '';

    return Column(
      children: [
        // 🔍 شريط البحث
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: tr(widget.lang, 'search_hint'),
              hintStyle: const TextStyle(fontSize: 13, color: kTextMuted),
              prefixIcon: const Icon(Icons.search, size: 20, color: kTealPrimary),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
        ),

        // 🎁 لافتة العرض الرئيسي (تظهر في شاشة المتجر الرئيسية)
        if (!widget.packsOnly && bannerTitle.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kTealPrimary, Color(0xFF0F766E)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bannerTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        bannerSub,
                        style: const TextStyle(
                          color: Color(0xFFCCFBF1),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.local_shipping_outlined, color: Color(0xFFFDE68A), size: 34),
              ],
            ),
          ),

        // 🏷️ أزرار التصنيفات الخمسة (الكل، الباكات، التنظيف، الشعر، الجسم)
        if (!widget.packsOnly)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildCatChip('all', tr(widget.lang, 'cat_all')),
                _buildCatChip('packs', tr(widget.lang, 'cat_packs')),
                _buildCatChip('cleaning', tr(widget.lang, 'cat_cleaning')),
                _buildCatChip('hair', tr(widget.lang, 'cat_hair')),
                _buildCatChip('body', tr(widget.lang, 'cat_body')),
              ],
            ),
          ),
        // 🛍️ شبكة عرض المنتجات والباكات
        Expanded(
          child: widget.isLoading
              ? const Center(child: CircularProgressIndicator(color: kTealPrimary))
              : items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.storefront_outlined, size: 46, color: kTextMuted),
                          const SizedBox(height: 10),
                          Text(tr(widget.lang, 'no_products'),
                              style: const TextStyle(color: kTextMuted, fontSize: 14)),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: kTealPrimary,
                      onRefresh: () async => widget.onRefresh(),
                      child: GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.68,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final p = items[index];
                          final name = p['name_${widget.lang}'] ?? p['name_ar'] ?? '';
                          final desc = p['desc_${widget.lang}'] ?? p['desc_ar'] ?? '';
                          final badge = (p['badge_text'] ?? '').toString().trim();
                          final oldPrice = p['old_price'];
                          final imgUrl = '$kBaseUrl/${p['image_url']}';

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: kBorderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // صورة المنتج + الشارة
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(11)),
                                        child: Image.network(
                                          imgUrl,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Container(
                                            color: kBgLight,
                                            child: const Center(
                                              child: Icon(Icons.image_not_supported_outlined, color: kTextMuted),
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (badge.isNotEmpty)
                                        Positioned(
                                          top: 6,
                                          right: 6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: kGoldAccent,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              badge,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                // تفاصيل المنتج والسعر
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.5,
                                          color: kTextDark,
                                        ),
                                      ),
                                      if (desc.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          desc,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: kTextMuted),
                                        ),
                                      ],
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            '${p['price']} DH',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 14,
                                              color: kTealPrimary,
                                            ),
                                          ),
                                          if (oldPrice != null && oldPrice.toString().isNotEmpty) ...[
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                '$oldPrice DH',
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: kTextMuted,
                                                  decoration: TextDecoration.lineThrough,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 32,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: kTealPrimary,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(7),
                                            ),
                                          ),
                                          onPressed: () => widget.onAddToCart(p),
                                          child: Text(
                                            tr(widget.lang, 'add_to_cart'),
                                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                          ),
                                        ),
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
        ),
      ],
    );
  }
}
