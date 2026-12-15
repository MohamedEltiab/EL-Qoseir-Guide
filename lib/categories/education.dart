import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'education',
      categoryKey: 'education',
      themeColor: Colors.indigo,
    );
  }
}
