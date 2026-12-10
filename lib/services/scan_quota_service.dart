// lib/services/scan_quota_service.dart
//
// Meal scan limit ka *UX mirror*. Asli enforcement Worker mein hai
// (quota/{uid}_d<date>: free 5/day, Pro 15/day), jo AI call se pehle count
// karta hai aur fail par refund karta hai. Worker har successful call ke baad
// users/{uid}/usage/scan document bhi update karta hai — app sirf usi ko read
// karti hai (rules client writes allow nahi karte), is liye counter reset
// karke limit kholna possible nahi.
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
  /// Read fail ho to limit bhari dikhate hain, taake scan na ruk jaye.
  Future<int> remaining() async {
    try {
      final s = await _doc.get();
      return quotaLeft(dailyLimit - _used(s.data()));
    } catch (_) {
      return dailyLimit;
    }
  }

  /// Scan se PEHLE ka soft check. Server hi final faisla karta hai, is liye
  /// yeh sirf wasted AI calls bachata hai; counter yahan nahi barhta.
  Future<bool> tryConsume() async => (await remaining()) > 0;

  static int quotaLeft(int value) => value < 0 ? 0 : value;
}

// Firestore rules: users/{uid}/usage/{docId} is read-only for clients.
