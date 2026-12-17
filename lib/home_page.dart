import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'translations.dart';
import 'main.dart';
import 'favorites_provider.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/item_details_page.dart';
import 'models/category_item_model.dart';
import 'models/data_store.dart';
import 'login_page.dart';
import 'services/firebase_service.dart';
import 'admin/add_edit_item_page.dart';
import 'chat/chat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _bottomNavIndex = 0;
  String _selectedCategoryKey = 'restaurants';
  String _selectedRealEstateArea = 'الكل';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool get _isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return false;
    final email = user.email!.toLowerCase().trim();
    return email == 'taip21401@gmail.com' || email == 'moali21401@gmail.com';
  }

  List<CategoryItemModel> get _filteredServices {
    final String locale = Localizations.localeOf(context).languageCode;
    final query = _searchQuery.trim().toLowerCase();

    return DataStore.allItems.where((item) {
      final matchesCategory = item.categoryKey.trim().toLowerCase() == _selectedCategoryKey.trim().toLowerCase();
      if (!matchesCategory) return false;

      if (_selectedCategoryKey == 'real_estate' && _selectedRealEstateArea != 'الكل') {
        final matchesArea = item.realEstateArea == _selectedRealEstateArea ||
                            item.address.ar.contains(_selectedRealEstateArea) ||
                            item.sub.ar.contains(_selectedRealEstateArea) ||
                            item.desc.ar.contains(_selectedRealEstateArea) ||
                            item.name.ar.contains(_selectedRealEstateArea);
        if (!matchesArea) return false;
      }

      if (query.isEmpty) return true;

      final nameMatch = item.name.get(locale).toLowerCase().contains(query) ||
                        item.name.ar.toLowerCase().contains(query) ||
                        item.name.en.toLowerCase().contains(query);
      final subMatch = item.sub.get(locale).toLowerCase().contains(query) ||
                       item.sub.ar.toLowerCase().contains(query);
      final descMatch = item.desc.get(locale).toLowerCase().contains(query) ||
                        item.desc.ar.toLowerCase().contains(query);
      final addressMatch = item.address.get(locale).toLowerCase().contains(query) ||
                           item.address.ar.toLowerCase().contains(query);

      return nameMatch || subMatch || descMatch || addressMatch;
    }).toList();
  }

  Future<void> _makeCall(String phone) async {
    final url = Uri.parse("tel:$phone");
    if (!await launchUrl(url)) {
      debugPrint('Could not make call');
    }
  }

  void _showEmergencyOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppTranslations.translate(context, 'choose_emergency'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildEmergencyOption(context, 'ambulance', Colors.red, Icons.medical_services, '123'),
            _buildEmergencyOption(context, 'police', Colors.blue, Icons.local_police, '122'),
            _buildEmergencyOption(context, 'fire', Colors.orange, Icons.fire_truck, '180'),
            const SizedBox(height: 10),
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppTranslations.translate(context, 'cancel'), style: const TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyOption(BuildContext context, String key, Color color, IconData icon, String number) {
    return ListTile(
      leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
      title: Text(AppTranslations.translate(context, key)),
      onTap: () { Navigator.pop(context); _makeCall(number); },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.light ? const Color(0xFFF8F5F2) : Colors.black,
      body: _buildPageBody(),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: (_isAdmin && _bottomNavIndex == 0)
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (c) => AddEditItemPage(
                    initialCategoryKey: _selectedCategoryKey,
                  ),
                ),
              ),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('إضافة مكان', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFF004D40),
            )
          : null,
    );
  }

  Widget _buildPageBody() {
    switch (_bottomNavIndex) {
      case 0: return _buildHomeContent();
      case 1: return const ChatPage();
      case 2: return _buildSettingsContent();
      case 3: return _buildFavoritesContent();
      case 4: return _buildMyAccountContent();
      default: return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    return StreamBuilder<List<CategoryItemModel>>(
      stream: FirebaseService.getItemsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          DataStore.allItems = snapshot.data!;
        }

        return SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              _buildEmergencyBanner(context),
              _buildCategoryFilter(context),
              if (_selectedCategoryKey == 'real_estate') _buildRealEstateAreaFilter(context),
              _buildServiceList(context, _filteredServices),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFavoritesContent() {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final favorites = favoritesProvider.favorites.map((f) => DataStore.allItems.firstWhere((item) => item.name.get('ar') == f['name_ar'])).toList();

    return Scaffold(
      appBar: AppBar(title: Text(AppTranslations.translate(context, 'favorites'), style: const TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: favorites.isEmpty
          ? Center(child: Text(AppTranslations.translate(context, 'no_favorites')))
          : _buildServiceList(context, favorites),
    );
  }

  Widget _buildMyAccountContent() {
    final user = FirebaseAuth.instance.currentUser;
    final userName = user?.displayName ?? "زائر / مستخدم";
    final userEmail = user?.email ?? "غير مسجل";

    return Scaffold(
      appBar: AppBar(title: Text(AppTranslations.translate(context, 'my_account')), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(radius: 60, backgroundColor: Colors.teal, child: Icon(Icons.person, size: 80, color: Colors.white)),
            const SizedBox(height: 20),
            Text(userName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(userEmail, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            _buildAccountTile(Icons.person_outline, 'name', userName),
            _buildAccountTile(Icons.email_outlined, 'email', userEmail),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (c) => const LoginPage()), (r) => false);
                  }
                },
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(AppTranslations.translate(context, 'logout'), style: const TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), padding: const EdgeInsets.symmetric(vertical: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTile(IconData icon, String labelKey, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: Colors.teal),
        title: Text(AppTranslations.translate(context, labelKey), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(color: Color(0xFF004D40), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(Icons.location_on, color: Colors.orange, size: 16), SizedBox(width: 4), Text('البحر الأحمر - مصر', style: TextStyle(color: Colors.white70, fontSize: 12))]),
          const SizedBox(height: 20),
          Text(AppTranslations.translate(context, 'app_title'), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          Text(AppTranslations.translate(context, 'explore'), style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 25),
          CustomTextField(
            controller: _searchController,
            hintText: AppTranslations.translate(context, 'search_hint'),
            onChanged: (value) => setState(() => _searchQuery = value),
            onClear: () { _searchController.clear(); setState(() => _searchQuery = ''); },
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20), padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFF5722), Color(0xFFFF8A65)]), borderRadius: BorderRadius.circular(25)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(AppTranslations.translate(context, 'emergency_title'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), Text(AppTranslations.translate(context, 'emergency_desc'), style: const TextStyle(color: Colors.white70, fontSize: 12))])),
          const SizedBox(width: 10),
          ElevatedButton(onPressed: () => _showEmergencyOptions(context), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF263238), foregroundColor: Colors.white), child: Text(AppTranslations.translate(context, 'call'))),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    final List<String> categoriesKeys = ['restaurants', 'doctors', 'pharmacies', 'shops', 'hotels', 'education', 'transport', 'services', 'real_estate'];
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: categoriesKeys.length,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemBuilder: (context, index) {
          final key = categoriesKeys[index];
          bool isSelected = _selectedCategoryKey == key;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
            child: ChoiceChip(
              label: Text(AppTranslations.translate(context, key)),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedCategoryKey = key),
              selectedColor: const Color(0xFF004D40),
              labelStyle: TextStyle(color: isSelected ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRealEstateAreaFilter(BuildContext context) {
    final List<String> areaOptions = ['الكل', ...kRealEstateAreas];
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: areaOptions.length,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemBuilder: (context, index) {
          final area = areaOptions[index];
          final isSelected = _selectedRealEstateArea == area;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: ChoiceChip(
              label: Text(area, style: const TextStyle(fontSize: 12)),
              selected: isSelected,
              onSelected: (val) => setState(() => _selectedRealEstateArea = area),
              selectedColor: Colors.purple.shade700,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black87),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceList(BuildContext context, List<CategoryItemModel> list) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Text(
            'لا توجد أماكن أو خدمات متوفرة حالياً.\nيمكنك إضافة أماكن جديدة من زر الإضافة بالأسفل.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
          ),
        ),
      );
    }

    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final locale = Localizations.localeOf(context).languageCode;

    return ListView.builder(
      shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final itemMap = {'name': item.name.get(locale), 'name_ar': item.name.get('ar'), 'loc': item.address.get(locale), 'category': item.categoryKey};
        final isFav = favoritesProvider.isFavorite(itemMap);
        
        return ServiceCard(
          service: itemMap,
          isFav: isFav,
          onFavTap: () => favoritesProvider.toggleFavorite(itemMap),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ItemDetailsPage(item: item))),
        );
      },
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _bottomNavIndex, onTap: (index) => setState(() => _bottomNavIndex = index), type: BottomNavigationBarType.fixed, selectedItemColor: Colors.teal,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home), label: AppTranslations.translate(context, 'home')),
        BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline), label: AppTranslations.translate(context, 'support_chat')),
        BottomNavigationBarItem(icon: const Icon(Icons.settings), label: AppTranslations.translate(context, 'settings')),
        BottomNavigationBarItem(icon: const Icon(Icons.star), label: AppTranslations.translate(context, 'favorites')),
        BottomNavigationBarItem(icon: const Icon(Icons.person_outline), label: AppTranslations.translate(context, 'my_account')),
      ],
    );
  }

  Widget _buildSettingsContent() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppTranslations.translate(context, 'settings')), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(AppTranslations.translate(context, 'language')),
            trailing: PopupMenuButton<Locale>(
              onSelected: (l) => langProvider.setLocale(l),
              itemBuilder: (c) => [const PopupMenuItem(value: Locale('ar', ''), child: Text('العربية')), const PopupMenuItem(value: Locale('en', ''), child: Text('English')), const PopupMenuItem(value: Locale('fr', ''), child: Text('Français'))],
            ),
          ),
          SwitchListTile(title: Text(AppTranslations.translate(context, 'dark_mode')), secondary: const Icon(Icons.brightness_4), value: themeProvider.themeMode == ThemeMode.dark, onChanged: (v) => themeProvider.toggleTheme()),
        ],
      ),
    );
  }
}
