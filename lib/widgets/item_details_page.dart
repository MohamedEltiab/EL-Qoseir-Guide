import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/category_item_model.dart';
import '../translations.dart';
import '../admin/add_edit_item_page.dart';
import '../services/firebase_service.dart';

class ItemDetailsPage extends StatelessWidget {
  final CategoryItemModel item;

  const ItemDetailsPage({super.key, required this.item});

  bool get _isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return false;
    final email = user.email!.toLowerCase().trim();
    return email == 'taip21401@gmail.com' || email == 'moali21401@gmail.com';
  }

  Future<void> _launchWhatsApp(String phone) async {
    final url = Uri.parse("https://wa.me/2$phone");
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _makeCall(String phone) async {
    final url = Uri.parse("tel:$phone");
    await launchUrl(url);
  }

  Future<void> _openGoogleMaps(BuildContext context) async {
    final String addressText = item.address.get('ar');
    Uri googleMapsUrl;
    if (item.mapUrl != null && item.mapUrl!.trim().isNotEmpty) {
      final rawUrl = item.mapUrl!.trim();
      googleMapsUrl = Uri.parse(rawUrl.startsWith('http') ? rawUrl : 'https://$rawUrl');
    } else {
      final query = Uri.encodeComponent('$addressText, القصير, البحر الأحمر');
      googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    }
    try {
      if (!await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('فشل فتح تطبيق الخرائط')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في فتح الخريطة: $e')),
        );
      }
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف المكان / العقار'),
        content: const Text('هل أنت تأكد من رغبتك في الحذف نهائياً؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (item.id != null) {
                await FirebaseService.deleteItem(item.id!);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم الحذف بنجاح')),
                  );
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage(String imageSource) {
    if (imageSource.isEmpty) {
      return Container(
        color: item.categoryKey == 'real_estate' ? Colors.purple.shade700 : Colors.teal.shade700,
        child: Center(
          child: Icon(item.categoryKey == 'real_estate' ? Icons.home_work_rounded : Icons.storefront_rounded, size: 100, color: Colors.white70),
        ),
      );
    }

    if (imageSource.startsWith('data:image') || !imageSource.startsWith('http')) {
      try {
        final cleanBase64 = imageSource.contains(',') ? imageSource.split(',').last : imageSource;
        final bytes = base64Decode(cleanBase64);
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, size: 80, color: Colors.grey),
          ),
        );
      } catch (_) {}
    }

    return Image.network(
      imageSource,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey[300],
        child: const Icon(Icons.image_not_supported, size: 80, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final isRealEstate = item.categoryKey == 'real_estate';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header مع صورة كبيرة وزري تعديل وحذف للأدمن
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            actions: [
              if (_isAdmin) ...[
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  tooltip: 'تعديل البيانات',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => AddEditItemPage(itemToEdit: item),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  tooltip: 'حذف',
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeaderImage(item.image),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.name.get(locale), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                            Text(item.sub.get(locale), style: TextStyle(fontSize: 16, color: isRealEstate ? Colors.purple[700] : Colors.teal[700])),
                          ],
                        ),
                      ),
                      if (item.rating > 0 && !isRealEstate)
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(15)),
                          child: Row(children: [const Icon(Icons.star, color: Colors.amber), Text('${item.rating}', style: const TextStyle(fontWeight: FontWeight.bold))]),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(item.desc.get(locale), style: const TextStyle(fontSize: 16, height: 1.6, color: Colors.black87)),
                  const Divider(height: 40),
                  _customDetailRow(
                    context,
                    isRealEstate ? Icons.monetization_on : Icons.access_time,
                    isRealEstate ? 'السعر وخطة الدفع' : AppTranslations.translate(context, 'hours'),
                    item.hours.get(locale),
                  ),
                  _customDetailRow(
                    context,
                    Icons.location_on,
                    AppTranslations.translate(context, 'address'),
                    item.address.get(locale),
                  ),
                  const SizedBox(height: 20),

                  // زر فتح المكان على خرائط جوجل
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _openGoogleMaps(context),
                      icon: const Icon(Icons.map_rounded, color: Colors.white, size: 24),
                      label: const Text(
                        'عرض وتوجيه الموقع على خرائط جوجل (Google Maps)',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD32F2F),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(child: _actionBtn(Icons.call, 'call', isRealEstate ? Colors.purple : Colors.teal, () => _makeCall(item.phone))),
                      const SizedBox(width: 15),
                      Expanded(child: _actionBtn(Icons.chat, 'whatsapp', Colors.green, () => _launchWhatsApp(item.whatsapp))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _customDetailRow(BuildContext context, IconData icon, String labelText, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(width: 10),
          Text('$labelText: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _actionBtn(IconData icon, String labelKey, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Builder(builder: (context) => Text(AppTranslations.translate(context, labelKey), style: const TextStyle(color: Colors.white))),
      style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
    );
  }
}
