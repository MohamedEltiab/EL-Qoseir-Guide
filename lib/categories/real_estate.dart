import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class RealEstatePage extends StatelessWidget {
  const RealEstatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'real_estate',
      categoryKey: 'real_estate',
      themeColor: Colors.purple,
    );
  }
}
