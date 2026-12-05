import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_colors.dart';
import '../models/farm_models.dart';
import '../providers/farm_providers.dart';
import '../utils/app_snackbar.dart';
import '../utils/phone_call_helper.dart';

class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key});

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  bool _isResolvingThread = true;
  bool _isSending = false;
  bool _isCalling = false;
  bool _hadMessageStreamError = false;
  bool _parentExistedOnInit = false;

  String? _chatId;
  String? _resolveError;
  int? _lastLoggedDocCount;

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _threadDocStream;
  Stream<QuerySnapshot<Map<String, dynamic>>>? _messagesStream;

  @override
  void initState() {
    super.initState();
    _initSupportChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _initSupportChat() async {
    final authUser = FirebaseAuth.instance.currentUser;
    if (authUser == null || authUser.uid.isEmpty) {
      if (mounted) {
        setState(() {
          _isResolvingThread = false;
          _resolveError = 'Please sign in to access Support Chat.';
        });
      }
      return;
    }

    setState(() {
      _isResolvingThread = true;
      _resolveError = null;
    });

    try {
      final db = ref.read(databaseServiceProvider);
      final resolvedId = await db.resolveCustomerSupportChatId(authUser.uid);

      // Check whether the parent document already exists without swallowing real failures
      bool parentExists = false;
      try {
        final parentSnap = await FirebaseFirestore.instance
            .collection('support_chats')
            .doc(resolvedId)
            .get();
        parentExists = parentSnap.exists;
      } catch (e) {
        debugPrint('[CustomerChat] Parent check notice (chatId=$resolvedId): $e');
      }

      if (!mounted) return;
      debugPrint('[CustomerChat] Resolved chatId=$resolvedId (parentExists=$parentExists)');

      setState(() {
        _chatId = resolvedId;
        _parentExistedOnInit = parentExists;
        _isResolvingThread = false;
        _attachStreams(resolvedId);
      });
    } catch (e) {
      debugPrint('[CustomerChat] Init error: $e');
      if (!mounted) return;
      setState(() {
        _isResolvingThread = false;
        _resolveError = e.toString();
      });
    }
  }

  void _attachStreams(String chatId) {
    final chatDocRef =
        FirebaseFirestore.instance.collection('support_chats').doc(chatId);
    _threadDocStream = chatDocRef.snapshots();
    // Raw subcollection stream with NO `.orderBy('createdAt')` in Firestore so
    // docs with temporary null / missing / legacy timestamp fields are never dropped.
    _messagesStream = chatDocRef.collection('messages').snapshots();
    _hadMessageStreamError = false;
    _lastLoggedDocCount = null;
  }

  void _retryStreams() {
    final id = _chatId;
    if (id == null || id.isEmpty) {
      _initSupportChat();
      return;
    }
    setState(() {
      _attachStreams(id);
    });
  }

  Future<void> _handleSend(AppUser user) async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    final authUser = FirebaseAuth.instance.currentUser;
    final uid = authUser?.uid ?? '';
    if (uid.isEmpty) {
      AppSnackBar.showError(context, 'Please sign in to send support messages.');
      return;
    }

    final targetChatId = (_chatId != null && _chatId!.isNotEmpty)
        ? _chatId!
        : 'customer_$uid';

    setState(() => _isSending = true);
    try {
      final db = ref.read(databaseServiceProvider);
      final usedChatId = await db.sendCustomerSupportMessage(
        uid: uid,
        customerName: user.shopNameOrName,
        text: text,
        existingChatId: targetChatId,
        isFirstMessage: !_parentExistedOnInit,
      );

      _messageController.clear();

      if (mounted) {
        final shouldReattach = _hadMessageStreamError ||
            !_parentExistedOnInit ||
            _messagesStream == null ||
            _chatId != usedChatId;

        setState(() {
          _chatId = usedChatId;
          _parentExistedOnInit = true;
          if (shouldReattach) {
            _attachStreams(usedChatId);
          }
        });
      }
    } catch (e) {
      debugPrint('[CustomerChat] Send error (chatId=$targetChatId): $e');
      if (mounted) {
        AppSnackBar.showError(
          context,
          'Could not send message: ${e.toString().replaceFirst('Exception: ', '')}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  Future<void> _handleCallFarm() async {
    if (_isCalling) return;
    setState(() => _isCalling = true);
    try {
      await PhoneCallHelper.callFarm(context);
    } finally {
      if (mounted) setState(() => _isCalling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userAsync = ref.watch(currentUserStreamProvider);
    final authUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final user = userAsync.value ??
        AppUser(
          uid: authUid,
          name: 'Customer',
          email: '',
          role: 'Customer',
        );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0B1B3D) : AppColors.lightPrimaryNavy,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Farm Support Chat',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Direct line to Wimalasooriya Farms',
              style: TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _isCalling ? null : _handleCallFarm,
            tooltip: 'Call Farm',
            icon: _isCalling
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.darkPrimaryGold,
                    ),
                  )
                : const Icon(Icons.call_rounded, color: AppColors.darkPrimaryGold),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? const RadialGradient(
                  center: Alignment(0.0, -0.4),
                  radius: 1.4,
                  colors: [
                    Color(0xFF0F2656),
                    Color(0xFF0B1B3D),
                    Color(0xFF071229),
                  ],
                )
              : null,
        ),
        child: Column(
          children: [
            if (_threadDocStream != null)
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: _threadDocStream,
                builder: (context, snapshot) {
                  final data = snapshot.data?.data();
                  final status = data?['status']?.toString().trim().toLowerCase() ?? '';
                  if (status != 'resolved') return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF14532D).withValues(alpha: 0.45)
                          : const Color(0xFFDCFCE7),
                      border: Border(
                        bottom: BorderSide(
                          color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: Color(0xFF22C55E),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Marked Resolved by Farm Support. Sending a new message will re-open this thread.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFF14532D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            Expanded(
              child: _buildMessagesSection(isDark: isDark, currentUid: authUid),
            ),
            _buildInputBar(isDark: isDark, user: user),
          ],
        ),
      ),
    );
  }

  Widget _buildMessagesSection({
    required bool isDark,
    required String currentUid,
  }) {
    if (_isResolvingThread) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.darkPrimaryGold),
      );
    }

    if (_resolveError != null) {
      return _buildErrorCard(
        isDark: isDark,
        errorText: _resolveError!,
        chatId: _chatId ?? 'unknown',
        onRetry: _initSupportChat,
      );
    }

    final stream = _messagesStream;
    if (stream == null) {
      return _buildEmptyState(isDark);
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          _hadMessageStreamError = true;
          final err = snapshot.error.toString();
          debugPrint('[CustomerChat] Stream error (chatId=$_chatId): $err');
          return _buildErrorCard(
            isDark: isDark,
            errorText: err,
            chatId: _chatId ?? 'unknown',
            onRetry: _retryStreams,
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.darkPrimaryGold),
          );
        }

        final docs = snapshot.data?.docs ?? const [];
        if (_lastLoggedDocCount != docs.length) {
          _lastLoggedDocCount = docs.length;
          debugPrint(
            '[CustomerChat] Received ${docs.length} message docs (chatId=$_chatId)',
          );
        }

        if (docs.isEmpty) {
          return _buildEmptyState(isDark);
        }

        final fallbackNow = DateTime.now();
        final messages = docs
            .map((doc) => SupportChatMessage.fromMap(doc.data(), doc.id))
            .toList()
          ..sort((a, b) {
            final aTime = a.createdAt ?? fallbackNow;
            final bTime = b.createdAt ?? fallbackNow;
            return bTime.compareTo(aTime); // Newest first for reverse: true
          });

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          itemCount: messages.length,
          itemBuilder: (ctx, index) {
            final msg = messages[index];
            return _MessageBubble(
              message: msg,
              isMe: msg.isFromCurrentUser(currentUid),
              isDark: isDark,
            );
          },
        );
      },
    );
  }

  Widget _buildErrorCard({
    required bool isDark,
    required String errorText,
    required String chatId,
    required VoidCallback onRetry,
  }) {
    final lower = errorText.toLowerCase();
    final isPermissionDenied =
        lower.contains('permission-denied') || lower.contains('permission_denied');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isPermissionDenied
                  ? const Color(0xFFEF4444)
                  : const Color(0xFFF59E0B),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 38,
                color: isPermissionDenied
                    ? const Color(0xFFEF4444)
                    : const Color(0xFFF59E0B),
              ),
              const SizedBox(height: 10),
              Text(
                isPermissionDenied
                    ? 'Support Chat Error (permission-denied)'
                    : 'Unable to Load Support Messages',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Thread: $chatId\n$errorText',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF166534),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  'Retry',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDark ? const Color(0xFF16264C) : const Color(0xFFE2E8F0),
                border: Border.all(
                  color: const Color(0xFF166534).withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.support_agent_rounded,
                size: 44,
                color: Color(0xFF22C55E),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Start a conversation with Wimalasooriya Farms',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF0F172A),
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Ask about deliveries, loyalty rewards, Egg Bag claims, or bulk orders. Our farm team replies directly here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar({
    required bool isDark,
    required AppUser user,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0B1B3D) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                  style: TextStyle(
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Write a message to farm support...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF16264C) : const Color(0xFFF1F5F9),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Color(0xFF166534), width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                width: 44,
                child: ElevatedButton(
                  onPressed: _isSending ? null : () => _handleSend(user),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF166534),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    elevation: 2,
                  ),
                  child: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final SupportChatMessage message;
  final bool isMe;
  final bool isDark;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = message.createdAt != null
        ? DateFormat('dd MMM, hh:mm a').format(message.createdAt!)
        : 'Sending...';

    final senderLabel = isMe
        ? (message.senderName.isNotEmpty ? message.senderName : 'You')
        : (message.senderName.isNotEmpty
            ? message.senderName
            : 'Wimalasooriya Farms');

    final displayText = message.text.isNotEmpty ? message.text : '(Message)';

    final bubbleColor = isMe
        ? const Color(0xFF166534)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final textColor = isMe
        ? Colors.white
        : (isDark ? Colors.white : const Color(0xFF0F172A));
    final metaColor = isMe
        ? Colors.white70
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569));

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
            border: isMe
                ? null
                : Border.all(
                    color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                    width: 1,
                  ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMe) ...[
                Text(
                  senderLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFF166534),
                  ),
                ),
                const SizedBox(height: 3),
              ],
              Text(
                displayText,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                timeStr,
                style: TextStyle(
                  color: metaColor,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
