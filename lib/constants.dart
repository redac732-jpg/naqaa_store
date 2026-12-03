import 'package:flutter/material.dart';

// 🎨 لوحة الألوان المعتمدة (الفيروزي المنعش + الذهبي الدافئ)
const Color kTealPrimary = Color(0xFF0D9488);
const Color kTealDark = Color(0xFF0F766E);
const Color kGoldAccent = Color(0xFFD97706);
const Color kBgLight = Color(0xFFF8FAFC);
const Color kBorderColor = Color(0xFFE2E8F0);
const Color kTextDark = Color(0xFF0F172A);
const Color kTextMuted = Color(0xFF64748B);

// 🌐 رابط السيرفر المحلي (XAMPP)
const String kBaseUrl = 'http://naqaa.atwebpages.com/clean';


// 📍 أحياء مدينة الرباط للتوصيل المجاني
const List<String> kRabatNeighborhoods = [
  'أكدال (Agdal)',
  'حسان (Hassan)',
  'حي الرياض (Hay Riad)',
  'المدينة القديمة (Médina)',
  'يعقوب المنصور (Yacoub El Mansour)',
  'التقدم (Takaddoum)',
  'حي النهضة (Hay Nahda)',
  'السويسي (Souissi)',
  'ديور الجامع (Diour Jamaa)',
  'العكاري (Akkari)',
  'المحيط (Océan)',
  'الليمون (Les Orangers)',
  'اليوسفية (Youssoufia)',
  'حي الفتح (Hay El Fath)',
  'حي آخر بالرباط',
];

// 🗂️ الأقسام الستة للشاشة الرئيسية (شبكة 3×2)
const List<Map<String, dynamic>> kMainCategories = [
  {'key': 'bulk', 'ar': 'مواد العبار', 'fr': 'Vrac', 'icon': Icons.inventory_2_outlined},
  {'key': 'cleaning', 'ar': 'تنظيف المنزل', 'fr': 'Nettoyage', 'icon': Icons.cleaning_services_outlined},
  {'key': 'packs', 'ar': 'باكات اقتصادية', 'fr': 'Packs Éco', 'icon': Icons.card_giftcard_outlined},
  {'key': 'fresheners', 'ar': 'معطرات الجو', 'fr': 'Désodorisants', 'icon': Icons.air_outlined},
  {'key': 'care', 'ar': 'العناية بالشعر والجسم', 'fr': 'Soins Corps & Cheveux', 'icon': Icons.spa_outlined},
  {'key': 'laundry', 'ar': 'غسيل الملابس', 'fr': 'Lessive', 'icon': Icons.local_laundry_service_outlined},
];

// 🏷️ التصنيفات الفرعية داخل كل قسم
const Map<String, List<Map<String, String>>> kSubCategories = {
  'laundry': [
    {'key': 'all', 'ar': 'الكل', 'fr': 'Tout'},
    {'key': 'powder', 'ar': 'مسحوق الغسيل', 'fr': 'Poudre'},
    {'key': 'liquid', 'ar': 'سائل الغسيل', 'fr': 'Liquide'},
    {'key': 'softener', 'ar': 'منعم الملابس', 'fr': 'Adoucissant'},
  ],
  'cleaning': [
    {'key': 'all', 'ar': 'الكل', 'fr': 'Tout'},
    {'key': 'floor', 'ar': 'منظف الأرضيات', 'fr': 'Sol'},
    {'key': 'dishes', 'ar': 'سائل الأواني', 'fr': 'Vaisselle'},
    {'key': 'bleach', 'ar': 'ماء جافيل', 'fr': 'Javel'},
  ],
  'care': [
    {'key': 'all', 'ar': 'الكل', 'fr': 'Tout'},
    {'key': 'shampoo', 'ar': 'الشامبو', 'fr': 'Shampoing'},
    {'key': 'body', 'ar': 'العناية بالجسم', 'fr': 'Corps'},
    {'key': 'oils', 'ar': 'زيوت وسيروم', 'fr': 'Huiles'},
  ],
};

// 🏭 الماركات للفلترة السريعة
const List<String> kBrandsList = ['Tide', 'OMO', 'Ariel', 'Lenor', 'Skip', 'Mio', 'Ace'];

String tr(String lang, String key) {
  const dict = {
    'ar': {
      'store_name': 'نقاء ستور',
      'sections': 'الأقسام',
      'brands': 'الماركات',
      'offers': 'العروض',
      'tab_home': 'الرئيسية',
      'tab_offers': 'العروض',
      'tab_cart': 'السلة',
      'tab_orders': 'طلباتي',
      'tab_contact': 'تواصل معنا',
      'banner_tag': 'توصيل - بالرباط',
      'banner_title': 'توصيل مجاني\nباكات اقتصادية\nبأثمنة الجملة',
      'unit_price': 'ثمن الوحدة / الكيلو',
      'no_products': 'لا توجد منتجات متاحة حالياً',
      'added_msg': 'تمت الإضافة إلى السلة',
      'empty_cart': 'سلتك فارغة حالياً',
      'total': 'المجموع الكلي',
      'free_delivery_note': '🚚 التوصيل مجاني 100% داخل الرباط • الدفع عند الاستلام',
      'checkout_title': 'معلومات التوصيل (الرباط)',
      'full_name': 'الاسم الكامل',
      'phone': 'رقم الهاتف',
      'neighborhood': 'الحي في الرباط',
      'address': 'العنوان الدقيق',
      'confirm_order': 'تأكيد الطلبية (الدفع عند الاستلام)',
      'fill_err': 'يرجى ملء جميع الخانات',
      'order_success': 'تم تسجيل طلبيتك بنجاح! رقم الطلب:',
      'orders_title': 'تتبع طلبياتي',
      'enter_phone': 'أدخل رقم هاتفك لعرض حالة طلبياتك',
      'search_btn': 'بحث',
      'no_orders': 'لا توجد طلبيات مسجلة بهذا الرقم',
      'st_new': '🟡 قيد التحضير',
      'st_delivering': '🚚 خرجت للتوصيل',
      'st_delivered': '🟢 تم التسليم',
      'st_cancelled': '🔴 ملغاة',
    },
    'fr': {
      'store_name': 'NAQAA STORE',
      'sections': 'Rayons',
      'brands': 'Marques',
      'offers': 'Promos',
      'tab_home': 'Accueil',
      'tab_offers': 'Promos',
      'tab_cart': 'Panier',
      'tab_orders': 'Commandes',
      'tab_contact': 'Contact',
      'banner_tag': 'Livraison - Rabat',
      'banner_title': 'Livraison Gratuite\nPacks Économiques\nPrix de Gros',
      'unit_price': 'Prix unitaire / Kg',
      'no_products': 'Aucun produit disponible',
      'added_msg': 'Ajouté au panier',
      'empty_cart': 'Votre panier est vide',
      'total': 'Total à payer',
      'free_delivery_note': '🚚 Livraison 100% Gratuite à Rabat • Paiement à la livraison',
      'checkout_title': 'Informations de livraison (Rabat)',
      'full_name': 'Nom complet',
      'phone': 'Numéro de téléphone',
      'neighborhood': 'Quartier à Rabat',
      'address': 'Adresse exacte',
      'confirm_order': 'Confirmer la commande',
      'fill_err': 'Veuillez remplir tous les champs',
      'order_success': 'Commande confirmée ! N° :',
      'orders_title': 'Suivre mes commandes',
      'enter_phone': 'Entrez votre téléphone pour suivre vos commandes',
      'search_btn': 'Rechercher',
      'no_orders': 'Aucune commande trouvée',
      'st_new': '🟡 En préparation',
      'st_delivering': '🚚 En cours',
      'st_delivered': '🟢 Livrée',
      'st_cancelled': '🔴 Annulée',
    }
  };
  return dict[lang]?[key] ?? dict['ar']![key]!;
}
// 🔗 دالة إضافة متغير للرابط لتجاوز حماية الاستضافة وإظهار الصور فوراً
String resolveImageUrl(String rawPath) {
  final clean = rawPath.trim();
  if (clean.isEmpty) return '';
  final base = (clean.startsWith('http://') || clean.startsWith('https://'))
      ? clean
      : '$kBaseUrl/$clean';
  return '$base?v=${DateTime.now().millisecondsSinceEpoch}';
}
