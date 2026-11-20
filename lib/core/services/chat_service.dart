import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/models/expert_model.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser?.uid ?? '';
  String get displayName => _auth.currentUser?.displayName ?? 'Farmer';

  /// Farmer ke liye: login nahi hai to anonymous login kar do
  Future<void> ensureUser() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
    }
  }

  /// ChatRepository wala hi format (sorted), taake dono jagah same id bane
  String chatId(String farmerId, String expertId) {
    final ids = [farmerId, expertId]..sort();
    return ids.join('_');
  }

  Stream<List<ExpertModel>> experts() {
    return _db.collection('experts').snapshots().map(
          (s) => s.docs.map((d) => ExpertModel.fromMap(d.id, d.data())).toList(),
    );
  }

  /// Ek expert ka online status (chat screen ke AppBar ke liye)
  /// Returns: {'isOnline': bool, 'lastSeen': DateTime?}
  Stream<Map<String, dynamic>> expertPresence(String expertId) {
    return _db.collection('experts').doc(expertId).snapshots().map((d) {
      final m = d.data() ?? {};
      return {
        'isOnline': m['isOnline'] == true,
        'lastSeen': (m['lastSeen'] as Timestamp?)?.toDate(),
      };
    });
  }

  /// Naye message pehle (descending), kyunke chat_screen mein reverse: true hai
  Stream<List<ChatMessageModel>> messages(String chatId) {
    return _db
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (s) => s.docs
          .map((d) => ChatMessageModel.fromMap(d.id, d.data()))
          .toList(),
    );
  }

  /// Expert ki inbox: jin chats mein expertId == meri uid
  Stream<List<Map<String, dynamic>>> expertInbox() {
    return _db
        .collection('chats')
        .where('expertId', isEqualTo: uid)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) => {...d.data(), 'id': d.id}).toList();
      list.sort((a, b) {
        final ta = (a['updatedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
        final tb = (b['updatedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
        return tb.compareTo(ta);
      });
      return list;
    });
  }

  Future<void> sendMessage({
    required String chatId,
    required String farmerId,
    required String expertId,
    required String farmerName,
    required String expertName,
    required String text,
  }) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final msgRef = chatRef.collection('messages').doc();
    final batch = _db.batch();

    batch.set(
      chatRef,
      {
        'farmerId': farmerId,
        'expertId': expertId,
        'farmerName': farmerName,
        'expertName': expertName,
        'lastMessage': text,
        'lastSenderId': uid, // NEW: last message kis ne bheja
        'lastStatus': 'sent', // NEW: sent -> delivered -> seen
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    batch.set(msgRef, {
      ...ChatMessageModel(senderId: uid, text: text).toMap(),
      'delivered': false, // NEW
      'seen': false, // NEW
    });

    await batch.commit();
  }

  /// Receiver ki app ko message mil gaya => delivered
  Future<void> markDelivered(String chatId, String myUid) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final q = await chatRef
        .collection('messages')
        .where('delivered', isEqualTo: false)
        .get();

    final batch = _db.batch();
    var changed = false;
    for (final d in q.docs) {
      if (d.data()['senderId'] != myUid) {
        batch.update(d.reference, {'delivered': true});
        changed = true;
      }
    }
    if (!changed) return;

    // Chat doc ko sirf tab update karein jab last message dusre ka ho
    final chat = await chatRef.get();
    final data = chat.data() ?? {};
    if (data['lastSenderId'] != myUid && data['lastStatus'] == 'sent') {
      batch.update(chatRef, {'lastStatus': 'delivered'});
    }
    await batch.commit();
  }

  /// Receiver ne chat screen khol kar message dekh liya => seen
  Future<void> markSeen(String chatId, String myUid) async {
    final chatRef = _db.collection('chats').doc(chatId);
    final q = await chatRef
        .collection('messages')
        .where('seen', isEqualTo: false)
        .get();

    final batch = _db.batch();
    var changed = false;
    for (final d in q.docs) {
      if (d.data()['senderId'] != myUid) {
        batch.update(d.reference, {'seen': true, 'delivered': true});
        changed = true;
      }
    }
    if (!changed) return;

    final chat = await chatRef.get();
    if (chat.data()?['lastSenderId'] != myUid) {
      batch.update(chatRef, {'lastStatus': 'seen'});
    }
    await batch.commit();
  }
}