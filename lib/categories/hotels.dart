import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class HotelsPage extends StatelessWidget {
  const HotelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'hotels',
      categoryKey: 'hotels',
      themeColor: Colors.indigo,
    );
  }
}
