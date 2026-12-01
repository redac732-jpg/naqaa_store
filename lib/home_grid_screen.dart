import 'package:flutter/material.dart';
import 'constants.dart';

class HomeGridScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final bannerTitle = (settings['banner_title_$lang'] ?? '').toString().trim().isNotEmpty
        ? settings['banner_title_$lang']
        : tr(lang, 'banner_title');
    final bannerTag = (settings['delivery_badge_$lang'] ?? '').toString().trim().isNotEmpty
        ? settings['delivery_badge_$lang']
        : tr(lang, 'banner_tag');
    final bannerImg = (settings['banner_img'] ?? '').toString().trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 🎁 البانر الرئيسي (يقرا الصورة والكتابة من لوحة التحكم)
          Container(
            height: 165,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kTealDark, kTealPrimary, Color(0xFF2DD4BF)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: kTealPrimary.withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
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
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          bannerTag,
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bannerTitle,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: bannerImg.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              '$kBaseUrl/$bannerImg',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.cleaning_services_rounded,
                                size: 86,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.cleaning_services_rounded,
                            size: 86,
                            color: Color(0xFFFDE68A),
                          ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text(
            tr(lang, 'sections'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: kTextDark),
          ),
          const SizedBox(height: 12),

          // 🗂️ شبكة الأقسام الستة (تقرا الأسماء والصور من لوحة التحكم)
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
              final customTitle = (settings['cat_${key}_$lang'] ?? '').toString().trim();
              final title = customTitle.isNotEmpty ? customTitle : (cat[lang] ?? cat['ar']);
              final customImg = (settings['cat_${key}_img'] ?? '').toString().trim();

              return InkWell(
                onTap: () => onSelectCategory(key, title),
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

  Widget _defaultIcon(IconData icon) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kTealPrimary.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 32, color: kTealPrimary),
      ),
    );
  }
}
