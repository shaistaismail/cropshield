
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constant/firestore.dart';
import '../../core/services/firestore_service.dart';
import '../models/chat_message_model.dart';
import '../models/expert_model.dart';

class ChatRepository {
  final FirestoreService _db = FirestoreService();

  Stream<List<ExpertModel>> watchExperts() {
    return _db.stream(FirestorePaths.experts).map((snap) => snap.docs
        .map((d) => ExpertModel.fromMap(d.id, d.data()))
        .toList());
  }

  /// Farmer aur expert ke liye ek hi chatId (hamesha same order)
  String chatId(String uid, String expertId) {
    final ids = [uid, expertId]..sort();
    return ids.join('_');
  }

  Stream<List<ChatMessageModel>> watchMessages(String chatId) {
    return _db.db
        .collection(FirestorePaths.chats)
        .doc(chatId)
        .collection(FirestorePaths.messages)
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs
        .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
        .toList());
  }

  Future<void> sendMessage(String chatId, ChatMessageModel msg) async {
    final chatRef = _db.db.collection(FirestorePaths.chats).doc(chatId);
    await chatRef.collection(FirestorePaths.messages).add(msg.toMap());
    await chatRef.set({
      'lastMessage': msg.text,
      'updatedAt': DateTime.now(),
    }, SetOptions(merge: true));
  }
}