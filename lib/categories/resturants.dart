import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class RestaurantPage extends StatelessWidget {
  const RestaurantPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'restaurants',
      categoryKey: 'restaurants',
      themeColor: Colors.orange,
    );
  }
}
