import 'package:flutter/material.dart';
import '../translations.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  final bool isFav;
  final VoidCallback onFavTap;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.service,
    required this.isFav,
    required this.onFavTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        onTap: onTap,
        leading: IconButton(
          icon: Icon(isFav ? Icons.star : Icons.star_border,
              color: Colors.amber, size: 30),
          onPressed: onFavTap,
        ),
        title: Text(service['name']!,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(service['loc']!),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
              color: Colors.orange[50], borderRadius: BorderRadius.circular(5)),
          child: Text(
            AppTranslations.translate(context, service['category']),
            style: const TextStyle(color: Colors.orange, fontSize: 10),
          ),
        ),
      ),
    );
  }
}

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.start,
        style: const TextStyle(color: Colors.black),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          prefixIcon: IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey),
            onPressed: onClear,
          ),
          icon: const Icon(Icons.search, color: Colors.grey),
        ),
      ),
    );
  }
}
