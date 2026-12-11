import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/fitgenie_theme.dart';
import '../services/username_service.dart';

/// Hook this once (e.g. in main()):
///   UsernameStrings.isEnglish = () => LanguageProvider().isEnglish;
/// Later these can move into AppStrings.
class UsernameStrings {
  static bool Function() isEnglish = () => true;

  static const Map<String, List<String>> _s = {
    // key: [English, Roman Urdu]
    'title': ['Choose your username', 'Apna username chuno'],
    'subtitle': [
      'This is how you are identified in FitGenie. It must be unique.',
      'FitGenie me tumhari pehchan yehi hogi. Ye unique hona chahiye.',
    ],
    'hint': ['username', 'username'],
    'rules': [
      '3-20 characters: letters, numbers and underscore',
      '3-20 characters: letters, numbers aur underscore',
    ],
    'checking': ['Checking...', 'Check ho raha hai...'],
    'available': ['Available', 'Available hai'],
    'taken': [
      'Already taken. Try one of these:',
      'Ye pehle se kisi ka hai. In me se chuno:'
    ],
    'invalid': [
      'Use 3-20 letters, numbers or _',
      '3-20 letters, numbers ya _ use karo'
    ],
    'reserved': ['This name is not allowed', 'Ye naam allowed nahi'],
    'error': [
      'Something went wrong. Try again.',
      'Kuch masla aaya. Dobara try karo.'
    ],
    'confirm': ['Continue', 'Aage barho'],
  };

  static String t(String key) => _s[key]![isEnglish() ? 0 : 1];
}

/// Wrap the main shell with this. Anyone without a username (new users and
/// old devices/accounts) sees the username screen first. If Firestore cannot
/// be reached, the user is let through and asked again next launch.
class UsernameGate extends StatefulWidget {
  const UsernameGate({super.key, required this.child});

  final Widget child;

  @override
  State<UsernameGate> createState() => _UsernameGateState();
}

class _UsernameGateState extends State<UsernameGate> {
  static String? _confirmedUid;

  late Future<bool> _check = _run();

  Future<bool> _run() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    if (_confirmedUid == user.uid) return true;
    try {
      final has = await UsernameService.hasUsername(user.uid);
      if (has) _confirmedUid = user.uid;
      return has;
    } catch (_) {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _check,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snap.data == true) return widget.child;

        final user = FirebaseAuth.instance.currentUser;
        return UsernameScreen(
          hint: user?.displayName ?? user?.email?.split('@').first,
          onDone: () {
            _confirmedUid = user?.uid;
            setState(() {
              _check = Future.value(true);
            });
          },
        );
      },
    );
  }
}

enum _Status { idle, checking, available, taken, invalid, reserved }

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key, required this.onDone, this.hint});

  final VoidCallback onDone;
  final String? hint;

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  _Status _status = _Status.idle;
  List<String> _suggestions = [];
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    final seed =
        (widget.hint ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '');
    if (seed.length >= 3) {
      _controller.text = seed.length > 20 ? seed.substring(0, 20) : seed;
      _onChanged(_controller.text);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    setState(() {
      _failed = false;
      _suggestions = [];
    });

    final check = UsernameService.validate(value);
    if (value.trim().isEmpty) {
      setState(() => _status = _Status.idle);
      return;
    }
    if (check == UsernameResult.invalid) {
      setState(() => _status = _Status.invalid);
      return;
    }
    if (check == UsernameResult.reserved) {
      setState(() => _status = _Status.reserved);
      return;
    }

    setState(() => _status = _Status.checking);
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      final name = value;
      try {
        final free = await UsernameService.isAvailable(name);
        if (!mounted || _controller.text != name) return;
        if (free) {
          setState(() => _status = _Status.available);
        } else {
          await _markTaken(name);
        }
      } catch (_) {
        if (!mounted || _controller.text != name) return;
        setState(() {
          _status = _Status.idle;
          _failed = true;
        });
      }
    });
  }

  Future<void> _markTaken(String name) async {
    setState(() => _status = _Status.taken);
    final list = await UsernameService.suggest(name);
    if (!mounted || _controller.text != name) return;
    setState(() => _suggestions = list);
  }

  Future<void> _submit() async {
    if (_busy || _status != _Status.available) return;
    setState(() {
      _busy = true;
      _failed = false;
    });

    final name = _controller.text;
    final result = await UsernameService.claim(name);
    if (!mounted) return;

    switch (result) {
      case UsernameResult.ok:
        widget.onDone();
        return;
      case UsernameResult.taken:
        await _markTaken(name);
      case UsernameResult.invalid:
        setState(() => _status = _Status.invalid);
      case UsernameResult.reserved:
        setState(() => _status = _Status.reserved);
      case UsernameResult.error:
        setState(() => _failed = true);
    }
    if (mounted) setState(() => _busy = false);
  }

  void _pick(String name) {
    _controller.text = name;
    _controller.selection = TextSelection.collapsed(offset: name.length);
    _onChanged(name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    String message;
    Color messageColor;
    switch (_status) {
      case _Status.checking:
        message = UsernameStrings.t('checking');
        messageColor = muted;
      case _Status.available:
        message = UsernameStrings.t('available');
        messageColor = FitGenieTheme.success;
      case _Status.taken:
        message = UsernameStrings.t('taken');
        messageColor = FitGenieTheme.error;
      case _Status.invalid:
        message = UsernameStrings.t('invalid');
        messageColor = FitGenieTheme.error;
      case _Status.reserved:
        message = UsernameStrings.t('reserved');
        messageColor = FitGenieTheme.error;
      case _Status.idle:
        message =
            _failed ? UsernameStrings.t('error') : UsernameStrings.t('rules');
        messageColor = _failed ? FitGenieTheme.error : muted;
    }
    if (_failed && _status != _Status.idle) {
      message = UsernameStrings.t('error');
      messageColor = FitGenieTheme.error;
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(UsernameStrings.t('title'),
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  UsernameStrings.t('subtitle'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLength: 20,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                  ],
                  decoration: InputDecoration(
                    hintText: UsernameStrings.t('hint'),
                    prefixText: '@',
                    counterText: '',
                  ),
                  onChanged: _onChanged,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 8),
                Text(message,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: messageColor)),
                if (_suggestions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in _suggestions)
                        ActionChip(
                            label: Text('@$s'), onPressed: () => _pick(s)),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                        _status == _Status.available && !_busy ? _submit : null,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(UsernameStrings.t('confirm')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
