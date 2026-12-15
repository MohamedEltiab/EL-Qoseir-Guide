import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'services',
      categoryKey: 'services',
      themeColor: Colors.green,
    );
  }
}
