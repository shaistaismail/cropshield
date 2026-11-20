import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constant/app_color.dart';
import '../../core/routes/app_routes.dart';

import '../../core/services/chat_service.dart';
import 'chat_screen.dart';

class ExpertHomeScreen extends StatefulWidget {
  const ExpertHomeScreen({super.key});

  @override
  State<ExpertHomeScreen> createState() => _ExpertHomeScreenState();
}

class _ExpertHomeScreenState extends State<ExpertHomeScreen>
    with WidgetsBindingObserver {
  final _db = FirebaseFirestore.instance;
  final _service = ChatService();
  final _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  // Jin chats ko "delivered" mark kar diya, unhein dobara mark na karein
  final Set<String> _deliveredDone = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setPresence(true); // login hote hi online
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // App background / band ho to offline, wapas aaye to online
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _setPresence(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _setPresence(false);
    }
  }

  Future<void> _setPresence(bool online) async {
    if (_uid.isEmpty) return;
    try {
      await _db.collection('experts').doc(_uid).set({
        'isOnline': online,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> _logout(BuildContext context) async {
    await _setPresence(false); // signOut se PEHLE offline karein
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.login, (route) => false);
  }

  // Farmer ka naya message mila => "delivered" mark karo
  void _markDelivered(List<Map<String, dynamic>> chats) {
    for (final c in chats) {
      final id = c['id'] as String?;
      if (id == null) continue;
      final fromOther = c['lastSenderId'] != null && c['lastSenderId'] != _uid;
      final status = c['lastStatus'] ?? 'sent';
      if (fromOther && status == 'sent' && !_deliveredDone.contains(id)) {
        _deliveredDone.add(id);
        _service.markDelivered(id, _uid);
      }
      if (status != 'sent') _deliveredDone.remove(id);
    }
  }

  Widget _statusIcon(String status) {
    return Icon(
      status == 'sent' ? Icons.done : Icons.done_all,
      size: 16,
      color: status == 'seen' ? Colors.blue : Colors.grey,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Expert Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // ---- Expert ki profile (naam, specialty, online switch) ----
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: _db.collection('experts').doc(_uid).snapshots(),
            builder: (context, snap) {
              final m = snap.data?.data() ?? {};
              final name = (m['name'] ?? 'Expert') as String;
              final specialty = (m['specialty'] ?? 'Crop Doctor') as String;
              final online = (m['isOnline'] ?? false) as bool;

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white,
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'E',
                            style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary),
                          ),
                        ),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: online ? Colors.greenAccent : Colors.grey,
                              shape: BoxShape.circle,
                              border:
                              Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Text(specialty,
                              style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Switch(
                          value: online,
                          activeThumbColor: Colors.white,
                          onChanged: (v) => _setPresence(v),
                        ),
                        Text(online ? 'Online' : 'Offline',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),

          // ---- Farmers ke messages ----
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _service.expertInbox(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final chats = snap.data!;
                if (chats.isEmpty) {
                  return const Center(
                      child: Text('Abhi koi farmer message nahi aaya'));
                }

                // Naye incoming messages => delivered
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _markDelivered(chats));

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: chats.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final c = chats[i];
                    final t = (c['updatedAt'] as Timestamp?)?.toDate();
                    final lastSenderId = c['lastSenderId'] as String?;
                    final status = (c['lastStatus'] ?? 'sent') as String;
                    final iSentLast = lastSenderId == _uid;
                    final unread =
                        lastSenderId != null && !iSentLast && status != 'seen';

                    return Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      elevation: 1,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: const CircleAvatar(
                            child: Icon(Icons.agriculture)),
                        title: Text(c['farmerName'] ?? 'Farmer',
                            style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Row(
                          children: [
                            if (iSentLast) ...[
                              _statusIcon(status),
                              const SizedBox(width: 4),
                            ],
                            Expanded(
                              child: Text(
                                c['lastMessage'] ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: unread
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              t == null
                                  ? ''
                                  : DateFormat('hh:mm a').format(t),
                              style: const TextStyle(fontSize: 11),
                            ),
                            if (unread)
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: c['id'],
                              farmerId: c['farmerId'],
                              expertId: c['expertId'],
                              farmerName: c['farmerName'] ?? 'Farmer',
                              expertName: c['expertName'] ?? 'Expert',
                              iAmExpert: true,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}