import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String text;
  final DateTime time;
  final bool delivered;
  final bool seen;

  ChatMessageModel({
    this.id = '',
    required this.senderId,
    required this.text,
    DateTime? time,
    this.delivered = false,
    this.seen = false,
  }) : time = time ?? DateTime.now();

  factory ChatMessageModel.fromMap(String id, Map<String, dynamic> map) {
    return ChatMessageModel(
      id: id,
      senderId: (map['senderId'] ?? '') as String,
      text: (map['text'] ?? '') as String,
      // Server time aane tak timestamp null hota hai, tab abhi ka time lein
      time: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      delivered: map['delivered'] == true,
      seen: map['seen'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
      'delivered': delivered,
      'seen': seen,
    };
  }
}