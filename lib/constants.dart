import 'package:flutter/material.dart';

// 🎨 لوحة ألوان المتجر (الفيروزي المنعش + الذهبي الدافئ)
const Color kTealPrimary = Color(0xFF0D9488);
const Color kGoldAccent = Color(0xFFD97706);
const Color kBgLight = Color(0xFFF8FAFC);
const Color kBorderColor = Color(0xFFE2E8F0);
const Color kTextDark = Color(0xFF0F172A);
const Color kTextMuted = Color(0xFF64748B);

// 🌐 رابط السيرفر المحلي (XAMPP)
const String kBaseUrl = 'http://192.168.0';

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
  'أبي رقراق / اليوسفية (Youssoufia)',
  'حي الفتح (Hay El Fath)',
  'حي آخر بالرباط',
];

String tr(String lang, String key) {
  const dict = {
    'ar': {
      'store_name': 'نقاء ستور',
      'tab_store': 'المتجر',
      'tab_packs': 'الباكات',
      'tab_cart': 'السلة',
      'tab_orders': 'طلباتي',
      'search_hint': 'ابحث عن منتج، شامبو، أو باك...',
      'cat_all': 'الكل',
      'cat_packs': '🎁 الباكات',
      'cat_cleaning': '🧼 التنظيف',
      'cat_hair': '🧴 الشعر',
      'cat_body': '✨ الجسم',
      'add_to_cart': '+ أضف للسلة',
      'added_msg': 'تمت الإضافة إلى السلة',
      'instead_of': 'بدل',
      'no_products': 'لا توجد منتجات في هذا القسم حالياً',
      'cart_title': 'سلة المشتريات',
      'empty_cart': 'سلتك فارغة حالياً',
      'total': 'المجموع الكلي',
      'free_delivery_note': '🚚 التوصيل مجاني 100% داخل الرباط • الدفع عند الاستلام',
      'checkout_title': 'معلومات التوصيل (الرباط)',
      'full_name': 'الاسم الكامل',
      'phone': 'رقم الهاتف',
      'neighborhood': 'الحي في الرباط',
      'address': 'العنوان الدقيق (الشارع، رقم العمارة...)',
      'confirm_order': 'تأكيد الطلبية (الدفع عند الاستلام)',
      'fill_err': 'يرجى ملء الاسم، الهاتف، الحي، والعنوان',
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
      'tab_store': 'Boutique',
      'tab_packs': 'Packs',
      'tab_cart': 'Panier',
      'tab_orders': 'Commandes',
      'search_hint': 'Rechercher un produit ou pack...',
      'cat_all': 'Tout',
      'cat_packs': '🎁 Packs',
      'cat_cleaning': '🧼 Nettoyage',
      'cat_hair': '🧴 Cheveux',
      'cat_body': '✨ Corps',
      'add_to_cart': '+ Ajouter',
      'added_msg': 'Ajouté au panier',
      'instead_of': 'au lieu de',
      'no_products': 'Aucun produit disponible',
      'cart_title': 'Votre Panier',
      'empty_cart': 'Votre panier est vide',
      'total': 'Total à payer',
      'free_delivery_note': '🚚 Livraison 100% Gratuite à Rabat • Paiement à la livraison',
      'checkout_title': 'Informations de livraison (Rabat)',
      'full_name': 'Nom complet',
      'phone': 'Numéro de téléphone',
      'neighborhood': 'Quartier à Rabat',
      'address': 'Adresse exacte',
      'confirm_order': 'Confirmer la commande (COD)',
      'fill_err': 'Veuillez remplir tous les champs',
      'order_success': 'Commande confirmée ! N° :',
      'orders_title': 'Suivre mes commandes',
      'enter_phone': 'Entrez votre téléphone pour suivre vos commandes',
      'search_btn': 'Rechercher',
      'no_orders': 'Aucune commande trouvée',
      'st_new': '🟡 En préparation',
      'st_delivering': '🚚 En cours de livraison',
      'st_delivered': '🟢 Livrée',
      'st_cancelled': '🔴 Annulée',
    }
  };
  return dict[lang]?[key] ?? dict['ar']![key]!;
}
