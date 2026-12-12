// lib/services/chat_quota_service.dart
//
// AI chat ka daily limit ka *UX mirror*. Asli enforcement Worker mein hai
// (quota/{uid}_d<date>, daily hard cap): yahan ka counter sirf chips ke liye
// hai, is liye ise edit karke limit nahi kholi ja sakti.
//
//   users/{uid}/usage/chat  { date, used }      <- Worker likhta hai (read-only)
//   users/{uid}.chatBonus   { date, bonus }     <- rewarded ad se app likhti hai

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pro_service.dart';

class ChatQuotaService {
  ChatQuotaService._();
  static final ChatQuotaService instance = ChatQuotaService._();

  static const int dailyFree = 8;
  static const int bonusPerAd = 5;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> get _usageDoc =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('usage')
          .doc('chat');

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(_uid);

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  int _used(Map<String, dynamic>? d) {
    if (d == null || d['date'] != _today) return 0;
    return (d['used'] as num?)?.toInt() ?? 0;
  }

  int _bonus(Map<String, dynamic>? user) {
    final raw = user?['chatBonus'];
    if (raw is! Map || raw['date'] != _today) return 0;
    return (raw['bonus'] as num?)?.toInt() ?? 0;
  }

  /// UI ke liye: kitne messages bache hain (Pro par unlimited).
  Future<int> remaining() async {
    if (ProService.instance.isPro) return 1 << 30;
    try {
      final usage = await _usageDoc.get();
      final user = await _userDoc.get();
      return dailyFree + _bonus(user.data()) - _used(usage.data());
    } catch (_) {
      // Read fail ho to chat block na karo; Worker phir bhi rok dega.
      return dailyFree;
    }
  }

  /// Message bhejne se PEHLE ka soft check (counter yahan nahi barhta).
  Future<bool> tryConsume() async {
    if (ProService.instance.isPro) return true;
    return (await remaining()) > 0;
  }

  /// Rewarded ad dekhne ke baad call karo.
  Future<void> addBonus() async {
    try {
      await FirebaseFirestore.instance.runTransaction<void>((tx) async {
        final snap = await tx.get(_userDoc);
        final bonus = _bonus(snap.data());
        tx.set(
          _userDoc,
          {
            'chatBonus': {'date': _today, 'bonus': bonus + bonusPerAd},
          },
          SetOptions(merge: true),
        );
      });
    } catch (_) {
      // Bonus na mile to chat dobara try kar sakti hai; silent rakhna theek hai.
    }
  }
}

// Firestore rules: users/{uid}/usage/{docId} is read-only for clients; the
// `chatBonus` field lives on the user doc and stays client-writable.
