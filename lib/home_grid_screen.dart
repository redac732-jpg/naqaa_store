import 'dart:async';
import 'package:flutter/material.dart';
import 'constants.dart';

class HomeGridScreen extends StatefulWidget {
  final String lang;
  final Map<String, dynamic> settings;
  final Function(String catKey, String catTitle) onSelectCategory;

  const HomeGridScreen({
    super.key,
    required this.lang,
    required this.settings,
    required this.onSelectCategory,
  });

  @override
  State<HomeGridScreen> createState() => _HomeGridScreenState();
}

class _HomeGridScreenState extends State<HomeGridScreen> {
  final PageController _pageController = PageController();
  int _currentBanner = 0;
  Timer? _timer;

  static const Map<String, String> _imgHeaders = {
    'User-Agent': 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Referer': '$kBaseUrl/',
  };

  List<String> get _bannerImages {
    final imgs = <String>[];
    for (final key in ['banner_img_1', 'banner_img_2', 'banner_img_3', 'banner_img']) {
      final val = (widget.settings[key] ?? '').toString().trim();
      if (val.isNotEmpty) imgs.add(val);
    }
    return imgs;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final count = _bannerImages.length;
      if (count > 1 && _pageController.hasClients) {
        final next = (_currentBanner + 1) % count;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _bannerImages;
    final bannerTitle = (widget.settings['banner_title_${widget.lang}'] ?? '').toString().trim().isNotEmpty
        ? widget.settings['banner_title_${widget.lang}']
        : tr(widget.lang, 'banner_title');
    final bannerTag = (widget.settings['delivery_badge_${widget.lang}'] ?? '').toString().trim().isNotEmpty
        ? widget.settings['delivery_badge_${widget.lang}']
        : tr(widget.lang, 'banner_tag');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 🎁 البانر المتحرك (3 صور بمقاس البانر كامل)
          SizedBox(
            height: 170,
            child: images.isEmpty
                ? _buildFallbackBanner(bannerTag, bannerTitle)
                : Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: images.length,
                          onPageChanged: (i) => setState(() => _currentBanner = i),
                          itemBuilder: (context, index) {
                            return Image.network(
                              '$kBaseUrl/${images[index]}',
                              headers: _imgHeaders,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _buildFallbackBanner(bannerTag, bannerTitle),
                            );
                          },
                        ),
                      ),
                      if (images.length > 1)
                        Positioned(
                          bottom: 10,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(images.length, (i) {
                              final active = _currentBanner == i;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: active ? 18 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: active ? kGoldAccent : Colors.white.withOpacity(0.75),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
          ),

          const SizedBox(height: 18),
          Text(
            tr(widget.lang, 'sections'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: kTextDark),
          ),
          const SizedBox(height: 12),

          // 🗂️ شبكة الأقسام التسعة (3×3)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.78,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
            ),
            itemCount: kMainCategories.length,
            itemBuilder: (context, index) {
              final cat = kMainCategories[index];
              final key = cat['key'] as String;
              final customTitle = (widget.settings['cat_${key}_${widget.lang}'] ?? '').toString().trim();
              final title = customTitle.isNotEmpty ? customTitle : (cat[widget.lang] ?? cat['ar']);
              final customImg = (widget.settings['cat_${key}_img'] ?? '').toString().trim();

              return InkWell(
                onTap: () => widget.onSelectCategory(key, title),
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: kBorderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: customImg.isNotEmpty
                              ? Image.network(
                                  '$kBaseUrl/$customImg',
                                  headers: _imgHeaders,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => _defaultIcon(cat['icon'] as IconData),
                                )
                              : _defaultIcon(cat['icon'] as IconData),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: kTextDark),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackBanner(String tag, String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kTealDark, kTealPrimary, Color(0xFF2DD4BF)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), borderRadius: BorderRadius.circular(20)),
                  child: Text(tag, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900, height: 1.25)),
              ],
            ),
          ),
          const Expanded(
            flex: 2,
            child: Center(child: Icon(Icons.cleaning_services_rounded, size: 86, color: Color(0xFFFDE68A))),
          ),
        ],
      ),
    );
  }

  Widget _defaultIcon(IconData icon) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: kTealPrimary.withOpacity(0.08), shape: BoxShape.circle),
        child: Icon(icon, size: 32, color: kTealPrimary),
      ),
    );
  }
}
