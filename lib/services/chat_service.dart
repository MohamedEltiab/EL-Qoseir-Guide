import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class ChatService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _chatsCollection = 'support_chats';

  // الحصول على معرف المستخدم الحالي
  static String? get currentUserId => _auth.currentUser?.uid;

  // فحص هل المستخدم الحالي أدمن
  static bool get isAdmin {
    final email = _auth.currentUser?.email?.toLowerCase().trim();
    return email == 'taip21401@gmail.com' || email == 'moali21401@gmail.com';
  }

  // إرسال رسالة في الشات
  static Future<void> sendMessage({
    required String text,
    String? targetUserId,
    String? targetUserName,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final String userId = isAdmin ? (targetUserId ?? '') : user.uid;
    if (userId.isEmpty) return;

    final String userName = isAdmin
        ? (targetUserName ?? 'مستخدم')
        : (user.displayName ?? user.email?.split('@').first ?? 'مستخدم');
    final String userEmail = user.email ?? '';

    final now = DateTime.now();

    try {
      // 1. إضافة الرسالة في Subcollection الرسائل
      await _firestore
          .collection(_chatsCollection)
          .doc(userId)
          .collection('messages')
          .add({
        'text': text,
        'senderId': user.uid,
        'senderEmail': userEmail,
        'senderName': isAdmin ? 'الدعم الفني' : userName,
        'isAdmin': isAdmin,
        'timestamp': FieldValue.serverTimestamp(),
        'createdAt': now.millisecondsSinceEpoch,
      });

      // 2. تحديث المجلد الرئيسي للمحادثة
      await _firestore.collection(_chatsCollection).doc(userId).set({
        'userId': userId,
        'userName': userName,
        'userEmail': user.email ?? '',
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'updatedAt': now.millisecondsSinceEpoch,
        'unreadByAdmin': !isAdmin,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Error sending chat message: $e');
      rethrow;
    }
  }

  // Stream لرسائل محادثة معينة (للمستخدم أو للأدمن في غرفة معينة)
  static Stream<QuerySnapshot> getMessagesStream(String userId) {
    return _firestore
        .collection(_chatsCollection)
        .doc(userId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Stream لجميع محادثات المستخدمين (خاص بالأدمن فقط)
  static Stream<QuerySnapshot> getAdminChatsStream() {
    return _firestore
        .collection(_chatsCollection)
        .orderBy('updatedAt', descending: true)
        .snapshots();
  }
}
