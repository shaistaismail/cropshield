import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../routes/app_routes.dart';

class RoleService {
  static const _kRole = 'user_role';
  static const _kCategory = 'user_category';

  /// Login ke baad role/category save karo
  static Future<void> saveSelection({
    required String role,
    String? category,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kRole, role);
    if (category != null) {
      await prefs.setString(_kCategory, category);
    } else {
      await prefs.remove(_kCategory);
    }
  }

  static Future<String?> getCategory() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kCategory);
  }

  /// Role: pehle Firestore se (asli), na mile to phone mein saved, warna farmer
  static Future<String> getRole() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();
        final r = (doc.data()?['role'] ?? '').toString().toLowerCase().trim();
        if (r.isNotEmpty) {
          await prefs.setString(_kRole, r); // cache update
          return r;
        }
      }
    } catch (_) {
      // internet na ho to neeche saved role use hoga
    }

    final saved = (prefs.getString(_kRole) ?? '').toLowerCase().trim();
    return saved.isEmpty ? 'farmer' : saved;
  }

  /// Logout par saaf karo
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kRole);
    await prefs.remove(_kCategory);
  }

  /// Role ke hisaab se sahi Home par bhejo
  static Future<void> goHome(BuildContext context) async {
    final role = await getRole();
    if (!context.mounted) return;

    final route = role == 'expert'
        ? AppRoutes.expertHome
        : AppRoutes.main; // <-- apne farmer home ka route lagayein

    Navigator.pushNamedAndRemoveUntil(context, route, (_) => false);
  }
}