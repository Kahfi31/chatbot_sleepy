import 'package:flutter/material.dart';
import '../services/hybrid_chatbot_service.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final String? profileImage;
  final List<String>? bulletPoints;
  final List<String>? numberedPoints;
  final String? responseSource; // Tambahkan source info

  ChatMessage({
    required this.text,
    required this.isUser,
    this.profileImage,
    this.bulletPoints,
    this.numberedPoints,
    this.responseSource,
  });
}

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  // Statistik untuk tracking AI vs Rule-based
  int _aiResponses = 0;
  int _ruleBasedResponses = 0;
  bool _showDebugInfo = false;

  @override
  void initState() {
    super.initState();
    _initializeMessages();
  }

  void _initializeMessages() {
    _messages.addAll([
      ChatMessage(
        text:
            "Hai! Aku teman kamu yang siap bantu kalau kamu susah tidur. Ada yang bisa aku bantu? 😊",
        isUser: false,
      ),
    ]);
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isNotEmpty) {
      String userMessage = _messageController.text;

      // Tambahkan pesan user
      setState(() {
        _messages.add(
          ChatMessage(text: userMessage, isUser: true, profileImage: "👤"),
        );
      });
      _messageController.clear();
      _scrollToBottom();

      // Generate response dari hybrid chatbot
      Map<String, dynamic> responseData =
          await HybridChatbotService.generateResponse(userMessage);

      String botResponse = responseData['response'];
      String responseSource = responseData['source'];

      // Update statistik
      if (responseSource.contains('Gemini')) {
        _aiResponses++;
      } else {
        _ruleBasedResponses++;
      }

      // Simulasi typing
      await HybridChatbotService.simulateTyping(botResponse);

      // Biarkan AI response murni tanpa template
      // botResponse = HybridChatbotService.addPersonality(botResponse);
      // botResponse = HybridChatbotService.addFollowUpQuestion(botResponse);
      // botResponse = ChatbotService.addNaturalFormatting(botResponse);

      // Tambahkan response bot dengan source info
      setState(() {
        _messages.add(
          ChatMessage(
            text: botResponse,
            isUser: false,
            responseSource: responseSource,
          ),
        );
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Fungsi untuk parsing dan membold kata di antara tanda kutip satu
  List<InlineSpan> parseBoldQuotes(String text) {
    final regex = RegExp(r"'([^']+)'");
    final spans = <InlineSpan>[];
    int start = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1), // hanya isi di dalam tanda kutip
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFF20223F),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    // Robot icon with chat bubbles
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Stack(
                        children: [
                          Center(
                            child: Icon(
                              Icons.smart_toy,
                              color: Color(0xFF20223F),
                              size: 26,
                            ),
                          ),
                          Positioned(
                            top: 3,
                            right: 3,
                            child: Icon(
                              Icons.chat_bubble,
                              color: Color(0xFF20223F),
                              size: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Text(
                      "Sleepy Chatbot",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    // Debug button
                    // GestureDetector(
                    //   onTap: () {
                    //     setState(() {
                    //       _showDebugInfo = !_showDebugInfo;
                    //     });
                    //   },
                    //   child: Container(
                    //     width: 35,
                    //     height: 35,
                    //     decoration: BoxDecoration(
                    //       color: _showDebugInfo
                    //           ? Colors.blue.withOpacity(0.3)
                    //           : Colors.white.withOpacity(0.2),
                    //       borderRadius: BorderRadius.circular(17.5),
                    //     ),
                    //     child: Icon(
                    //       Icons.bug_report,
                    //       color: _showDebugInfo ? Colors.white : Colors.white,
                    //       size: 20,
                    //     ),
                    //   ),
                    // ),
                    // const SizedBox(width: 10),
                    // Container(
                    //   width: 35,
                    //   height: 35,
                    //   decoration: BoxDecoration(
                    //     color: Colors.white.withOpacity(0.2),
                    //     borderRadius: BorderRadius.circular(17.5),
                    //   ),
                    //   child: const Icon(
                    //     Icons.keyboard_arrow_down,
                    //     color: Colors.white,
                    //     size: 20,
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),

            // Debug Info Panel
            // if (_showDebugInfo)
            //   Container(
            //     margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            //     padding: const EdgeInsets.all(16),
            //     decoration: BoxDecoration(
            //       color: Colors.blue.withOpacity(0.1),
            //       borderRadius: BorderRadius.circular(12),
            //       border: Border.all(color: Colors.blue.withOpacity(0.3)),
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         Row(
            //           children: [
            //             Icon(
            //               Icons.bug_report,
            //               color: Colors.blue.shade700,
            //               size: 16,
            //             ),
            //             const SizedBox(width: 8),
            //             Text(
            //               'Debug Info',
            //               style: TextStyle(
            //                 color: Colors.blue.shade700,
            //                 fontWeight: FontWeight.bold,
            //                 fontSize: 14,
            //               ),
            //             ),
            //           ],
            //         ),
            //         const SizedBox(height: 8),
            //         Text(
            //           'AI Responses: $_aiResponses | Rule-based: $_ruleBasedResponses',
            //           style: TextStyle(
            //             color: Colors.blue.shade700,
            //             fontSize: 12,
            //           ),
            //         ),
            //         const SizedBox(height: 4),
            //         Text(
            //           'To force AI, add: "use ai", "gemini", or "ai mode" to your message',
            //           style: TextStyle(
            //             color: Colors.blue.shade600,
            //             fontSize: 11,
            //             fontStyle: FontStyle.italic,
            //           ),
            //         ),
            //       ],
            //     ),
            //   ),

            // Chat messages
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  return _buildMessageWidget(message);
                },
              ),
            ),

            // Smart Alarm Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // Handle smart alarm setting
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF20B2AA),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: const Color(0xFF20B2AA).withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(27.5),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_active,
                        size: 22,
                        color: Colors.amber,
                      ),
                      SizedBox(width: 10),
                      Text(
                        "Setel Alarm Pintar Sekarang!",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Message input area
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.black.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _messageController,
                        decoration: const InputDecoration(
                          hintText: "Tuliskan Pesan Disini...",
                          hintStyle: TextStyle(
                            color: Colors.black87,
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 15,
                          ),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF20223F),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF20223F).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageWidget(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.smart_toy,
                color: Color(0xFF20223F),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
          ],

          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: message.isUser ? const Color(0xFF20223F) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!message.isUser)
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          color: const Color(0xFF1F2937),
                          fontSize: 15,
                          height: 1.4,
                        ),
                        children: parseBoldQuotes(message.text),
                      ),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    )
                  else
                    Text(
                      message.text,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  // Tampilkan source info untuk bot messages
                  // if (!message.isUser && message.responseSource != null) ...[
                  //   const SizedBox(height: 8),
                  //   Container(
                  //     padding: const EdgeInsets.symmetric(
                  //       horizontal: 8,
                  //       vertical: 4,
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: message.responseSource!.contains('Gemini')
                  //           ? Colors.blue.withOpacity(0.1)
                  //           : Colors.grey.withOpacity(0.1),
                  //       borderRadius: BorderRadius.circular(12),
                  //       border: Border.all(
                  //         color: message.responseSource!.contains('Gemini')
                  //             ? Colors.blue.withOpacity(0.3)
                  //             : Colors.grey.withOpacity(0.3),
                  //         width: 1,
                  //       ),
                  //     ),
                  //     child: Text(
                  //       message.responseSource!,
                  //       style: TextStyle(
                  //         color: message.responseSource!.contains('Gemini')
                  //             ? Colors.blue.shade700
                  //             : Colors.grey.shade600,
                  //         fontSize: 11,
                  //         fontWeight: FontWeight.w500,
                  //       ),
                  //     ),
                  //   ),
                  // ],
                  if (message.bulletPoints != null) ...[
                    const SizedBox(height: 12),
                    ...message.bulletPoints!.map(
                      (point) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "• ",
                              style: TextStyle(
                                color: message.isUser
                                    ? Colors.white
                                    : const Color(0xFF1F2937),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                point,
                                style: TextStyle(
                                  color: message.isUser
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (message.numberedPoints != null) ...[
                    const SizedBox(height: 12),
                    ...message.numberedPoints!.asMap().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${entry.key + 1}. ",
                              style: TextStyle(
                                color: message.isUser
                                    ? Colors.white
                                    : const Color(0xFF1F2937),
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                entry.value,
                                style: TextStyle(
                                  color: message.isUser
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                  fontSize: 15,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (message.isUser) ...[
            const SizedBox(width: 10),
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Center(
                child: Text("👤", style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
