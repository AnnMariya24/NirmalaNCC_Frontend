import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../models/pollfeedback_model.dart';
import '../../../services/pollfeedback_service.dart';

class OfficerFeedbackScreen extends StatefulWidget {
  const OfficerFeedbackScreen({super.key});

  @override
  State<OfficerFeedbackScreen> createState() => _OfficerFeedbackScreenState();
}

class _OfficerFeedbackScreenState extends State<OfficerFeedbackScreen> {
  List<FeedbackModel> feedbacks = [];
  bool loading = true;

  // Theme Colors
  final Color kBaseDark = const Color(0xFF020817);
  final Color kNeonGreen = const Color(0xFF00FF9D);
  final Color kNeonRed = const Color(0xFFFF4B4B);

  @override
  void initState() {
    super.initState();
    loadFeedbacks();
  }

  Future<void> loadFeedbacks() async {
    final data = await EngagementService.fetchFeedbacks();
    if (!mounted) return;
    setState(() {
      feedbacks = data;
      loading = false;
    });
  }

  // Opens a tactical response pane
  void _openResponsePanel(FeedbackModel feedback) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _FeedbackResponseSheet(feedback: feedback),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBaseDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("INTEL & FEEDBACK",
            style: TextStyle(letterSpacing: 1.5, fontSize: 16)),
        actions: [
          IconButton(onPressed: loadFeedbacks, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: kNeonGreen))
          : feedbacks.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: feedbacks.length,
                  itemBuilder: (context, index) {
                    final feedback = feedbacks[index];
                    return _buildFeedbackCard(feedback);
                  },
                ),
    );
  }

  Widget _buildFeedbackCard(FeedbackModel feedback) {
    bool isResolved = feedback.status.toLowerCase() == 'resolved';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              onTap: () => _openResponsePanel(feedback),
              title: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isResolved ? kNeonGreen : kNeonRed,
                      boxShadow: [
                        BoxShadow(
                          color: (isResolved ? kNeonGreen : kNeonRed)
                              .withOpacity(0.5),
                          blurRadius: 8,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      feedback.subject.toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8.0, left: 18),
                child: Text(
                  feedback.message,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing: const Icon(Icons.arrow_forward_ios,
                  color: Colors.white24, size: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.white10),
          SizedBox(height: 16),
          Text("NO PENDING FEEDBACK", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}

// THE TACTICAL RESPONSE SHEET
class _FeedbackResponseSheet extends StatelessWidget {
  final FeedbackModel feedback;
  const _FeedbackResponseSheet({required this.feedback});

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E14).withOpacity(0.9),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("ISSUE DETAILS",
                style: TextStyle(
                    color: Color(0xFF00FF9D), fontSize: 10, letterSpacing: 2)),
            const SizedBox(height: 10),
            Text(feedback.subject,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(feedback.message,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 30),
            const Text("COMMAND RESPONSE",
                style: TextStyle(
                    color: Color(0xFF00FF9D), fontSize: 10, letterSpacing: 2)),
            const SizedBox(height: 12),
            _buildGlassInput(),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildActionBtn("DISMISS", Colors.white10)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildActionBtn("RESOLVE", const Color(0xFF00FF9D),
                        textColor: Colors.black)),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white10),
      ),
      child: const TextField(
        maxLines: 4,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: "Enter official response...",
          hintStyle: TextStyle(color: Colors.white24),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }

  Widget _buildActionBtn(String label, Color color,
      {Color textColor = Colors.white}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {},
      child: Text(label,
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
    );
  }
}
