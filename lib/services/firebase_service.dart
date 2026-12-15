import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../models/category_item_model.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static const String _itemsCollection = 'items';

  // Stream للاستماع المباشر للبيانات من الفايربيس
  static Stream<List<CategoryItemModel>> getItemsStream() {
    return _firestore.collection(_itemsCollection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return CategoryItemModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // رفع صورة المعرض إلى Firebase Storage الحصول على رابط التحميل
  static Future<String> uploadImage(XFile pickedFile) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';
      final ref = _storage.ref().child('item_images').child(fileName);

      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        await ref.putData(bytes);
      } else {
        await ref.putFile(File(pickedFile.path));
      }

      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      rethrow;
    }
  }

  // إضافة عنصر جديد إلى الفايربيس
  static Future<void> addItem(CategoryItemModel item) async {
    try {
      await _firestore.collection(_itemsCollection).add(item.toMap());
    } catch (e) {
      debugPrint('Error adding item: $e');
      rethrow;
    }
  }

  // تعديل عنصر موجود
  static Future<void> updateItem(String id, CategoryItemModel item) async {
    try {
      await _firestore.collection(_itemsCollection).doc(id).update(item.toMap());
    } catch (e) {
      debugPrint('Error updating item: $e');
      rethrow;
    }
  }

  // حذف عنصر
  static Future<void> deleteItem(String id) async {
    try {
      await _firestore.collection(_itemsCollection).doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting item: $e');
      rethrow;
    }
  }
}
