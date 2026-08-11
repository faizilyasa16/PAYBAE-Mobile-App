import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/gemini_chat_service.dart';
import '../services/ai_recommendation_service.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GeminiChatService _geminiService = GeminiChatService();
  final FocusNode _focusNode = FocusNode();

  // Chat messages: {'role': 'user'|'ai', 'text': '...'}
  final List<Map<String, String>> _messages = [];

  // State
  bool _isLoading = false;
  bool _isInitializing = true;
  bool _hasUserAsked = false;
  String _spendingPattern = 'Normal';
  double _totalIncome = 0;
  double _totalOutcome = 0;
  double _balance = 0;

  // Animation
  late AnimationController _typingAnimController;

  @override
  void initState() {
    super.initState();
    _typingAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _initializeChatbot();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _typingAnimController.dispose();
    super.dispose();
  }

  /// Initialize chatbot: fetch spending pattern & financial data, show greeting
  Future<void> _initializeChatbot() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Fetch user balance
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final userData = userDoc.data() ?? {};
      _balance = ((userData['balance'] ?? 0) is num
              ? (userData['balance'] as num).toDouble()
              : 0);

      // Fetch transactions for income/outcome
      final txSnap = await FirebaseFirestore.instance
          .collection('transactions')
          .where('uid', isEqualTo: user.uid)
          .get();

      double totalIncome = 0;
      double totalOutcome = 0;
      List<double> expenseHistory = [];

      for (var doc in txSnap.docs) {
        var data = doc.data();
        String amountStr =
            (data['amount'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
        double amt = double.tryParse(amountStr) ?? 0;

        if (data['isIncome'] == true) {
          totalIncome += amt;
        } else {
          expenseHistory.add(amt);
          totalOutcome += amt;
        }
      }

      _totalIncome = totalIncome;
      _totalOutcome = totalOutcome;

      // Fetch spending pattern from AI Recommendation Service
      double savingsRate = totalIncome > 0
          ? ((totalIncome - totalOutcome) / totalIncome).clamp(-1.0, 1.0)
          : 0.0;

      double avgExpense7d = expenseHistory.isNotEmpty
          ? expenseHistory.take(7).reduce((a, b) => a + b) /
              expenseHistory.take(7).length
          : 0;

      final aiResult = await AIRecommendationService.getRecommendation(
        monthlyIncome: totalIncome > 0 ? totalIncome : 1500000,
        balance: _balance,
        savingsRate: savingsRate,
        dayOfMonth: DateTime.now().day,
        transactionHistory:
            expenseHistory.isNotEmpty ? expenseHistory : null,
        avgExpense7d: avgExpense7d > 0 ? avgExpense7d : null,
      );

      _spendingPattern = aiResult['spending_pattern'] ?? 'Normal';

      // Show greeting message
      final greeting = _geminiService.getGreetingMessage(_spendingPattern);

      if (mounted) {
        setState(() {
          _messages.add({'role': 'ai', 'text': greeting});
          _isInitializing = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _spendingPattern = 'Normal';
          _messages.add({
            'role': 'ai',
            'text':
                'Halo! 😊 Aku UrBae, asisten keuanganmu di PayBae!\n\nAda yang bisa aku bantu hari ini? Tanya apa aja soal keuangan ya! 💬',
          });
          _isInitializing = false;
        });
      }
    }
  }

  /// Send message to Gemini
  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;

    _messageController.clear();
    _focusNode.requestFocus();

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
      _hasUserAsked = true;
    });
    _scrollToBottom();

    final response = await _geminiService.sendMessage(
      userMessage: text,
      spendingPattern: _spendingPattern,
      totalIncome: _totalIncome,
      totalOutcome: _totalOutcome,
      balance: _balance,
    );

    if (mounted) {
      setState(() {
        _messages.add({'role': 'ai', 'text': response});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String get _mascotImagePath {
    if (!_hasUserAsked) return 'assets/images/maskot.png';
    if (_spendingPattern == 'Boros') return 'assets/images/marah.png';
    return 'assets/images/santai.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E48C9),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Text('UrBae Assistance',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
            const SizedBox(width: 8),
            _buildPatternBadge(),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white70, size: 20),
            tooltip: 'Reset Percakapan',
            onPressed: () {
              _geminiService.resetConversation();
              setState(() {
                _messages.clear();
                _isInitializing = true;
                _hasUserAsked = false;
              });
              _initializeChatbot();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Mascot Image (Behind the white container)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                child: Image.asset(
                  _mascotImagePath,
                  key: ValueKey(_mascotImagePath),
                  width: 280,
                  height: 280,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          // Bottom White Container (Chat area)
          Positioned(
            top: 200,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  // Chat messages area
                  Expanded(
                    child: _isInitializing
                        ? _buildInitializingState()
                        : _buildChatMessages(),
                  ),
                  // Chat input
                  _buildChatInput(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Spending pattern badge on header
  Widget _buildPatternBadge() {
    Color badgeColor;
    String label;
    IconData icon;

    switch (_spendingPattern) {
      case 'Boros':
        badgeColor = Colors.red.shade400;
        label = 'Boros';
        icon = Icons.trending_down;
        break;
      case 'Hemat':
      case 'Sangat Hemat':
        badgeColor = Colors.green.shade400;
        label = _spendingPattern;
        icon = Icons.trending_up;
        break;
      default:
        badgeColor = Colors.orange.shade400;
        label = 'Normal';
        icon = Icons.trending_flat;
    }

    if (_isInitializing) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: badgeColor.withOpacity(0.5), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: badgeColor, size: 12),
          const SizedBox(width: 3),
          Text(label,
              style: TextStyle(
                  color: badgeColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// Loading state while fetching spending pattern
  Widget _buildInitializingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: const Color(0xFF2E48C9).withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'UrBae sedang menganalisis\npola keuanganmu...',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Chat messages list
  Widget _buildChatMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      itemCount: _messages.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _messages.length && _isLoading) {
          return _buildTypingIndicator();
        }

        final msg = _messages[index];
        final isUser = msg['role'] == 'user';
        return _buildChatBubble(msg['text'] ?? '', isUser);
      },
    );
  }

  /// Single chat bubble
  Widget _buildChatBubble(String text, bool isUser) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            // AI avatar
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy_outlined,
                  color: Colors.white, size: 16),
            ),
          ],
          // Message bubble
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser
                    ? const Color(0xFF2E48C9)
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft:
                      isUser ? const Radius.circular(18) : const Radius.circular(4),
                  bottomRight:
                      isUser ? const Radius.circular(4) : const Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 13.5,
                  height: 1.45,
                ),
              ),
            ),
          ),
          if (isUser) ...[
            // User avatar
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.person, color: Colors.grey.shade600, size: 16),
            ),
          ],
        ],
      ),
    );
  }

  /// Typing indicator (three dots animation)
  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.smart_toy_outlined,
                color: Colors.white, size: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(18),
            ),
            child: AnimatedBuilder(
              animation: _typingAnimController,
              builder: (context, child) {
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(3, (i) {
                    final delay = i * 0.2;
                    final t = (_typingAnimController.value - delay).clamp(0.0, 1.0);
                    final bounce = (t < 0.5)
                        ? (t * 2)
                        : (2 - t * 2);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      child: Transform.translate(
                        offset: Offset(0, -4 * bounce),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E48C9)
                                .withOpacity(0.4 + 0.6 * bounce),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Quick suggestion chips
  Widget _buildSuggestionChips() {
    final suggestions = _spendingPattern == 'Boros'
        ? [
            'Gimana cara hemat?',
            'Hitung alokasi uang sakuku',
            'Tips 50/30/20',
          ]
        : [
            'Tips investasi pemula',
            'Hitung alokasi uang sakuku',
            'Rencana tabungan',
          ];

    return Container(
      height: 36,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              _messageController.text = suggestions[index];
              _sendMessage();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2E48C9).withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: const Color(0xFF2E48C9).withOpacity(0.2)),
              ),
              child: Text(
                suggestions[index],
                style: const TextStyle(
                  color: Color(0xFF2E48C9),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Chat input bar
  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -2),
            blurRadius: 10,
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Suggestion chips (show only when no messages from user yet or after AI responds)
            if (_messages.length <= 1 && !_isLoading && !_isInitializing)
              _buildSuggestionChips(),

            Row(
              children: [
                // Input field
                Expanded(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _messageController,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      maxLines: 3,
                      minLines: 1,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: _isLoading
                            ? 'UrBae sedang mengetik...'
                            : 'Ketik pesan...',
                        hintStyle: TextStyle(
                            color: Colors.grey.shade400, fontSize: 14),
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Send button
                GestureDetector(
                  onTap: _isLoading ? null : _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: _isLoading
                          ? null
                          : const LinearGradient(
                              colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                      color: _isLoading ? Colors.grey.shade300 : null,
                      shape: BoxShape.circle,
                      boxShadow: _isLoading
                          ? null
                          : [
                              BoxShadow(
                                color: const Color(0xFF2E48C9).withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Icon(
                      Icons.send_rounded,
                      color: _isLoading ? Colors.grey.shade500 : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
