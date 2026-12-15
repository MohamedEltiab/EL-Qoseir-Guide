import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart';
import 'login_page.dart';
import 'translations.dart';

class GlobalMenu extends StatelessWidget {
  final bool showLogout;
  const GlobalMenu({super.key, this.showLogout = true});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);

    return PopupMenuButton<String>(
      icon: const Icon(Icons.settings_rounded, size: 28),
      onSelected: (value) {
        if (value == 'logout') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        } else if (value == 'about') {
          showAboutDialog(
            context: context,
            applicationName: AppTranslations.translate(context, 'app_title'),
            applicationVersion: '1.0.0',
            applicationIcon: const Icon(Icons.explore, color: Colors.blue, size: 50),
            children: [Text(AppTranslations.translate(context, 'about_desc'))],
          );
        }
      },
      itemBuilder: (context) => [
        // Language Submenu
        PopupMenuItem(
          enabled: false,
          child: Text(
            AppTranslations.translate(context, 'language'),
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
        PopupMenuItem(
          onTap: () => langProvider.setLocale(const Locale('ar', '')),
          child: const Row(children: [Icon(Icons.language, size: 18), SizedBox(width: 10), Text('العربية')]),
        ),
        PopupMenuItem(
          onTap: () => langProvider.setLocale(const Locale('en', '')),
          child: const Row(children: [Icon(Icons.language, size: 18), SizedBox(width: 10), Text('English')]),
        ),
        PopupMenuItem(
          onTap: () => langProvider.setLocale(const Locale('fr', '')),
          child: const Row(children: [Icon(Icons.language, size: 18), SizedBox(width: 10), Text('Français')]),
        ),
        const PopupMenuDivider(),
        // Theme Toggle
        PopupMenuItem(
          onTap: () => themeProvider.toggleTheme(),
          child: Row(
            children: [
              Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode, size: 18),
              const SizedBox(width: 10),
              Text(AppTranslations.translate(context, 'dark_mode')),
            ],
          ),
        ),

        if (showLogout) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: 'logout',
            child: Row(
              children: [
                const Icon(Icons.logout, size: 18, color: Colors.red),
                const SizedBox(width: 10),
                Text(AppTranslations.translate(context, 'logout'), style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
