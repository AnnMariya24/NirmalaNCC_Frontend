import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../services/pollfeedback_service.dart';
import '../../../models/pollfeedback_model.dart';
import 'poll_results_screen.dart';
import 'create_poll_screen.dart'; // Ensure this path is correct

class ActivePollsScreen extends StatefulWidget {
  const ActivePollsScreen({super.key});

  @override
  State<ActivePollsScreen> createState() => _ActivePollsScreenState();
}

class _ActivePollsScreenState extends State<ActivePollsScreen> {
  List<Poll> polls = [];
  bool loading = true;

  // Tactical Palette
  final Color kBaseDark = const Color(0xFF020817);
  final Color kNeonGreen = const Color(0xFF00FF9D);
  final Color kGlassWhite = Colors.white.withOpacity(0.05);

  @override
  void initState() {
    super.initState();
    loadPolls();
  }

  Future<void> loadPolls() async {
    setState(() => loading = true);
    try {
      final data = await EngagementService.fetchPolls();
      if (!mounted) return;
      setState(() {
        polls = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      _showSnackBar("INTEL RETRIEVAL FAILED", isError: true);
    }
  }

  // --- MANAGEMENT LOGIC: DELETE ---
  Future<void> _deletePoll(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: kBaseDark,
          title: const Text("TERMINATE DIRECTIVE?",
              style: TextStyle(
                  color: Colors.redAccent, fontWeight: FontWeight.bold)),
          content: const Text(
              "Are you sure you want to purge this data? This cannot be undone.",
              style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("CANCEL")),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("PURGE",
                  style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        ),
      ),
    );

    if (confirm == true) {
      try {
        await EngagementService.deletePoll(id);
        _showSnackBar("DIRECTIVE PURGED");
        loadPolls();
      } catch (e) {
        _showSnackBar("ACTION FAILED", isError: true);
      }
    }
  }

  // --- MANAGEMENT LOGIC: UPDATE ---
  void _editPoll(Poll poll) {
    final controller = TextEditingController(text: poll.question);
    showDialog(
      context: context,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: kBaseDark,
          title: const Text("REVISE QUESTION",
              style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: kNeonGreen.withOpacity(0.3))),
              focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: kNeonGreen)),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("CANCEL")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kNeonGreen),
              onPressed: () async {
                try {
                  await EngagementService.updatePoll(poll.id, controller.text);
                  Navigator.pop(ctx);
                  loadPolls();
                } catch (e) {
                  _showSnackBar("UPDATE FAILED", isError: true);
                }
              },
              child: const Text("UPDATE",
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor:
            isError ? Colors.redAccent : kNeonGreen.withOpacity(0.8),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBaseDark,
      body: Stack(
        children: [
          _buildBackgroundGlow(),
          Column(
            children: [
              _buildCustomAppBar(context),
              Expanded(
                child: RefreshIndicator(
                  color: kNeonGreen,
                  backgroundColor: kBaseDark,
                  onRefresh: loadPolls,
                  child: loading
                      ? Center(
                          child: CircularProgressIndicator(color: kNeonGreen))
                      : polls.isEmpty
                          ? _buildEmptyState()
                          : _buildPollList(),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kNeonGreen,
        child: const Icon(Icons.add, color: Colors.black),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreatePollScreen()),
          );
          if (result == true) loadPolls();
        },
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text(
              "ACTIVE DIRECTIVES",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const Spacer(),
            _buildLiveBadge(),
          ],
        ),
      ),
    );
  }

  Widget _buildPollList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics:
          const AlwaysScrollableScrollPhysics(), // Important for RefreshIndicator
      itemCount: polls.length,
      itemBuilder: (context, index) {
        final poll = polls[index];
        String formattedDate =
            DateFormat('dd MMM yyyy • HH:mm').format(poll.createdAt);

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildGlassPollTile(poll, formattedDate),
        );
      },
    );
  }

  Widget _buildGlassPollTile(Poll poll, String date) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: kGlassWhite,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(20),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => PollResultsScreen(pollId: poll.id)),
              );
            },
            title: Text(
              poll.question,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                children: [
                  const Icon(Icons.access_time,
                      size: 14, color: Colors.white38),
                  const SizedBox(width: 6),
                  Text(
                    "Issued: $date",
                    style: const TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
            trailing: PopupMenuButton<String>(
              color: kBaseDark,
              icon: const Icon(Icons.more_vert, color: Colors.white70),
              offset: const Offset(0, 40),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              onSelected: (value) {
                if (value == 'edit') _editPoll(poll);
                if (value == 'delete') _deletePoll(poll.id);
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit, color: Colors.blue, size: 18),
                    SizedBox(width: 10),
                    Text("Edit", style: TextStyle(color: Colors.white))
                  ]),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete, color: Colors.redAccent, size: 18),
                    SizedBox(width: 10),
                    Text("Delete", style: TextStyle(color: Colors.redAccent))
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: kNeonGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kNeonGreen.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                BoxDecoration(color: kNeonGreen, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            "LIVE",
            style: TextStyle(
                color: kNeonGreen, fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.radar_rounded, size: 80, color: Colors.white10),
          SizedBox(height: 16),
          Text(
            "NO ACTIVE DIRECTIVES",
            style: TextStyle(color: Colors.white38, letterSpacing: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundGlow() {
    return Positioned(
      top: 100,
      right: -50,
      child: Container(
        width: 250,
        height: 250,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: kNeonGreen.withOpacity(0.03),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
          child: const SizedBox(),
        ),
      ),
    );
  }
}
