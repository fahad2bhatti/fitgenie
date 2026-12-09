// lib/services/scan_quota_service.dart
//
// Meal scan ka daily limit. Chat quota ki tarah Firestore mein rakha hai
// taake app data clear karne se limit reset na ho. Free users ko dailyFree,
// Pro users ko dailyPro scans milte hain. Limits Worker/Remote Config se aayen
// to yahan default badal dena.
//
// Doc: users/{uid}/usage/scan  ->  { date: 'yyyy-MM-dd', used: int }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pro_service.dart';

class ScanQuotaService {
  ScanQuotaService._();
  static final ScanQuotaService instance = ScanQuotaService._();

  static const int dailyFree = 5;
  static const int dailyPro = 15;

  int get dailyLimit => ProService.instance.isPro ? dailyPro : dailyFree;

  DocumentReference<Map<String, dynamic>> get _doc {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('usage')
        .doc('scan');
  }

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  int _used(Map<String, dynamic>? d) {
    if (d == null || d['date'] != _today) return 0;
    return (d['used'] as num?)?.toInt() ?? 0;
  }

  /// UI ke liye: aaj kitne scans bache hain (free: dailyFree, Pro: dailyPro).
  Future<int> remaining() async {
    final s = await _doc.get();
    final left = dailyLimit - _used(s.data());
    return left < 0 ? 0 : left;
  }

  /// Scan karne se PEHLE call karo. false aaye to Pro upsell dikhao.
  Future<bool> tryConsume() {
    final limit = dailyLimit;
    return FirebaseFirestore.instance.runTransaction<bool>((tx) async {
      final s = await tx.get(_doc);
      final used = _used(s.data());
      if (used >= limit) return false;
      tx.set(_doc, {
        'date': _today,
        'used': used + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    });
  }
}

// Firestore rules: users/{uid}/usage/{docId} owner-only (chat quota ke saath).
