import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../services/ai_service.dart';

class NccAiAssistantScreen extends StatefulWidget {
  const NccAiAssistantScreen({super.key});

  @override
  State<NccAiAssistantScreen> createState() => _NccAiAssistantScreenState();
}

class _NccAiAssistantScreenState extends State<NccAiAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [
    {
      "role": "ai",
      "text":
          "Jai Hind, Cadet! I am Auralis. Ask me anything about the NCC syllabus, Drill, or Weapon Training."
    }
  ];
  bool _isLoading = false;

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    String userMessage = _controller.text;
    setState(() {
      _messages.add({"role": "user", "text": userMessage});
      _isLoading = true;
      _controller.clear();
    });
    _scrollToBottom();

    // Call Backend
    String aiResponse = await AIService.askAssistant(userMessage);

    setState(() {
      _messages.add({"role": "ai", "text": aiResponse});
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0F172A);
    const cardColor = Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("NCC AI ASSISTANT",
            style: GoogleFonts.orbitron(fontSize: 14, letterSpacing: 1.5)),
        backgroundColor: cardColor,
        elevation: 0,
        actions: [
          IconButton(
              onPressed: () => setState(() => _messages.clear()),
              icon: const Icon(Icons.delete_sweep_outlined))
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _buildChatBubble(_messages[index]),
            ),
          ),
          if (_isLoading) _buildLoadingIndicator(),
          _buildInputArea(cardColor),
        ],
      ),
    );
  }

  Widget _buildChatBubble(Map<String, String> message) {
    bool isAI = message['role'] == 'ai';
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: isAI ? const Color(0xFF1E293B) : const Color(0xFF38BDF8),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isAI ? 0 : 16),
            bottomRight: Radius.circular(isAI ? 16 : 0),
          ),
        ),
        child: Text(
          message['text']!,
          style: TextStyle(
              color: isAI ? Colors.white : Colors.black,
              fontSize: 14,
              height: 1.4),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Color(0xFF38BDF8))),
          SizedBox(width: 10),
          Text("Analyzing manuals...",
              style: TextStyle(color: Colors.white38, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInputArea(Color cardColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: cardColor,
          border:
              Border(top: BorderSide(color: Colors.white.withOpacity(0.05)))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Ask about Map Reading, Drill...",
                hintStyle: TextStyle(color: Colors.white24),
                border: InputBorder.none,
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send_rounded, color: Color(0xFF38BDF8)),
            onPressed: _sendMessage,
          ),
        ],
      ),
    );
  }
}
