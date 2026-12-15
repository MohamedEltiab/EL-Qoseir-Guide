import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../translations.dart';
import '../models/category_item_model.dart';
import '../models/data_store.dart';
import '../services/firebase_service.dart';
import 'item_details_page.dart';

class CategoryListTemplate extends StatelessWidget {
  final String titleKey;
  final String categoryKey;
  final Color themeColor;

  const CategoryListTemplate({
    super.key,
    required this.titleKey,
    required this.categoryKey,
    required this.themeColor,
  });

  Future<void> _launchWhatsApp(String phone) async {
    final url = Uri.parse("https://wa.me/2$phone");
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  Future<void> _makeCall(String phone) async {
    final url = Uri.parse("tel:$phone");
    await launchUrl(url);
  }

  Future<void> _openGoogleMaps(String addressText) async {
    final query = Uri.encodeComponent('$addressText, القصير, البحر الأحمر');
    final googleMapsUrl = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    try {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    final isRealEstate = categoryKey == 'real_estate';

    return Scaffold(
      appBar: AppBar(
        title: Text(AppTranslations.translate(context, titleKey),
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: StreamBuilder<List<CategoryItemModel>>(
        stream: FirebaseService.getItemsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allItems = snapshot.data ?? DataStore.allItems;
          final items = allItems.where((i) => i.categoryKey == categoryKey).toList();

          if (items.isEmpty) {
            return Center(
              child: Text(
                isRealEstate ? 'لا توجد عقارات مضافة حالياً' : 'لا توجد أماكن أو خدمات متوفرة في هذا القسم حالياً',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                elevation: 8,
                shadowColor: themeColor.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                margin: const EdgeInsets.only(bottom: 25),
                child: InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => ItemDetailsPage(item: item),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                            child: _buildItemImage(item.image, themeColor),
                          ),
                          if (item.clinic != null)
                            Positioned(
                              top: 15,
                              right: 15,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: themeColor, borderRadius: BorderRadius.circular(20)),
                                child: Text(item.clinic!.get(locale),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                              ),
                            ),
                        ],
                      ),
                      Padding(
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
                                      Text(item.name.get(locale),
                                          style: const TextStyle(
                                              fontSize: 22, fontWeight: FontWeight.w900)),
                                      Text(item.sub.get(locale),
                                          style: TextStyle(
                                              color: themeColor.withOpacity(0.8),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                    ],
                                  ),
                                ),
                                if (item.rating > 0 && !isRealEstate)
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                        color: Colors.amber[50],
                                        borderRadius: BorderRadius.circular(12)),
                                    child: Row(children: [
                                      const Icon(Icons.star, color: Colors.amber, size: 18),
                                      const SizedBox(width: 4),
                                      Text('${item.rating}',
                                          style: const TextStyle(fontWeight: FontWeight.bold))
                                    ]),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 15),
                            Text(item.desc.get(locale),
                                style: TextStyle(color: Colors.grey[600], height: 1.4)),
                            const Divider(height: 30),
                            _customInfoRow(
                              context,
                              isRealEstate ? Icons.monetization_on_rounded : Icons.access_time_rounded,
                              isRealEstate ? 'السعر' : AppTranslations.translate(context, 'hours'),
                              item.hours.get(locale),
                              isRealEstate ? Colors.green : Colors.blue,
                            ),
                            const SizedBox(height: 10),
                            _customInfoRow(
                              context,
                              Icons.location_on_rounded,
                              AppTranslations.translate(context, 'address'),
                              item.address.get(locale),
                              Colors.red,
                            ),
                            const SizedBox(height: 25),
                            Row(
                              children: [
                                Expanded(
                                    child: _actionBtn(
                                        Icons.call,
                                        AppTranslations.translate(context, 'call'),
                                        themeColor,
                                        () => _makeCall(item.phone))),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: _actionBtn(
                                        Icons.chat_bubble_rounded,
                                        AppTranslations.translate(context, 'whatsapp'),
                                        Colors.green[600]!,
                                        () => _launchWhatsApp(item.whatsapp))),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  onPressed: () => _openGoogleMaps(item.address.get(locale)),
                                  icon: const Icon(Icons.map_rounded),
                                  style: IconButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), foregroundColor: Colors.white),
                                  tooltip: 'خرائط جوجل',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildItemImage(String imageSource, Color themeColor) {
    if (imageSource.isEmpty) {
      return Container(
        height: 140,
        width: double.infinity,
        color: themeColor.withOpacity(0.12),
        child: Icon(categoryKey == 'real_estate' ? Icons.home_work_rounded : Icons.storefront_rounded, size: 60, color: themeColor),
      );
    }

    if (imageSource.startsWith('data:image') || !imageSource.startsWith('http')) {
      try {
        final cleanBase64 = imageSource.contains(',') ? imageSource.split(',').last : imageSource;
        final bytes = base64Decode(cleanBase64);
        return Image.memory(
          bytes,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 200,
            color: Colors.grey[300],
            child: const Icon(Icons.broken_image, size: 50),
          ),
        );
      } catch (_) {}
    }

    return Image.network(
      imageSource,
      height: 200,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: 200,
        color: Colors.grey[300],
        child: const Icon(Icons.image_not_supported, size: 50),
      ),
    );
  }

  Widget _customInfoRow(BuildContext context, IconData icon, String labelText, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text('$labelText: ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
      ],
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
