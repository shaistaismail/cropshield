import 'dart:async';
import 'package:flutter/material.dart';

import '../../../data/models/expert_model.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/repositry/chat_repositry.dart';


class ChatProvider extends ChangeNotifier {
  final ChatRepository _repo = ChatRepository();
  StreamSubscription? _expertSub;
  StreamSubscription? _msgSub;

  List<ExpertModel> experts = [];
  List<ChatMessageModel> messages = [];
  bool isLoadingExperts = true;
  String? _chatId;
  String? error;

  void loadExperts() {
    _expertSub?.cancel();
    isLoadingExperts = true;
    _expertSub = _repo.watchExperts().listen((l) {
      // Online experts pehle
      l.sort((a, b) => (b.isOnline ? 1 : 0).compareTo(a.isOnline ? 1 : 0));
      experts = l;
      isLoadingExperts = false;
      notifyListeners();
    }, onError: (e) {
      error = e.toString();
      isLoadingExperts = false;
      notifyListeners();
    });
  }

  void openChat(String uid, String expertId) {
    _msgSub?.cancel();
    messages = [];
    _chatId = _repo.chatId(uid, expertId);
    notifyListeners();
    _msgSub = _repo.watchMessages(_chatId!).listen((l) {
      messages = l;
      notifyListeners();
    });
  }

  Future<void> send(String uid, String text) async {
    if (_chatId == null || text.trim().isEmpty) return;
    try {
      await _repo.sendMessage(
          _chatId!, ChatMessageModel(senderId: uid, text: text.trim()));
    } catch (e) {
      error = 'Message nahi gaya: $e';
      notifyListeners();
    }
  }

  /// dispose() mein call hota hai, is liye notifyListeners nahi.
  void closeChat() {
    _msgSub?.cancel();
    _msgSub = null;
    messages = [];
    _chatId = null;
  }

  @override
  void dispose() {
    _expertSub?.cancel();
    _msgSub?.cancel();
    super.dispose();
  }
}