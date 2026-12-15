import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class TransportPage extends StatelessWidget {
  const TransportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'transport',
      categoryKey: 'transport',
      themeColor: Colors.amber,
    );
  }
}
