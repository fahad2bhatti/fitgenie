import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

enum UsernameResult { ok, taken, invalid, reserved, error }

/// Unique usernames. UID stays the main key everywhere; the username is only
/// an identity label. Uniqueness is enforced by the document id of
/// `usernames/{usernameLower}` (a doc id can never exist twice).
class UsernameService {
  UsernameService._();

  static final RegExp _valid = RegExp(r'^[a-z0-9_]{3,20}$');
  static const Set<String> _reserved = {
    'admin',
    'fitgenie',
    'genie',
    'support',
    'official',
    'moderator',
    'help',
    'team',
    'root',
  };

  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static String clean(String input) => input.trim().toLowerCase();

  static UsernameResult validate(String input) {
    final name = clean(input);
    if (!_valid.hasMatch(name)) return UsernameResult.invalid;
    if (_reserved.contains(name)) return UsernameResult.reserved;
    return UsernameResult.ok;
  }

  static Future<bool> hasUsername(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final lower = snap.data()?['usernameLower'];
    return lower is String && lower.isNotEmpty;
  }

  static Future<bool> isAvailable(String input) async {
    final snap = await _db.collection('usernames').doc(clean(input)).get();
    return !snap.exists;
  }

  /// Claims [input] for the signed-in user. Username is permanent: if the
  /// user already has one, the claim fails (username-locked).
  static Future<UsernameResult> claim(String input) async {
    final check = validate(input);
    if (check != UsernameResult.ok) return check;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return UsernameResult.error;

    final lower = clean(input);
    final uid = user.uid;
    final nameRef = _db.collection('usernames').doc(lower);
    final userRef = _db.collection('users').doc(uid);

    try {
      await _db.runTransaction((tx) async {
        final taken = await tx.get(nameRef);
        if (taken.exists) throw StateError('taken');

        final userSnap = await tx.get(userRef);
        final old = userSnap.data()?['usernameLower'];
        // username-locked: ek baar set hone ke baad change nahi hota.
        if (old is String && old.isNotEmpty && old != lower) {
          throw Exception('username-locked');
        }

        tx.set(nameRef, {
          'uid': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
        tx.set(
          userRef,
          {'username': input.trim(), 'usernameLower': lower},
          SetOptions(merge: true),
        );
      });
    } on StateError {
      return UsernameResult.taken;
    } catch (_) {
      return UsernameResult.error;
    }

    // Dashboard par customer dhundna asan ho; failure se kuch nahi bigarta.
    try {
      await Purchases.setDisplayName(input.trim());
    } catch (_) {}

    return UsernameResult.ok;
  }

  /// Up to [count] free alternatives close to [input].
  static Future<List<String>> suggest(String input, {int count = 4}) async {
    var base = clean(input).replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (base.length > 14) base = base.substring(0, 14);
    if (base.length < 3) base = 'fit${base.isEmpty ? 'user' : base}';

    final rnd = Random();
    final found = <String>[];
    final tried = <String>{clean(input)};

    for (var round = 0; round < 3 && found.length < count; round++) {
      final pool = <String>[
        if (round == 0) ...[
          '${base}_fit',
          'fit_$base',
          '${base}_genie',
          'the_$base'
        ],
        '$base${10 + rnd.nextInt(90)}',
        '${base}_${100 + rnd.nextInt(900)}',
        '$base${1000 + rnd.nextInt(9000)}',
      ]
          .where((n) =>
              _valid.hasMatch(n) && !_reserved.contains(n) && tried.add(n))
          .toList();

      final snaps = await Future.wait(
        pool.map((n) => _db.collection('usernames').doc(n).get()),
      );
      for (var i = 0; i < pool.length && found.length < count; i++) {
        if (!snaps[i].exists) found.add(pool[i]);
      }
    }
    return found;
  }

  /// Call from deleteAccount (before deleting users/{uid}) so the name is freed.
  static Future<void> release(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    final lower = snap.data()?['usernameLower'];
    if (lower is String && lower.isNotEmpty) {
      await _db.collection('usernames').doc(lower).delete();
    }
  }
}
