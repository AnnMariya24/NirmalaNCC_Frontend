import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/pollfeedback_model.dart';
import '../../../services/pollfeedback_service.dart';

class PollVoteScreen extends StatefulWidget {
  const PollVoteScreen({super.key});

  @override
  State<PollVoteScreen> createState() => _PollVoteScreenState();
}

class _PollVoteScreenState extends State<PollVoteScreen> {
  List<Poll> activePolls = [];
  bool isLoading = true;

  // State tracking
  Map<int, int> selectedOptions = {}; // { pollId: optionId }
  List<int> votedPollIds = []; // List of IDs that were successfully voted

  final Color bgColor = const Color(0xFF0F172A);
  final Color cardColor = const Color(0xFF1E293B);
  final Color accentColor = const Color(0xFF38BDF8);

  @override
  void initState() {
    super.initState();
    _loadPolls();
  }

  Future<void> _loadPolls() async {
    setState(() => isLoading = true);
    try {
      final polls = await EngagementService.fetchPolls();
      setState(() {
        activePolls = polls.where((p) {
          final isNotExpired =
              p.expiresAt == null || p.expiresAt!.isAfter(DateTime.now());
          return p.isActive && isNotExpired;
        }).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar("Failed to load polls: $e");
    }
  }

  Future<bool> _castVote(int pollId, int optionId) async {
    try {
      await EngagementService.votePoll(pollId, optionId);
      return true;
    } catch (e) {
      return false;
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: cardColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text("Unit Polls",
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w700, color: Colors.white)),
        centerTitle: true,
        backgroundColor: cardColor,
        elevation: 0,
        actions: [
          IconButton(
              onPressed: _loadPolls,
              icon: const Icon(Icons.refresh, color: Colors.white70))
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: accentColor))
          : activePolls.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: activePolls.length,
                  itemBuilder: (context, index) =>
                      _buildPollCard(activePolls[index]),
                ),
      floatingActionButton:
          selectedOptions.isNotEmpty ? _buildSubmitFab() : null,
    );
  }

  Widget _buildPollCard(Poll poll) {
    bool alreadyVoted = votedPollIds.contains(poll.id);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      opacity: alreadyVoted ? 0.6 : 1.0,
      child: Stack(
        // Wrap the card in a Stack
        alignment: Alignment.center,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: alreadyVoted ? Colors.black26 : cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: alreadyVoted
                    ? Colors.white10
                    : Colors.white.withOpacity(0.05),
              ),
            ),
            child: AbsorbPointer(
              absorbing: alreadyVoted,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildBadge(alreadyVoted ? "VOTED" : "ACTIVE",
                          alreadyVoted ? Colors.blueGrey : Colors.greenAccent),
                      if (poll.expiresAt != null && !alreadyVoted)
                        Text(
                          "Ends: ${DateFormat('hh:mm a').format(poll.expiresAt!)}",
                          style: TextStyle(
                            color: accentColor.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    poll.question,
                    style: GoogleFonts.inter(
                      color: alreadyVoted ? Colors.white38 : Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ...poll.options.map(
                      (opt) => _buildOptionTile(poll.id, opt, alreadyVoted)),
                  const SizedBox(height: 12),
                  Text(
                    "Created on ${DateFormat('dd MMM yyyy').format(poll.createdAt)}",
                    style: const TextStyle(color: Colors.white24, fontSize: 10),
                  ),
                ],
              ),
            ),
          ),

          // The "Voted" Icon Overlay
          if (alreadyVoted)
            Positioned(
              right: 20,
              top: 20,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 600),
                tween: Tween(begin: 0.0, end: 1.0),
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: Icon(
                      Icons.check_circle,
                      color: accentColor.withOpacity(0.4),
                      size: 60,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOptionTile(int pollId, PollOption option, bool isLocked) {
    bool isSelected = selectedOptions[pollId] == option.id;
    return GestureDetector(
      onTap: () => setState(() => selectedOptions[pollId] = option.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: isSelected
              ? accentColor.withOpacity(0.1)
              : bgColor.withOpacity(0.4),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
              color: isSelected ? accentColor : Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected
                  ? accentColor
                  : (isLocked ? Colors.white10 : Colors.white30),
              size: 20,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(option.optionText,
                  style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isLocked ? Colors.white24 : Colors.white70),
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(6)),
      child: Text(text,
          style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5)),
    );
  }

  Widget _buildSubmitFab() {
    return FloatingActionButton.extended(
      onPressed: () async {
        int successCount = 0;
        // 1. Create a static list of the entries to avoid modification errors during loop
        final entriesToProcess = selectedOptions.entries.toList();
        List<int> successfullyVoted = [];

        for (var entry in entriesToProcess) {
          bool ok = await _castVote(entry.key, entry.value);
          if (ok) {
            successCount++;
            successfullyVoted.add(entry.key);
          }
        }

        // 2. Update state ONCE after the loop finishes
        if (mounted) {
          setState(() {
            for (var pollId in successfullyVoted) {
              votedPollIds.add(pollId);
              selectedOptions.remove(pollId);
            }
          });
        }

        if (successCount > 0) {
          _showSnackBar("Submitted $successCount vote(s) successfully!");
        } else {
          // If successCount is 0, it actually failed
          _showSnackBar("Submission failed. Check your connection.");
        }
      },
      backgroundColor: accentColor,
      label: Text("SUBMIT ${selectedOptions.length} VOTE(S)",
          style: const TextStyle(
              fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      icon: const Icon(Icons.how_to_vote_rounded, color: Color(0xFF0F172A)),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 60, color: Colors.white10),
          SizedBox(height: 16),
          Text("No active polls from Unit HQ",
              style: TextStyle(color: Colors.white38, fontSize: 14)),
        ],
      ),
    );
  }
}
