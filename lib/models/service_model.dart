import 'package:flutter/material.dart';

class ServiceModel {
  final String name;
  final String loc;
  final String category;
  final Widget page;

  ServiceModel({
    required this.name,
    required this.loc,
    required this.category,
    required this.page,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'loc': loc,
      'category': category,
      'page': page,
    };
  }
}
