import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class ShopsPage extends StatelessWidget {
  const ShopsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'shops',
      categoryKey: 'shops',
      themeColor: Colors.blue,
    );
  }
}
