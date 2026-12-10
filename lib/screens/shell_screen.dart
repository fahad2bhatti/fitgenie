// lib/screens/shell_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../services/ai_service.dart';
import '../services/ad_manager.dart';
import '../services/chat_quota_service.dart';
import '../services/pro_service.dart';
import 'dashboard_screen.dart';
import 'paywall_screen.dart';
import 'calories_screen.dart';
import 'workout_screen.dart';
import 'progress_screen.dart';
import 'profile_screen.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/app_snackbar.dart';

// ============ MAIN SHELL SCREEN ============

class ShellScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const ShellScreen({
    super.key,
    required this.userId,
    required this.userName,
  });

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _currentIndex = 0;

  // Banner sirf Home, Nutrition aur Progress tab par
  bool get _showBanner =>
      _currentIndex == 0 || _currentIndex == 1 || _currentIndex == 3;

  void _goToWorkout() {
    setState(() => _currentIndex = 2);
  }

  void _openAICoach() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _AICoachScreen(
          userId: widget.userId,
          userName: widget.userName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: _buildCurrentPage()),
            if (_showBanner) const BannerAdWidget(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // Floating pill bottom bar in the original theme colours.
  // Navigation behaviour is unchanged: same five tabs, same indices.
  Widget _buildBottomBar() {
    final items = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home, AppStrings.get('shell_nav_home')),
      (
        Icons.restaurant_outlined,
        Icons.restaurant,
        AppStrings.get('shell_nav_nutrition'),
      ),
      (
        Icons.fitness_center_outlined,
        Icons.fitness_center,
        AppStrings.get('shell_nav_workout'),
      ),
      (
        Icons.trending_up_outlined,
        Icons.trending_up,
        AppStrings.get('shell_nav_progress'),
      ),
      (
        Icons.person_outline,
        Icons.person,
        AppStrings.get('shell_nav_profile'),
      ),
    ];

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: FitGenieTheme.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: FitGenieTheme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++)
              Expanded(child: _buildBottomBarItem(i, items[i])),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBarItem(int index, (IconData, IconData, String) item) {
    final selected = _currentIndex == index;
    final isCenter = index == 2;

    if (isCenter) {
      return InkWell(
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: const Offset(0, -14),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: FitGenieTheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: FitGenieTheme.bg, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: FitGenieTheme.primary.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  selected ? item.$2 : item.$1,
                  color: FitGenieTheme.onPrimary,
                  size: 26,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -10),
              child: Text(
                item.$3,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: selected ? 12 : 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? FitGenieTheme.primary
                      : FitGenieTheme.muted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? item.$2 : item.$1,
              color: selected ? FitGenieTheme.primary : FitGenieTheme.muted,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              item.$3,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: selected ? 12 : 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? FitGenieTheme.primary : FitGenieTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_currentIndex) {
      case 0:
        return DashboardScreen(
          userId: widget.userId,
          userName: widget.userName,
          onTapWorkout: _goToWorkout,
          onTapAICoach: _openAICoach,
        );
      case 1:
        return CaloriesScreen(userId: widget.userId);
      case 2:
        return WorkoutScreen(userId: widget.userId);
      case 3:
        return ProgressScreen(userId: widget.userId);
      case 4:
        return ProfileScreen(userId: widget.userId);
      default:
        return DashboardScreen(
          userId: widget.userId,
          userName: widget.userName,
          onTapWorkout: _goToWorkout,
          onTapAICoach: _openAICoach,
        );
    }
  }
}

// ============ PROFESSIONAL AI COACH SCREEN ============

class _AICoachScreen extends StatefulWidget {
  final String userId;
  final String userName;

  const _AICoachScreen({
    required this.userId,
    required this.userName,
  });

  @override
  State<_AICoachScreen> createState() => _AICoachScreenState();
}

class _AICoachScreenState extends State<_AICoachScreen>
    with TickerProviderStateMixin {
  // chat-v2
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();

  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;
  int? _quotaLeft;
  late AnimationController _typingAnimationController;

  @override
  void initState() {
    super.initState();
    _typingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _addWelcomeMessage();
    _refreshQuotaChip();
    ProService.instance.addListener(_onProChanged);
  }

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    _typingAnimationController.dispose();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  /// "5/8 messages left today" chip in the app bar.
  Future<void> _refreshQuotaChip() async {
    try {
      final left = await ChatQuotaService.instance.remaining();
      if (mounted) setState(() => _quotaLeft = left);
    } catch (_) {
      // Offline: leave the chip hidden rather than show a wrong number.
    }
  }

  /// Loading flag + typing animation ek saath (animation sirf tab chale jab zaroorat ho)
  void _setLoading(bool value) {
    _isLoading = value;
    if (value) {
      _typingAnimationController.repeat();
    } else {
      _typingAnimationController.stop();
    }
  }

  void _addWelcomeMessage() {
    final name = widget.userName.isNotEmpty
        ? widget.userName
        : AppStrings.get('shell_champ_fallback');
    _messages.add(_ChatMessage(
      text: AppStrings.get('chat_welcome', params: {'name': name}),
      isUser: false,
      timestamp: DateTime.now(),
    ));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  // Firestore error / offline mein user ko block nahi karte
  Future<bool> _consumeQuota() async {
    try {
      return await ChatQuotaService.instance.tryConsume();
    } catch (_) {
      return true;
    }
  }

  Future<void> _offerChatBonus(String text) async {
    if (!mounted) return;
    // Two ways forward: earn 5 more messages with an ad, or go Pro.
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.get('ad_chat_limit_title')),
        content: Text(AppStrings.get('ad_chat_limit_body',
            params: {'count': '${ChatQuotaService.bonusPerAd}'})),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'cancel'),
            child: Text(AppStrings.get('chat_cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'pro'),
            style: FilledButton.styleFrom(
              backgroundColor: FitGenieTheme.primary,
              foregroundColor: FitGenieTheme.onPrimary,
              minimumSize: const Size(88, 46),
            ),
            child: Text(AppStrings.get('chat_go_pro')),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, 'ad'),
            style: OutlinedButton.styleFrom(minimumSize: const Size(88, 46)),
            child: Text(AppStrings.get('ad_watch')),
          ),
        ],
      ),
    );
    if (!mounted) return;

    if (choice == 'pro') {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (!mounted) return;
      _refreshQuotaChip();
      if (ProService.instance.isPro) await _sendMessage(text);
      return;
    }
    if (choice != 'ad') return;

    final result = await AdManager.instance.showRewarded(RewardKind.chat);
    if (!mounted) return;
    if (result == RewardResult.dismissed) {
      AppSnackbar.showInfo(context, AppStrings.get('ad_not_completed'));
      return;
    }
    await ChatQuotaService.instance.addBonus();
    if (mounted) await _sendMessage(text);
  }

  Future<void> _sendMessage(String text) async {
    final userMessage = text.trim();
    // Guard: pehle tap par hi lock lag jata hai, to 2-3 tap par 2-3 message nahi jate
    if (userMessage.isEmpty || _isLoading) return;

    // Foran (kisi await se pehle): text box saaf, user ka message screen par, lock
    final userMsg = _ChatMessage(
      text: userMessage,
      isUser: true,
      timestamp: DateTime.now(),
    );
    _controller.clear();
    setState(() {
      _messages.add(userMsg);
      _setLoading(true);
    });
    _scrollToBottom();

    // Quota check ab baad mein (message pehle hi dikh chuka hai)
    final allowed = await _consumeQuota();
    if (!mounted) return;

    if (!allowed) {
      // Limit khatam: message wapas lo aur text box mein bhi wapas rakho
      setState(() {
        _messages.remove(userMsg);
        _setLoading(false);
      });
      _controller.text = userMessage;
      _controller.selection =
          TextSelection.collapsed(offset: userMessage.length);
      await _offerChatBonus(userMessage);
      return;
    }
    _refreshQuotaChip();

    String reply;
    try {
      reply = await _aiService.chat(
        uid: widget.userId,
        userMessage: userMessage,
      );
    } catch (e) {
      reply = AppStrings.get('chat_error');
    }

    if (!mounted) return;
    setState(() {
      _messages.add(_ChatMessage(
        text: reply,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      _setLoading(false);
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 400;

    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 12 : 16,
                  vertical: 16,
                ),
                itemCount: _messages.length + (_isLoading ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isLoading) {
                    return _buildTypingIndicator();
                  }
                  return _buildMessageBubble(_messages[index], isSmallScreen);
                },
              ),
            ),
            _buildQuickActions(),
            _buildInputArea(isSmallScreen),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final t = Theme.of(context).textTheme;
    return AppBar(
      backgroundColor: FitGenieTheme.bg,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.get('shell_ai_coach_title'), style: t.headlineSmall),
          const SizedBox(height: 2),
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _isLoading
                      ? FitGenieTheme.warning
                      : FitGenieTheme.success,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _isLoading
                    ? AppStrings.get('chat_thinking')
                    : AppStrings.get('chat_online'),
                style: const TextStyle(
                  fontSize: 11,
                  color: FitGenieTheme.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        _buildQuotaChip(),
        IconButton(
          icon: const Icon(Icons.info_outline,
              color: FitGenieTheme.muted, size: 22),
          tooltip: AppStrings.get('shell_about_ai_coach'),
          onPressed: _showAboutDialog,
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline,
              color: FitGenieTheme.muted, size: 22),
          tooltip: AppStrings.get('shell_clear_chat'),
          onPressed: _showClearChatDialog,
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: FitGenieTheme.border),
      ),
    );
  }

  /// "5/8 messages left today", or Unlimited for Pro.
  Widget _buildQuotaChip() {
    final isPro = ProService.instance.isPro;
    final left = _quotaLeft;
    if (!isPro && left == null) return const SizedBox.shrink();

    final limit = ChatQuotaService.dailyFree;
    final label = isPro
        ? AppStrings.get('quota_unlimited_chat')
        : AppStrings.get('quota_left_chat', params: {
            'left': '${left! > limit ? limit : left}',
            'limit': '$limit',
          });

    return Center(
      child: Container(
        margin: const EdgeInsets.only(right: 4),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: FitGenieTheme.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: FitGenieTheme.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: FitGenieTheme.muted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color: FitGenieTheme.bg,
        border: Border(top: BorderSide(color: FitGenieTheme.border)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _buildQuickChip(AppStrings.get('chat_workout'),
              AppStrings.get('chat_msg_workout')),
          _buildQuickChip(
              AppStrings.get('chat_diet'), AppStrings.get('chat_msg_diet')),
          _buildQuickChip(
              AppStrings.get('chat_motivate'), AppStrings.get('chat_msg_motivate')),
          _buildQuickChip(
              AppStrings.get('chat_weight_loss'), AppStrings.get('chat_msg_weight_loss')),
          _buildQuickChip(
              AppStrings.get('chat_muscle_gain'), AppStrings.get('chat_msg_muscle_gain')),
          _buildQuickChip(
              AppStrings.get('chat_hydration'), AppStrings.get('chat_msg_hydration')),
          _buildQuickChip(
              AppStrings.get('chat_recovery'), 'Recovery tips batao'),
        ],
      ),
    );
  }

  Widget _buildQuickChip(String label, String message) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: _isLoading ? null : () => _sendMessage(message),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FitGenieTheme.border),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _isLoading
                    ? FitGenieTheme.muted
                    : FitGenieTheme.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(bool isSmallScreen) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        isSmallScreen ? 12 : 16,
        10,
        isSmallScreen ? 12 : 16,
        12,
      ),
      decoration: const BoxDecoration(
        color: FitGenieTheme.bg,
        border: Border(top: BorderSide(color: FitGenieTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: FitGenieTheme.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: FitGenieTheme.border),
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(
                  color: FitGenieTheme.text,
                  fontSize: 15,
                ),
                maxLines: 4,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: AppStrings.get('chat_placeholder'),
                  hintStyle: const TextStyle(
                    color: FitGenieTheme.muted,
                    fontSize: 14,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _isLoading ? null : () => _sendMessage(_controller.text),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    _isLoading ? FitGenieTheme.border : FitGenieTheme.primary,
              ),
              child: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: FitGenieTheme.muted,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_upward_rounded,
                      color: FitGenieTheme.onPrimary,
                      size: 22,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(_ChatMessage message, bool isSmallScreen) {
    final maxWidth =
        MediaQuery.of(context).size.width * (isSmallScreen ? 0.86 : 0.8);
    final isUser = message.isUser;
    final textColor = isUser ? FitGenieTheme.onPrimary : FitGenieTheme.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 14 : 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isUser ? FitGenieTheme.primary : FitGenieTheme.card,
                  border:
                      isUser ? null : Border.all(color: FitGenieTheme.border),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                ),
                child:
                    _buildFormattedText(message.text, isSmallScreen, textColor),
              ),
              const SizedBox(height: 4),
              Text(
                _formatTime(message.timestamp),
                style: const TextStyle(
                  fontSize: 10,
                  color: FitGenieTheme.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormattedText(String text, bool isSmallScreen, Color color) {
    final lines = text.split('\n');
    final List<Widget> widgets = [];
    final fontSize = isSmallScreen ? 13.5 : 14.5;

    for (final line in lines) {
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }

      if (line.contains('**')) {
        widgets.add(_buildRichText(line, fontSize, color));
      } else if (line.contains('━━━')) {
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Container(height: 1, color: FitGenieTheme.border),
        ));
      } else {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            line,
            style: TextStyle(color: color, fontSize: fontSize, height: 1.5),
          ),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildRichText(String line, double fontSize, Color color) {
    final regex = RegExp(r'\*\*(.*?)\*\*');
    final matches = regex.allMatches(line);
    final baseStyle = TextStyle(color: color, fontSize: fontSize, height: 1.5);

    if (matches.isEmpty) return Text(line, style: baseStyle);

    final List<TextSpan> spans = [];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: line.substring(lastEnd, match.start)));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(fontWeight: FontWeight.w800),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < line.length) {
      spans.add(TextSpan(text: line.substring(lastEnd)));
    }

    return RichText(text: TextSpan(style: baseStyle, children: spans));
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: FitGenieTheme.card,
            border: Border.all(color: FitGenieTheme.border),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTypingDot(0),
              const SizedBox(width: 4),
              _buildTypingDot(1),
              const SizedBox(width: 4),
              _buildTypingDot(2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return AnimatedBuilder(
      animation: _typingAnimationController,
      builder: (context, child) {
        final value = (_typingAnimationController.value + index * 0.2) % 1.0;
        final wave = 0.5 - (value - 0.5).abs();
        final size = 6.0 + (2.0 * wave * 2);
        final opacity = 0.3 + (0.7 * wave * 2);

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: FitGenieTheme.textSecondary.withValues(alpha: opacity),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final hour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void _showAboutDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.get('chat_about_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.get('chat_about_powered'),
              style: const TextStyle(color: FitGenieTheme.muted),
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.get('chat_about_features'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(AppStrings.get('chat_about_workouts')),
            Text(AppStrings.get('chat_about_nutrition')),
            Text(AppStrings.get('chat_about_motivation')),
            Text(AppStrings.get('chat_about_progress')),
            const SizedBox(height: 16),
            Text(
              AppStrings.get('chat_about_data'),
              style: const TextStyle(color: FitGenieTheme.muted, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.get('chat_got_it')),
          ),
        ],
      ),
    );
  }

  void _showClearChatDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.get('chat_clear_title')),
        content: Text(AppStrings.get('chat_clear_sub')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppStrings.get('chat_cancel')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _addWelcomeMessage();
              });
              HapticFeedback.lightImpact();
            },
            style: FilledButton.styleFrom(
              backgroundColor: FitGenieTheme.error,
              minimumSize: const Size(96, 46),
            ),
            child: Text(AppStrings.get('chat_clear')),
          ),
        ],
      ),
    );
  }

}

// ============ CHAT MESSAGE MODEL ============

class _ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  _ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
