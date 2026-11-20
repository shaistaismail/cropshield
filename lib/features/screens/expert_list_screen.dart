import 'package:flutter/material.dart';

import '../../core/constant/app_color.dart';
import '../../core/services/chat_service.dart';
import '../../data/models/expert_model.dart';

import 'chat_screen.dart';

class ExpertListScreen extends StatelessWidget {
  const ExpertListScreen({super.key});

  Future<void> _openChat(BuildContext context, ExpertModel e) async {
    final service = ChatService();
    await service.ensureUser();
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: service.chatId(service.uid, e.id),
          farmerId: service.uid,
          expertId: e.id,
          farmerName: service.displayName,
          expertName: e.name,
          iAmExpert: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = ChatService();
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Expert Advice'),
      ),
      body: StreamBuilder<List<ExpertModel>>(
        stream: service.experts(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final experts = snap.data!;
          if (experts.isEmpty) {
            return const Center(child: Text('Abhi koi expert available nahi'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: experts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final e = experts[i];
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: const Icon(Icons.person, color: AppColors.primary),
                  ),
                  title: Text(e.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(e.specialty),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle,
                          size: 10,
                          color: e.isOnline ? Colors.green : Colors.grey),
                      const SizedBox(width: 6),
                      Text(e.isOnline ? 'Online' : 'Offline',
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                  onTap: () => _openChat(context, e),
                ),
              );
            },
          );
        },
      ),
    );
  }
}