import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class PharmaciesPage extends StatelessWidget {
  const PharmaciesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'pharmacies',
      categoryKey: 'pharmacies',
      themeColor: Colors.red,
    );
  }
}
