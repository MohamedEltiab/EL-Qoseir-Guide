import 'package:flutter/material.dart';
import '../widgets/category_list_template.dart';

class DoctorPage extends StatelessWidget {
  const DoctorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryListTemplate(
      titleKey: 'doctors',
      categoryKey: 'doctors',
      themeColor: Colors.teal,
    );
  }
}
